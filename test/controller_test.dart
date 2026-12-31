import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/data/ideas.dart';
import 'package:teachhope/models/class_slot.dart';
import 'package:teachhope/models/clock_time.dart';
import 'package:teachhope/services/app_controller.dart';
import 'package:teachhope/services/next_class_text.dart';
import 'package:teachhope/services/reminders.dart';
import 'package:teachhope/services/schedule.dart';
import 'package:teachhope/services/storage.dart';

import 'support/fakes.dart';

void main() {
  test('a first load fixes a feed order and builds reminders', () async {
    final (c, r) = await makeController();
    expect(c.data.settings.feedOrder, hasLength(ideas.length));
    expect(r.rebuilds, 1);
    expect((c.widget as FakeWidgetBridge).sent, hasLength(1));
  });

  test('an edited class survives closing and opening the app', () async {
    final (c, r) = await makeController();
    final p3 = c.classAt(DateTime.wednesday, 3)!;
    await c.saveClass(p3.copyWith(name: 'Grammar', remindEnd: false));
    expect(r.rebuilds, 2);

    final again = AppController(
      storage: await Storage.open(),
      reminders: FakeReminders(),
      clock: wednesdayNoon,
      widget: FakeWidgetBridge(),
    );
    await again.load();
    final saved = again.classAt(DateTime.wednesday, 3)!;
    expect(saved.name, 'Grammar');
    expect(saved.remindEnd, isFalse);
    expect(again.usedNames, contains('Grammar'));
  });

  test('a removed class comes back with undo', () async {
    final (c, _) = await makeController();
    final p6 = c.classAt(DateTime.wednesday, 6)!;
    await c.removeClass(p6);
    expect(c.classAt(DateTime.wednesday, 6), isNull);
    await c.saveClass(p6);
    expect(c.classAt(DateTime.wednesday, 6), p6);
  });

  test('overlaps are found on the same day only', () async {
    final (c, _) = await makeController();
    final clash = ClassSlot(
      id: c.newClassId(),
      weekday: DateTime.wednesday,
      period: 5,
      name: 'Club',
      start: const ClockTime.hm(12, 0),
      end: const ClockTime.hm(13, 0),
    );
    expect(c.overlapsWith(clash).map((s) => s.name), ['ELA']);
    expect(c.overlapsWith(clash.copyWith(weekday: DateTime.friday)), isEmpty);
  });

  test('copying a day replaces the second day', () async {
    final (c, _) = await makeController();
    await c.copyDay(DateTime.thursday, DateTime.friday);
    final friday = classesForDay(c.timetable, DateTime.friday);
    expect(friday.map((s) => s.name), ['ELA', 'CT Meeting', 'Homeroom']);
    expect(friday.map((s) => s.id).toSet(), hasLength(3));
    expect(
      friday
          .map((s) => s.id)
          .toSet()
          .intersection(
            classesForDay(
              c.timetable,
              DateTime.thursday,
            ).map((s) => s.id).toSet(),
          ),
      isEmpty,
    );
  });

  test('mark done from a notification ticks today', () async {
    final (c, _) = await makeController();
    await c.markDoneToday('d3-p3');
    expect(
      c.isDone(c.classAt(DateTime.wednesday, 3)!, wednesdayNoon()),
      isTrue,
    );
    expect(doneCount(c.timetable, c.data.ticks, wednesdayNoon()).done, 1);
  });

  test(
    'pausing passes the date to the reminders and resuming clears it',
    () async {
      final (c, r) = await makeController();
      await c.pauseUntil(DateTime(2027, 1, 17));
      expect(c.paused, isTrue);
      expect(r.lastPause, '2027-01-17');
      await c.resumeReminders();
      expect(c.paused, isFalse);
      expect(r.lastPause, isNull);
    },
  );

  test('while paused, the first ring is on or after the resume date', () {
    const reminder = Reminder(
      id: 1,
      weekday: DateTime.sunday,
      time: ClockTime.hm(8, 25),
      kind: ReminderKind.start,
      classId: 'd7-p1',
      title: 't',
      body: 'b',
    );
    final now = wednesdayNoon();
    expect(firstRing(reminder, now), DateTime(2027, 1, 10, 8, 25));
    expect(
      firstRing(reminder, now, pausedUntil: '2027-01-17'),
      DateTime(2027, 1, 17, 8, 25),
    );
    expect(
      firstRing(reminder, now, pausedUntil: '2027-01-18'),
      DateTime(2027, 1, 24, 8, 25),
    );
    expect(
      firstRing(reminder, now, pausedUntil: '2027-01-01'),
      DateTime(2027, 1, 10, 8, 25),
    );
  });

  test('a backup restores the same data', () async {
    final (c, _) = await makeController();
    await c.toggleSaved(ideas[4]);
    await c.markDoneToday('d3-p6');
    final bytes = c.backupBytes();
    await c.resetTimetable();
    await c.toggleSaved(ideas[4]);
    await c.restoreBackup(bytes);
    expect(c.isSaved(ideas[4]), isTrue);
    expect(
      c.isDone(c.classAt(DateTime.wednesday, 6)!, wednesdayNoon()),
      isTrue,
    );
    expect(
      () => c.restoreBackup(bytesOf('{"hello": 1}')),
      throwsFormatException,
    );
  });

  group('next class text', () {
    test('between classes it counts minutes', () async {
      final (c, _) = await makeController();
      final t = nextClassText(c.timetable, wednesdayNoon());
      expect(t.kicker, 'Next, in 25 min');
      expect(t.name, 'ELA');
    });

    test('during a class it says when it ends', () async {
      final (c, _) = await makeController();
      final t = nextClassText(c.timetable, DateTime(2027, 1, 6, 10, 30));
      expect(t.kicker, 'Now, ends 11:05');
    });

    test('after the last class of Thursday it names Sunday', () async {
      final (c, _) = await makeController();
      final t = nextClassText(c.timetable, DateTime(2027, 1, 7, 16, 0));
      expect(t.kicker, 'Next: Sunday 08:30');
      expect(t.name, 'CL Meeting');
    });

    test('on Saturday evening it says tomorrow', () async {
      final (c, _) = await makeController();
      final t = nextClassText(c.timetable, DateTime(2027, 1, 9, 20, 0));
      expect(t.kicker, 'Next: Tomorrow 08:30');
    });
  });
}

Uint8List bytesOf(String text) => Uint8List.fromList(utf8.encode(text));
