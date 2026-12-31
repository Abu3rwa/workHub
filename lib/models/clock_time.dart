/// A time of day on the wall clock, in whole minutes after midnight.
///
/// It has no date and no time zone, so a class at 08:30 stays at 08:30
/// whichever zone the phone is in.
class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.minutes)
    : assert(minutes >= 0 && minutes < minutesPerDay);

  /// Builds a time from hours and minutes, such as `ClockTime.hm(8, 30)`.
  const ClockTime.hm(int hour, int minute) : this(hour * 60 + minute);

  /// Reads "08:30".
  factory ClockTime.parse(String text) {
    final parts = text.split(':');
    if (parts.length != 2) throw FormatException('Not a time: $text');
    return ClockTime.hm(int.parse(parts[0]), int.parse(parts[1]));
  }

  /// The wall-clock time of [moment].
  factory ClockTime.of(DateTime moment) =>
      ClockTime.hm(moment.hour, moment.minute);

  static const int minutesPerDay = 24 * 60;

  final int minutes;

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  bool isBefore(ClockTime other) => minutes < other.minutes;
  bool isAfter(ClockTime other) => minutes > other.minutes;

  /// "08:30", always 24-hour, as the timetable shows it.
  String format() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(ClockTime other) => minutes.compareTo(other.minutes);

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.minutes == minutes;

  @override
  int get hashCode => minutes.hashCode;

  @override
  String toString() => format();
}
