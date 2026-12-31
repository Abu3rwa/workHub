import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:teachhope/models/idea.dart';
import 'package:teachhope/models/timetable.dart';
import 'package:teachhope/services/app_controller.dart';
import 'package:teachhope/services/home_widget.dart';
import 'package:teachhope/services/reminders.dart';
import 'package:teachhope/services/storage.dart';

/// Records rebuilds instead of scheduling real notifications.
class FakeReminders implements ReminderScheduler {
  int rebuilds = 0;
  Timetable? lastTimetable;
  String? lastPause;
  bool permissionAsked = false;

  @override
  Future<void> rebuild(Timetable timetable, {String? pausedUntil}) async {
    rebuilds++;
    lastTimetable = timetable;
    lastPause = pausedUntil;
  }

  @override
  Future<ReminderHealth> health() async => const ReminderHealth(
    notificationsAllowed: true,
    exactAlarmsAllowed: true,
    batteryMayDelay: false,
  );

  @override
  Future<bool> requestPermission() async => permissionAsked = true;

  @override
  Future<void> sendTest() async {}

  @override
  Future<void> openBatterySettings() async {}

  @override
  Future<void> openExactAlarmSettings() async {}

  @override
  Future<void> openNotificationSettings() async {}
}

/// Records the weeks sent to the home screen widget.
class FakeWidgetBridge extends HomeWidgetBridge {
  FakeWidgetBridge();

  final List<String> sent = [];

  /// What the next takeOpenRequest returns.
  String? openRequest;

  @override
  Future<void> update(Timetable timetable, List<Idea> ideas) async {
    sent.add(encodeForWidget(timetable, ideas));
  }

  @override
  Future<String?> takeOpenRequest() async {
    final r = openRequest;
    openRequest = null;
    return r;
  }
}

/// Wednesday 6 January 2027, 12:20: between Wednesday's P3 ELA and P6 ELA.
DateTime wednesdayNoon() => DateTime(2027, 1, 6, 12, 20);

/// A loaded controller with fresh storage and a fixed clock.
Future<(AppController, FakeReminders)> makeController({
  DateTime Function()? clock,
  Map<String, Object> saved = const {},
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final reminders = FakeReminders();
  final controller = AppController(
    storage: await Storage.open(),
    reminders: reminders,
    clock: clock ?? wednesdayNoon,
    random: Random(7),
    widget: FakeWidgetBridge(),
  );
  await controller.load();
  return (controller, reminders);
}
