import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/idea.dart';
import '../models/timetable.dart';

/// What the home screen widget needs, as JSON.
///
/// - `week`: every class (`d` weekday with Monday = 1, `s` and `e` start
///   and end in minutes after midnight, `p` period, `id`, `n` name).
/// - `ideas`: the ideas in feed order (`n` number, `t` title, `y` the Try
///   line, `w` why it works). The widget shows `ideas[hours % length]`,
///   the same rule as ideaForHour in schedule.dart.
///
/// The widget reads and writes ticks in the app's own saved data, so the
/// app and the widget always agree.
String encodeForWidget(Timetable timetable, List<Idea> ideas) {
  final classes = [...timetable.classes]
    ..sort((a, b) {
      final day = a.weekday.compareTo(b.weekday);
      return day != 0 ? day : a.start.minutes.compareTo(b.start.minutes);
    });
  return jsonEncode({
    'week': [
      for (final c in classes)
        {
          'd': c.weekday,
          's': c.start.minutes,
          'e': c.end.minutes,
          'p': c.period,
          'id': c.id,
          'n': c.name,
        },
    ],
    'ideas': [
      for (final i in ideas)
        {'n': i.number, 't': i.title, 'y': i.tryLine, 'w': i.why},
    ],
  });
}

/// Talks to the Android home screen widget and to what it asks the app to
/// open.
class HomeWidgetBridge {
  const HomeWidgetBridge();

  static const MethodChannel _system = MethodChannel(
    'com.teachhope.app/system',
  );

  /// Sends the week and ideas, and redraws the widget.
  Future<void> update(Timetable timetable, List<Idea> ideas) async {
    try {
      await _system.invokeMethod<void>(
        'updateWidget',
        encodeForWidget(timetable, ideas),
      );
    } on Object {
      // No widget support here (tests, or an older build): nothing to do.
    }
  }

  /// What a tap on the widget asked to open, once: "today", "idea:12", or
  /// null.
  Future<String?> takeOpenRequest() async {
    try {
      return await _system.invokeMethod<String>('takeOpenRequest');
    } on Object {
      return null;
    }
  }
}
