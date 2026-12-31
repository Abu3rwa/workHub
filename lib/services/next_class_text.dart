import '../models/timetable.dart';
import 'schedule.dart';
import 'words.dart';

/// The three lines of the next-class header.
class NextClassText {
  const NextClassText(this.kicker, this.name, this.detail);

  /// "Next, in 25 min", "Now, ends 13:35" or "Next: Sunday 08:30".
  final String kicker;

  /// The class name, shown large.
  final String name;

  /// "Period 6, 12:45 – 13:35".
  final String detail;

  @override
  String toString() => '$kicker | $name | $detail';
}

/// What the header says at [now].
NextClassText nextClassText(Timetable timetable, DateTime now) {
  final on = classOnNow(timetable, now);
  if (on != null) {
    return NextClassText(
      'Now, ends ${on.end.format()}',
      on.name,
      'Period ${on.period}, ${on.start.format()} – ${on.end.format()}',
    );
  }
  final next = nextClass(timetable, now);
  if (next == null) {
    return const NextClassText(
      'No classes',
      'Free',
      'Add a class in the timetable',
    );
  }
  final slot = next.slot;
  final detail =
      'Period ${slot.period}, ${slot.start.format()} – ${slot.end.format()}';
  final sameDay =
      next.startsAt.year == now.year &&
      next.startsAt.month == now.month &&
      next.startsAt.day == now.day;
  if (sameDay) {
    final minutes = next.minutesFrom(now);
    final kicker = minutes < 60
        ? 'Next, in $minutes min'
        : 'Next, at ${slot.start.format()}';
    return NextClassText(kicker, slot.name, detail);
  }
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final isTomorrow =
      next.startsAt.year == tomorrow.year &&
      next.startsAt.month == tomorrow.month &&
      next.startsAt.day == tomorrow.day;
  final when = isTomorrow ? 'Tomorrow' : weekdayName(next.startsAt.weekday);
  return NextClassText('Next: $when ${slot.start.format()}', slot.name, detail);
}
