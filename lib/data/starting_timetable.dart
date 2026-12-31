import '../models/bell.dart';
import '../models/class_slot.dart';
import '../models/clock_time.dart';
import '../models/timetable.dart';

/// The bell times from the brief.
const List<Bell> startingBells = [
  Bell(period: 1, start: ClockTime.hm(8, 30), end: ClockTime.hm(9, 25)),
  Bell(period: 2, start: ClockTime.hm(9, 25), end: ClockTime.hm(10, 15)),
  Bell(period: 3, start: ClockTime.hm(10, 15), end: ClockTime.hm(11, 5)),
  Bell(period: 4, start: ClockTime.hm(11, 5), end: ClockTime.hm(11, 55)),
  Bell(period: 5, start: ClockTime.hm(11, 55), end: ClockTime.hm(12, 45)),
  Bell(period: 6, start: ClockTime.hm(12, 45), end: ClockTime.hm(13, 35)),
  Bell(period: 7, start: ClockTime.hm(13, 35), end: ClockTime.hm(14, 25)),
  Bell(period: 8, start: ClockTime.hm(14, 25), end: ClockTime.hm(15, 20)),
];

/// Classes by weekday and period. Friday and Saturday are days off.
const Map<int, Map<int, String>> _startingClasses = {
  DateTime.sunday: {
    1: 'CL Meeting',
    4: 'Homeroom',
    6: 'ELA',
    7: 'Social Studies',
  },
  DateTime.monday: {
    1: 'Homeroom',
    3: 'Literacy',
    4: 'ELA',
    7: 'Social Studies',
  },
  DateTime.tuesday: {1: 'Social Studies', 2: 'Literacy', 4: 'ELA', 6: 'ELA'},
  DateTime.wednesday: {3: 'ELA', 6: 'ELA', 7: 'Literacy', 8: 'Social Studies'},
  DateTime.thursday: {1: 'ELA', 2: 'CT Meeting', 8: 'Homeroom'},
};

/// A stable id for a starting class, such as "d7-p6".
String startingClassId(int weekday, int period) => 'd$weekday-p$period';

/// The timetable the app starts with, and "Reset to the starting timetable".
Timetable startingTimetable() {
  final classes = <ClassSlot>[];
  for (final day in _startingClasses.entries) {
    for (final slot in day.value.entries) {
      final bell = startingBells.firstWhere((b) => b.period == slot.key);
      classes.add(
        ClassSlot(
          id: startingClassId(day.key, slot.key),
          weekday: day.key,
          period: slot.key,
          name: slot.value,
          start: bell.start,
          end: bell.end,
        ),
      );
    }
  }
  return Timetable(bells: List.of(startingBells), classes: classes);
}
