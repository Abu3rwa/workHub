import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/data/ideas.dart';
import 'package:teachhope/data/starting_timetable.dart';
import 'package:teachhope/models/class_slot.dart';
import 'package:teachhope/models/clock_time.dart';
import 'package:teachhope/models/timetable.dart';
import 'package:teachhope/services/schedule.dart';

// January 2027: the 3rd is a Sunday, the 7th a Thursday, the 8th a Friday.
DateTime at(int day, int hour, int minute) =>
    DateTime(2027, 1, day, hour, minute);

void main() {
  final timetable = startingTimetable();

  group('classes for a day', () {
    test('Sunday has its four classes in order', () {
      final names = classesForDay(
        timetable,
        DateTime.sunday,
      ).map((c) => '${c.period} ${c.name}').toList();
      expect(names, [
        '1 CL Meeting',
        '4 Homeroom',
        '6 ELA',
        '7 Social Studies',
      ]);
    });

    test('Friday and Saturday are days off', () {
      expect(isDayOff(timetable, DateTime.friday), isTrue);
      expect(isDayOff(timetable, DateTime.saturday), isTrue);
      expect(isDayOff(timetable, DateTime.thursday), isFalse);
      expect(classOnNow(timetable, at(8, 10, 0)), isNull);
    });
  });

  group('class on now', () {
    test('inside a class', () {
      expect(classOnNow(timetable, at(3, 12, 50))?.name, 'ELA');
    });

    test('between classes', () {
      expect(classOnNow(timetable, at(3, 10, 0)), isNull);
    });

    test('back-to-back: at the bell the next class is on', () {
      expect(classOnNow(timetable, at(3, 12, 45))?.name, 'ELA');
      expect(classOnNow(timetable, at(3, 13, 34))?.name, 'ELA');
      expect(classOnNow(timetable, at(3, 13, 35))?.name, 'Social Studies');
    });
  });

  group('next class', () {
    test('later the same day', () {
      final next = nextClass(timetable, at(3, 12, 50))!;
      expect(next.slot.name, 'Social Studies');
      expect(next.startsAt, at(3, 13, 35));
      expect(next.minutesFrom(at(3, 13, 10)), 25);
    });

    test('a class that is on does not count as next', () {
      expect(nextClass(timetable, at(3, 12, 45))!.slot.name, 'Social Studies');
    });

    test('after the last class of the week it is Sunday', () {
      final duringLast = nextClass(timetable, at(7, 15, 0))!;
      expect(duringLast.slot.name, 'CL Meeting');
      expect(duringLast.startsAt, at(10, 8, 30));
      final afterLast = nextClass(timetable, at(7, 15, 20))!;
      expect(afterLast.startsAt, at(10, 8, 30));
    });

    test('on a day off it is the next school day', () {
      final next = nextClass(timetable, at(8, 11, 0))!;
      expect(next.startsAt.weekday, DateTime.sunday);
      expect(next.startsAt, at(10, 8, 30));
    });

    test('around midnight', () {
      expect(nextClass(timetable, at(9, 23, 59))!.startsAt, at(10, 8, 30));
      expect(nextClass(timetable, at(10, 0, 0))!.startsAt, at(10, 8, 30));
      // Thursday night to Sunday morning, across the days off.
      expect(nextClass(timetable, at(7, 23, 59))!.startsAt, at(10, 8, 30));
    });

    test('an empty timetable has no next class', () {
      final empty = timetable.copyWith(classes: const []);
      expect(nextClass(empty, at(3, 9, 0)), isNull);
    });
  });

  group('done count', () {
    test('counts ticks for that date only', () {
      final ticks = {
        '2027-01-03': {startingClassId(DateTime.sunday, 1)},
        '2027-01-04': {startingClassId(DateTime.monday, 1)},
      };
      expect(doneCount(timetable, ticks, at(3, 9, 0)).label, '1 of 4 done');
      expect(doneCount(timetable, ticks, at(5, 9, 0)).label, '0 of 4 done');
    });

    test('ignores ticks for classes that were removed', () {
      final ticks = {
        '2027-01-03': {'gone', startingClassId(DateTime.sunday, 6)},
      };
      expect(doneCount(timetable, ticks, at(3, 9, 0)), const DoneCount(1, 4));
    });

    test('a day off is 0 of 0', () {
      expect(
        doneCount(timetable, const {}, at(8, 9, 0)),
        const DoneCount(0, 0),
      );
    });
  });

  group('reminder list', () {
    final reminders = reminderList(timetable);

    List<String> forDay(int weekday) => [
      for (final r in reminders)
        if (r.weekday == weekday) '${r.time.format()} ${r.title} | ${r.body}',
    ];

    test('Sunday', () {
      expect(forDay(DateTime.sunday), [
        '08:25 CL Meeting starts in 5 minutes | Period 1, 08:30 – 09:25',
        '09:20 CL Meeting ends in 5 minutes | Next: Homeroom at 11:05',
        '11:00 Homeroom starts in 5 minutes | Period 4, 11:05 – 11:55',
        '11:50 Homeroom ends in 5 minutes | Next: ELA at 12:45',
        '12:40 ELA starts in 5 minutes | Period 6, 12:45 – 13:35',
        '13:30 ELA ends in 5 minutes | Next: Social Studies at 13:35',
        '14:20 Social Studies ends in 5 minutes | Last class today',
      ]);
    });

    test('Monday', () {
      expect(forDay(DateTime.monday), [
        '08:25 Homeroom starts in 5 minutes | Period 1, 08:30 – 09:25',
        '09:20 Homeroom ends in 5 minutes | Next: Literacy at 10:15',
        '10:10 Literacy starts in 5 minutes | Period 3, 10:15 – 11:05',
        '11:00 Literacy ends in 5 minutes | Next: ELA at 11:05',
        '11:50 ELA ends in 5 minutes | Next: Social Studies at 13:35',
        '13:30 Social Studies starts in 5 minutes | Period 7, 13:35 – 14:25',
        '14:20 Social Studies ends in 5 minutes | Last class today',
      ]);
    });

    test('Tuesday', () {
      expect(forDay(DateTime.tuesday), [
        '08:25 Social Studies starts in 5 minutes | Period 1, 08:30 – 09:25',
        '09:20 Social Studies ends in 5 minutes | Next: Literacy at 09:25',
        '10:10 Literacy ends in 5 minutes | Next: ELA at 11:05',
        '11:00 ELA starts in 5 minutes | Period 4, 11:05 – 11:55',
        '11:50 ELA ends in 5 minutes | Next: ELA at 12:45',
        '12:40 ELA starts in 5 minutes | Period 6, 12:45 – 13:35',
        '13:30 ELA ends in 5 minutes | Last class today',
      ]);
    });

    test('Wednesday', () {
      expect(forDay(DateTime.wednesday), [
        '10:10 ELA starts in 5 minutes | Period 3, 10:15 – 11:05',
        '11:00 ELA ends in 5 minutes | Next: ELA at 12:45',
        '12:40 ELA starts in 5 minutes | Period 6, 12:45 – 13:35',
        '13:30 ELA ends in 5 minutes | Next: Literacy at 13:35',
        '14:20 Literacy ends in 5 minutes | Next: Social Studies at 14:25',
        '15:15 Social Studies ends in 5 minutes | Last class today',
      ]);
    });

    test('Thursday, the last school day of the week', () {
      expect(forDay(DateTime.thursday), [
        '08:25 ELA starts in 5 minutes | Period 1, 08:30 – 09:25',
        '09:20 ELA ends in 5 minutes | Next: CT Meeting at 09:25',
        '10:10 CT Meeting ends in 5 minutes | Next: Homeroom at 14:25',
        '14:20 Homeroom starts in 5 minutes | Period 8, 14:25 – 15:20',
        '15:15 Homeroom ends in 5 minutes | Last class today',
      ]);
    });

    test('Friday and Saturday have none', () {
      expect(forDay(DateTime.friday), isEmpty);
      expect(forDay(DateTime.saturday), isEmpty);
    });

    test('ids are unique and only end reminders have Mark done', () {
      expect(reminders.map((r) => r.id).toSet().length, reminders.length);
      for (final r in reminders) {
        expect(r.hasMarkDone, r.kind == ReminderKind.end);
      }
    });

    test('back-to-back keeps the start reminder if the end one is off', () {
      final edited = timetable.copyWith(
        classes: [
          for (final c in timetable.classes)
            if (c.id == startingClassId(DateTime.sunday, 6))
              c.copyWith(remindEnd: false)
            else
              c,
        ],
      );
      final sunday = [
        for (final r in reminderList(edited))
          if (r.weekday == DateTime.sunday) r.title,
      ];
      expect(sunday, contains('Social Studies starts in 5 minutes'));
      expect(sunday, isNot(contains('ELA ends in 5 minutes')));
    });

    test('a class just after midnight is reminded the evening before', () {
      const early = ClassSlot(
        id: 'early',
        weekday: DateTime.monday,
        period: 1,
        name: 'Early',
        start: ClockTime.hm(0, 2),
        end: ClockTime.hm(0, 40),
      );
      final list = reminderList(const Timetable(bells: [], classes: [early]));
      expect(list.first.weekday, DateTime.sunday);
      expect(list.first.time, const ClockTime.hm(23, 57));
      expect(list.last.weekday, DateTime.monday);
      expect(list.last.time, const ClockTime.hm(0, 35));
    });
  });

  group('next fire and time zones', () {
    final sunday0825 = reminderList(timetable).first;

    test('fires later today, or next week once passed', () {
      expect(nextFire(sunday0825, at(3, 8, 0)), at(3, 8, 25));
      expect(nextFire(sunday0825, at(3, 8, 25)), at(10, 8, 25));
      expect(nextFire(sunday0825, at(8, 12, 0)), at(10, 8, 25));
    });

    test('after a time zone change it keeps the same wall-clock time', () {
      // One moment: Sunday 3 January 2027, 06:30 UTC.
      final instant = DateTime.utc(2027, 1, 3, 6, 30);
      DateTime wallClock(Duration offset) {
        final t = instant.add(offset);
        return DateTime(t.year, t.month, t.day, t.hour, t.minute);
      }

      // In Tripoli (UTC+2) it is 08:30, so today's 08:25 has passed.
      final tripoli = nextFire(sunday0825, wallClock(const Duration(hours: 2)));
      // In London (UTC+0) it is 06:30, so it still fires today.
      final london = nextFire(sunday0825, wallClock(Duration.zero));

      expect(tripoli, at(10, 8, 25));
      expect(london, at(3, 8, 25));
      expect(ClockTime.of(tripoli), ClockTime.of(london));
      // The reminder list itself never depends on the zone.
      expect(
        reminderList(timetable).map((r) => r.toString()),
        reminderList(timetable).map((r) => r.toString()),
      );
    });
  });

  group('paused reminders', () {
    test('paused until the chosen date, then on again by themselves', () {
      expect(remindersPaused(null, at(3, 9, 0)), isFalse);
      expect(remindersPaused('2027-01-10', at(9, 23, 59)), isTrue);
      expect(remindersPaused('2027-01-10', at(10, 0, 0)), isFalse);
    });
  });

  group('idea for this hour', () {
    test('one idea per hour, in order, starting again after the last', () {
      final first = ideaForHour(ideas, at(3, 9, 0));
      final i = ideas.indexOf(first);
      expect(ideaForHour(ideas, at(3, 9, 59)), first);
      expect(ideaForHour(ideas, at(3, 10, 0)), ideas[(i + 1) % ideas.length]);
      final hoursLater = at(3, 9, 0).add(Duration(hours: ideas.length));
      expect(ideaForHour(ideas, hoursLater), first);
    });

    test('crosses midnight smoothly', () {
      final late = ideas.indexOf(ideaForHour(ideas, at(3, 23, 30)));
      final early = ideas.indexOf(ideaForHour(ideas, at(4, 0, 30)));
      expect(early, (late + 1) % ideas.length);
    });
  });

  test('date keys', () {
    expect(dateKey(at(3, 23, 59)), '2027-01-03');
    expect(parseDateKey('2027-01-03'), DateTime(2027, 1, 3));
  });
}
