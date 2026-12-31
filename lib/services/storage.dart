import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/starting_timetable.dart';
import '../models/app_data.dart';

/// Saves and loads [AppData] as one versioned JSON string on the phone.
class Storage {
  Storage(this._prefs);

  /// Opens the phone's app storage.
  static Future<Storage> open() async =>
      Storage(await SharedPreferences.getInstance());

  static const String dataKey = 'teachhope.data';

  /// Where unreadable data is kept, so a bad save is never silently lost.
  static const String unreadableKey = 'teachhope.data.unreadable';

  final SharedPreferences _prefs;

  /// The saved data, or the starting data on first run. If the saved JSON
  /// can't be read, it is kept under [unreadableKey] and the app starts fresh.
  Future<AppData> load() async {
    // Another part of the app (a notification's "Mark done" or the home
    // screen widget) may have saved since this copy was read.
    await _prefs.reload();
    final raw = _prefs.getString(dataKey);
    if (raw == null) return AppData(timetable: startingTimetable());
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return AppData.fromJson(json, fallbackTimetable: startingTimetable());
    } on Object {
      await _prefs.setString(unreadableKey, raw);
      return AppData(timetable: startingTimetable());
    }
  }

  Future<void> save(AppData data) =>
      _prefs.setString(dataKey, jsonEncode(data.toJson()));
}
