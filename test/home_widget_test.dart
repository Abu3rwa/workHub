import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/data/starting_timetable.dart';
import 'package:teachhope/models/class_slot.dart';
import 'package:teachhope/models/clock_time.dart';
import 'package:teachhope/models/timetable.dart';
import 'package:teachhope/services/home_widget.dart';

void main() {
  test('the widget gets one line per class, in week order', () {
    final lines = encodeWeekForWidget(startingTimetable()).split('\n');
    expect(lines, hasLength(startingTimetable().classes.length));
    expect(
      lines.first,
      '1|480|525|1|Homeroom'.replaceFirst('480|525', '510|565'),
    );
    for (final line in lines) {
      expect(line.split('|'), hasLength(5));
    }
  });

  test('a name with a bar or a new line cannot break a line', () {
    final t = Timetable(
      bells: startingBells,
      classes: const [
        ClassSlot(
          id: 'x',
          weekday: 2,
          period: 3,
          name: 'Art | Craft\nClub',
          start: ClockTime.hm(9, 0),
          end: ClockTime.hm(9, 45),
        ),
      ],
    );
    expect(encodeWeekForWidget(t), '2|540|585|3|Art   Craft Club');
  });
}
