import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/data/ideas.dart';
import 'package:teachhope/data/starting_timetable.dart';

import 'package:teachhope/services/home_widget.dart';
import 'package:teachhope/services/schedule.dart';

void main() {
  final data = jsonDecode(
    encodeForWidget(startingTimetable(), ideas),
  ) as Map<String, dynamic>;

  test('the widget gets every class, in week order', () {
    final week = data['week'] as List;
    expect(week, hasLength(startingTimetable().classes.length));
    expect(week.first, {
      'd': 1,
      's': 510,
      'e': 565,
      'p': 1,
      'id': 'd1-p1',
      'n': 'Homeroom',
    });
  });

  test('the widget gets all 100 ideas with their finding', () {
    final list = data['ideas'] as List;
    expect(list, hasLength(100));
    expect(list.first, {
      'n': 1,
      't': ideas.first.title,
      'y': ideas.first.tryLine,
      'w': ideas.first.why,
    });
  });

  test('the widget idea rule matches ideaForHour', () {
    // The widget uses ideas[hoursSinceEpoch(wall clock as UTC) % length].
    final now = DateTime(2027, 1, 6, 14, 20);
    final hours =
        DateTime.utc(2027, 1, 6, 14).millisecondsSinceEpoch ~/ 3600000;
    expect(ideaForHour(ideas, now), ideas[hours % ideas.length]);
  });
}
