import 'clock_time.dart';

/// One class in the weekly timetable.
class ClassSlot {
  const ClassSlot({
    required this.id,
    required this.weekday,
    required this.period,
    required this.name,
    required this.start,
    required this.end,
    this.remindStart = true,
    this.remindEnd = true,
  });

  factory ClassSlot.fromJson(Map<String, dynamic> json) => ClassSlot(
    id: json['id'] as String,
    weekday: json['weekday'] as int,
    period: json['period'] as int,
    name: json['name'] as String,
    start: ClockTime.parse(json['start'] as String),
    end: ClockTime.parse(json['end'] as String),
    remindStart: json['remindStart'] as bool? ?? true,
    remindEnd: json['remindEnd'] as bool? ?? true,
  );

  /// A stable id, kept when the class is edited.
  final String id;

  /// [DateTime.monday] (1) to [DateTime.sunday] (7).
  final int weekday;

  /// The period row it sits in, 1 to 8.
  final int period;

  final String name;
  final ClockTime start;
  final ClockTime end;

  /// Remind 5 minutes before the class starts.
  final bool remindStart;

  /// Remind 5 minutes before the class ends.
  final bool remindEnd;

  /// True while [time] is inside the class: from the start, up to the end.
  bool isOnAt(ClockTime time) => !time.isBefore(start) && time.isBefore(end);

  ClassSlot copyWith({
    int? weekday,
    int? period,
    String? name,
    ClockTime? start,
    ClockTime? end,
    bool? remindStart,
    bool? remindEnd,
  }) => ClassSlot(
    id: id,
    weekday: weekday ?? this.weekday,
    period: period ?? this.period,
    name: name ?? this.name,
    start: start ?? this.start,
    end: end ?? this.end,
    remindStart: remindStart ?? this.remindStart,
    remindEnd: remindEnd ?? this.remindEnd,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'weekday': weekday,
    'period': period,
    'name': name,
    'start': start.format(),
    'end': end.format(),
    'remindStart': remindStart,
    'remindEnd': remindEnd,
  };

  @override
  bool operator ==(Object other) =>
      other is ClassSlot &&
      other.id == id &&
      other.weekday == weekday &&
      other.period == period &&
      other.name == name &&
      other.start == start &&
      other.end == end &&
      other.remindStart == remindStart &&
      other.remindEnd == remindEnd;

  @override
  int get hashCode => Object.hash(
    id,
    weekday,
    period,
    name,
    start,
    end,
    remindStart,
    remindEnd,
  );

  @override
  String toString() => '$name (${start.format()}-${end.format()})';
}
