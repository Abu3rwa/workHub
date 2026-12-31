import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/clock_time.dart';
import '../models/timetable.dart';
import 'schedule.dart';
import 'storage.dart';

/// What the app needs from the reminder system. Tests use a fake.
abstract class ReminderScheduler {
  /// Cancels every class reminder and schedules them again from [timetable].
  /// While [pausedUntil] is in the future, each reminder's first ring is on
  /// or after that date, so reminders start again by themselves.
  Future<void> rebuild(Timetable timetable, {String? pausedUntil});

  Future<ReminderHealth> health();

  /// Sends a test reminder in 10 seconds.
  Future<void> sendTest();

  /// Asks for notification permission. Returns whether it was granted.
  Future<bool> requestPermission();

  Future<void> openNotificationSettings();
  Future<void> openExactAlarmSettings();
  Future<void> openBatterySettings();
}

/// What "Check reminders" shows.
class ReminderHealth {
  const ReminderHealth({
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
    required this.batteryMayDelay,
  });

  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;

  /// True when battery saving is on for the app, which can delay reminders.
  final bool batteryMayDelay;
}

/// The first local moment [reminder] should ring, given a pause.
///
/// With no pause (or a pause already over) it is the next ring after [now].
/// While paused, it is the first ring on or after the start of the pause's
/// end date.
DateTime firstRing(Reminder reminder, DateTime now, {String? pausedUntil}) {
  if (remindersPaused(pausedUntil, now)) {
    final resume = parseDateKey(pausedUntil!);
    return nextFire(reminder, resume.subtract(const Duration(minutes: 1)));
  }
  return nextFire(reminder, now);
}

const String _channelId = 'class_reminders';
const String _channelName = 'Class reminders';
const String markDoneAction = 'mark_done';
const MethodChannel _system = MethodChannel('com.teachhope.app/system');

/// Payload format: `classId|weekday`, so "Mark done" can tick the class on
/// the right day without opening the app.
String reminderPayload(Reminder r) => '${r.classId}|${r.weekday}';

/// Handles "Mark done" from a notification, also when the app is closed.
@pragma('vm:entry-point')
Future<void> onReminderAction(NotificationResponse response) async {
  if (response.actionId != markDoneAction) return;
  final payload = response.payload ?? '';
  final classId = payload.split('|').first;
  if (classId.isEmpty) return;
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await Storage.open();
  final data = await storage.load();
  final key = dateKey(DateTime.now());
  final ticks = {
    for (final e in data.ticks.entries) e.key: {...e.value},
  };
  ticks.putIfAbsent(key, () => <String>{}).add(classId);
  await storage.save(data.copyWith(ticks: ticks));
}

/// The real reminder system, using flutter_local_notifications.
class LocalReminders implements ReminderScheduler {
  LocalReminders({required this.onMarkDone});

  /// Called when "Mark done" is pressed while the app is running.
  final Future<void> Function(String classId) onMarkDone;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String? _zone;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_teachhope'),
      ),
      onDidReceiveNotificationResponse: (response) async {
        if (response.actionId == markDoneAction) {
          final id = (response.payload ?? '').split('|').first;
          if (id.isNotEmpty) await onMarkDone(id);
        }
      },
      onDidReceiveBackgroundNotificationResponse: onReminderAction,
    );
    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Five minutes before each class starts and ends.',
        importance: Importance.high,
      ),
    );
    _ready = true;
  }

  /// Uses the phone's own time zone, read fresh each time, so a change of
  /// zone is picked up on the next rebuild.
  Future<tz.Location> _location() async {
    final info = await FlutterTimezone.getLocalTimezone();
    _zone = info.identifier;
    try {
      final location = tz.getLocation(info.identifier);
      tz.setLocalLocation(location);
      return location;
    } on Object {
      return tz.UTC;
    }
  }

  /// The zone used by the last rebuild.
  String? get zone => _zone;

  NotificationDetails _details(bool withMarkDone) => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      actions: withMarkDone
          ? const [AndroidNotificationAction(markDoneAction, 'Mark done')]
          : const [],
    ),
  );

  Future<AndroidScheduleMode> _mode() async {
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    return exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  @override
  Future<void> rebuild(Timetable timetable, {String? pausedUntil}) async {
    await _init();
    await _plugin.cancelAllPendingNotifications();
    final location = await _location();
    final mode = await _mode();
    final now = DateTime.now();
    for (final r in reminderList(timetable)) {
      final local = firstRing(r, now, pausedUntil: pausedUntil);
      final at = tz.TZDateTime(
        location,
        local.year,
        local.month,
        local.day,
        local.hour,
        local.minute,
      );
      try {
        await _plugin.zonedSchedule(
          id: r.id,
          title: r.title,
          body: r.body,
          scheduledDate: at,
          payload: reminderPayload(r),
          notificationDetails: _details(r.hasMarkDone),
          androidScheduleMode: mode,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      } on Object catch (e) {
        debugPrint('Could not schedule reminder ${r.id}: $e');
      }
    }
  }

  @override
  Future<ReminderHealth> health() async {
    await _init();
    final notifications = await _android?.areNotificationsEnabled() ?? false;
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    var battery = false;
    try {
      battery =
          !(await _system.invokeMethod<bool>(
                'isIgnoringBatteryOptimizations',
              ) ??
              true);
    } on Object {
      battery = false;
    }
    return ReminderHealth(
      notificationsAllowed: notifications,
      exactAlarmsAllowed: exact,
      batteryMayDelay: battery,
    );
  }

  @override
  Future<void> sendTest() async {
    await _init();
    final location = await _location();
    final at = tz.TZDateTime.now(location).add(const Duration(seconds: 10));
    await _plugin.zonedSchedule(
      id: 9999,
      title: 'Test reminder',
      body: 'Reminders from TeachHope are working.',
      scheduledDate: at,
      notificationDetails: _details(false),
      androidScheduleMode: await _mode(),
    );
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  Future<void> _open(String method) async {
    try {
      await _system.invokeMethod<void>(method);
    } on Object catch (e) {
      debugPrint('Could not open settings ($method): $e');
    }
  }

  @override
  Future<void> openNotificationSettings() => _open('openNotificationSettings');

  @override
  Future<void> openExactAlarmSettings() => _open('openExactAlarmSettings');

  @override
  Future<void> openBatterySettings() => _open('openBatterySettings');
}

/// Reads the reminder times shown on the Edit class screen.
String ringsAt(ClockTime time) {
  final m = time.minutes - reminderLeadMinutes;
  return ClockTime((m + ClockTime.minutesPerDay) % ClockTime.minutesPerDay)
      .format();
}
