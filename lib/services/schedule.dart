import '../models/class_slot.dart';
import '../models/clock_time.dart';
import '../models/idea.dart';
import '../models/timetable.dart';

// All date and class logic lives here as pure functions. Each one takes
// "now" (a local wall-clock DateTime) as an input, so tests can pick any day,
// hour or time zone.

/// The key for a date in saved data: "2027-01-03".
String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Reads a [dateKey] back into a local date at midnight.
DateTime parseDateKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// The classes on [weekday] ([DateTime.monday] to [DateTime.sunday]),
/// earliest first.
List<ClassSlot> classesForDay(Timetable timetable, int weekday) {
  final list = [
    for (final c in timetable.classes)
      if (c.weekday == weekday) c,
  ];
  list.sort((a, b) {
    final byStart = a.start.compareTo(b.start);
    return byStart != 0 ? byStart : a.period.compareTo(b.period);
  });
  return list;
}

/// True when [weekday] has no classes.
bool isDayOff(Timetable timetable, int weekday) =>
    classesForDay(timetable, weekday).isEmpty;

/// The class that is on at [now], or null.
ClassSlot? classOnNow(Timetable timetable, DateTime now) {
  final time = ClockTime.of(now);
  for (final c in classesForDay(timetable, now.weekday)) {
    if (c.isOnAt(time)) return c;
  }
  return null;
}

/// A class and the moment it next starts.
class UpcomingClass {
  const UpcomingClass(this.slot, this.startsAt);

  final ClassSlot slot;

  /// Local wall-clock start.
  final DateTime startsAt;

  /// Whole minutes from [now] to the start, rounded up.
  int minutesFrom(DateTime now) {
    final seconds = startsAt.difference(now).inSeconds;
    return (seconds / 60).ceil();
  }

  @override
  String toString() => '${slot.name} at $startsAt';
}

/// The next class to start after [now]: later today, or on a later day up to
/// a week ahead. A class that is already on does not count. Null when the
/// timetable has no classes.
UpcomingClass? nextClass(Timetable timetable, DateTime now) {
  final time = ClockTime.of(now);
  final today = DateTime(now.year, now.month, now.day);
  for (var offset = 0; offset <= 7; offset++) {
    final day = DateTime(today.year, today.month, today.day + offset);
    for (final c in classesForDay(timetable, day.weekday)) {
      if (offset == 0 && !c.start.isAfter(time)) continue;
      return UpcomingClass(
        c,
        DateTime(day.year, day.month, day.day, c.start.hour, c.start.minute),
      );
    }
  }
  return null;
}

/// How many of the day's classes are ticked.
class DoneCount {
  const DoneCount(this.done, this.total);

  final int done;
  final int total;

  /// "1 of 4 done".
  String get label => '$done of $total done';

  @override
  bool operator ==(Object other) =>
      other is DoneCount && other.done == done && other.total == total;

  @override
  int get hashCode => Object.hash(done, total);

  @override
  String toString() => label;
}

/// Ticks counted only for classes that are still on that day's timetable.
DoneCount doneCount(
  Timetable timetable,
  Map<String, Set<String>> ticks,
  DateTime date,
) {
  final classes = classesForDay(timetable, date.weekday);
  final ticked = ticks[dateKey(date)] ?? const <String>{};
  final done = classes.where((c) => ticked.contains(c.id)).length;
  return DoneCount(done, classes.length);
}

/// Which way a reminder points.
enum ReminderKind { start, end }

/// A weekly reminder at a wall-clock time.
class Reminder {
  const Reminder({
    required this.id,
    required this.weekday,
    required this.time,
    required this.kind,
    required this.classId,
    required this.title,
    required this.body,
  });

  /// Notification id, unique within one reminder list.
  final int id;

  /// Day it fires on (may be the day before the class if the class starts
  /// within 5 minutes of midnight).
  final int weekday;

  /// Wall-clock time it fires.
  final ClockTime time;

  final ReminderKind kind;
  final String classId;
  final String title;
  final String body;

  /// Whether the notification carries the "Mark done" action.
  bool get hasMarkDone => kind == ReminderKind.end;

  @override
  String toString() => '$weekday ${time.format()} $title | $body';
}

/// The days of the week as the timetable shows them, Sunday first.
const List<int> schoolWeekOrder = [
  DateTime.sunday,
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
  DateTime.saturday,
];

/// How long before a start or end a reminder fires.
const int reminderLeadMinutes = 5;

/// Every weekly reminder for [timetable], in weekly order from Sunday.
///
/// - Before class: "ELA starts in 5 minutes", "Period 6, 12:45 – 13:35".
/// - Before the end: "ELA ends in 5 minutes", "Next: Literacy at 13:35" or
///   "Last class today". It has a "Mark done" action.
/// - When one class ends as the next begins, only the "ends" reminder is
///   kept, since it already names the next class.
List<Reminder> reminderList(Timetable timetable) {
  final drafts = <_Draft>[];
  for (final weekday in schoolWeekOrder) {
    final day = classesForDay(timetable, weekday);
    for (var i = 0; i < day.length; i++) {
      final c = day[i];
      if (c.remindStart) {
        final endsAsThisBegins = day.any(
          (other) =>
              !identical(other, c) && other.remindEnd && other.end == c.start,
        );
        if (!endsAsThisBegins) {
          drafts.add(
            _Draft(
              weekday: weekday,
              minutes: c.start.minutes - reminderLeadMinutes,
              kind: ReminderKind.start,
              slot: c,
              title: '${c.name} starts in $reminderLeadMinutes minutes',
              body:
                  'Period ${c.period}, ${c.start.format()} – ${c.end.format()}',
            ),
          );
        }
      }
      if (c.remindEnd) {
        ClassSlot? next;
        for (final other in day) {
          if (identical(other, c)) continue;
          if (!other.start.isBefore(c.end)) {
            next = other;
            break;
          }
        }
        drafts.add(
          _Draft(
            weekday: weekday,
            minutes: c.end.minutes - reminderLeadMinutes,
            kind: ReminderKind.end,
            slot: c,
            title: '${c.name} ends in $reminderLeadMinutes minutes',
            body: next == null
                ? 'Last class today'
                : 'Next: ${next.name} at ${next.start.format()}',
          ),
        );
      }
    }
  }

  final reminders = <Reminder>[];
  for (final d in drafts) {
    var weekday = d.weekday;
    var minutes = d.minutes;
    if (minutes < 0) {
      // A class just after midnight: remind late the evening before.
      minutes += ClockTime.minutesPerDay;
      weekday = weekday == 1 ? 7 : weekday - 1;
    }
    reminders.add(
      Reminder(
        id: reminders.length + 1,
        weekday: weekday,
        time: ClockTime(minutes),
        kind: d.kind,
        classId: d.slot.id,
        title: d.title,
        body: d.body,
      ),
    );
  }
  return reminders;
}

class _Draft {
  const _Draft({
    required this.weekday,
    required this.minutes,
    required this.kind,
    required this.slot,
    required this.title,
    required this.body,
  });

  final int weekday;
  final int minutes;
  final ReminderKind kind;
  final ClassSlot slot;
  final String title;
  final String body;
}

/// The next local wall-clock moment [reminder] fires, strictly after [now].
///
/// [now] is the phone's local time. After a time zone change the same
/// reminder still fires at the same wall-clock time in the new zone.
DateTime nextFire(Reminder reminder, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  for (var offset = 0; offset <= 7; offset++) {
    final day = DateTime(today.year, today.month, today.day + offset);
    if (day.weekday != reminder.weekday) continue;
    final at = DateTime(
      day.year,
      day.month,
      day.day,
      reminder.time.hour,
      reminder.time.minute,
    );
    if (at.isAfter(now)) return at;
  }
  throw StateError('unreachable: a weekday repeats within 8 days');
}

/// True while reminders are paused: before the start of [pausedUntil]
/// (a [dateKey]). They start again by themselves on that date.
bool remindersPaused(String? pausedUntil, DateTime now) {
  if (pausedUntil == null) return false;
  return now.isBefore(parseDateKey(pausedUntil));
}

/// The idea shown for the hour of [now], walking through [ideas] in order,
/// one per hour, and starting again after the last one.
Idea ideaForHour(List<Idea> ideas, DateTime now) {
  if (ideas.isEmpty) throw ArgumentError('No ideas');
  // Read the wall-clock fields as if they were UTC, so the count of hours
  // does not depend on the phone's time zone or daylight saving.
  final hours =
      DateTime.utc(
        now.year,
        now.month,
        now.day,
        now.hour,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerHour;
  return ideas[hours % ideas.length];
}
