import 'bell.dart';
import 'class_slot.dart';

/// The bell times and the weekly classes.
class Timetable {
  const Timetable({required this.bells, required this.classes});

  factory Timetable.fromJson(Map<String, dynamic> json) => Timetable(
    bells: [
      for (final b in json['bells'] as List)
        Bell.fromJson(b as Map<String, dynamic>),
    ],
    classes: [
      for (final c in json['classes'] as List)
        ClassSlot.fromJson(c as Map<String, dynamic>),
    ],
  );

  final List<Bell> bells;
  final List<ClassSlot> classes;

  /// The bell for [period], or null if there is none.
  Bell? bellFor(int period) {
    for (final bell in bells) {
      if (bell.period == period) return bell;
    }
    return null;
  }

  Timetable copyWith({List<Bell>? bells, List<ClassSlot>? classes}) =>
      Timetable(bells: bells ?? this.bells, classes: classes ?? this.classes);

  Map<String, dynamic> toJson() => {
    'bells': [for (final b in bells) b.toJson()],
    'classes': [for (final c in classes) c.toJson()],
  };
}
