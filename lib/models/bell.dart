import 'clock_time.dart';

/// One period's bell times.
class Bell {
  const Bell({required this.period, required this.start, required this.end});

  factory Bell.fromJson(Map<String, dynamic> json) => Bell(
    period: json['period'] as int,
    start: ClockTime.parse(json['start'] as String),
    end: ClockTime.parse(json['end'] as String),
  );

  final int period;
  final ClockTime start;
  final ClockTime end;

  Map<String, dynamic> toJson() => {
    'period': period,
    'start': start.format(),
    'end': end.format(),
  };

  @override
  bool operator ==(Object other) =>
      other is Bell &&
      other.period == period &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(period, start, end);
}
