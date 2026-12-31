import 'package:flutter/services.dart';

import '../models/timetable.dart';

/// The week as the home screen widget reads it: one class per line,
/// `weekday|startMinute|endMinute|period|name`, Monday = 1.
String encodeWeekForWidget(Timetable timetable) {
  final classes = [...timetable.classes]
    ..sort((a, b) {
      final day = a.weekday.compareTo(b.weekday);
      return day != 0 ? day : a.start.minutes.compareTo(b.start.minutes);
    });
  return [
    for (final c in classes)
      [
        c.weekday,
        c.start.minutes,
        c.end.minutes,
        c.period,
        c.name.replaceAll(RegExp(r'[|\r\n]'), ' ').trim(),
      ].join('|'),
  ].join('\n');
}

/// Sends the week to the Android home screen widget.
class HomeWidgetBridge {
  const HomeWidgetBridge();

  static const MethodChannel _system = MethodChannel(
    'com.teachhope.app/system',
  );

  Future<void> update(Timetable timetable) async {
    try {
      await _system.invokeMethod<void>(
        'updateWidget',
        encodeWeekForWidget(timetable),
      );
    } on Object {
      // No widget support here (tests, or an older build): nothing to do.
    }
  }
}
