/// Plain English date words, so the app needs no date library.
const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String weekdayName(int weekday) => weekdayNames[weekday - 1];

/// "Thursday 31 Dec".
String dayAndDate(DateTime d) =>
    '${weekdayName(d.weekday)} ${d.day} ${monthShort[d.month - 1]}';
