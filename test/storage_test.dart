import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teachhope/data/starting_timetable.dart';
import 'package:teachhope/models/app_data.dart';
import 'package:teachhope/models/clock_time.dart';
import 'package:teachhope/services/storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Storage> openWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return Storage.open();
  }

  test('first run starts with the starting timetable', () async {
    final storage = await openWith({});
    final data = await storage.load();
    expect(data.timetable.classes, hasLength(19));
    expect(data.settings.firstRunDone, isFalse);
  });

  test('an edit survives a save and a fresh load', () async {
    final storage = await openWith({});
    final start = await storage.load();
    final edited = start.copyWith(
      timetable: start.timetable.copyWith(
        classes: [
          for (final c in start.timetable.classes)
            c.id == startingClassId(DateTime.sunday, 6)
                ? c.copyWith(name: 'Grammar', end: const ClockTime.hm(13, 30))
                : c,
        ],
      ),
      ticks: {
        '2027-01-03': {startingClassId(DateTime.sunday, 1)},
      },
      savedIdeas: {3, 1},
      triedIdeas: {1: '2027-01-03'},
      settings: const AppSettings(
        pausedUntil: '2027-01-10',
        lastPage: 7,
        feedOrder: [3, 1, 2],
        firstRunDone: true,
      ),
    );
    await storage.save(edited);

    final reopened = await Storage.open();
    final loaded = await reopened.load();
    final grammar = loaded.timetable.classes.firstWhere(
      (c) => c.id == startingClassId(DateTime.sunday, 6),
    );
    expect(grammar.name, 'Grammar');
    expect(grammar.end, const ClockTime.hm(13, 30));
    expect(loaded.ticks['2027-01-03'], {startingClassId(DateTime.sunday, 1)});
    expect(loaded.savedIdeas, {1, 3});
    expect(loaded.triedIdeas, {1: '2027-01-03'});
    expect(loaded.settings.pausedUntil, '2027-01-10');
    expect(loaded.settings.lastPage, 7);
    expect(loaded.settings.feedOrder, [3, 1, 2]);
    expect(loaded.settings.firstRunDone, isTrue);
  });

  test('saved JSON carries a version number', () async {
    final storage = await openWith({});
    await storage.save(await storage.load());
    final prefs = await SharedPreferences.getInstance();
    final json = jsonDecode(prefs.getString(Storage.dataKey)!) as Map;
    expect(json['version'], AppData.currentVersion);
  });

  test('old data with no version is upgraded', () async {
    final storage = await openWith({
      Storage.dataKey: jsonEncode({
        'timetable': startingTimetable().toJson(),
        'savedIdeas': [5],
      }),
    });
    final data = await storage.load();
    expect(data.savedIdeas, {5});
    expect(data.settings.lastPage, 0);
  });

  test('unreadable data is kept aside and the app starts fresh', () async {
    final storage = await openWith({Storage.dataKey: '{not json'});
    final data = await storage.load();
    expect(data.timetable.classes, hasLength(19));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(Storage.unreadableKey), '{not json');
  });

  test('data from a newer app version is kept aside, not overwritten', () {
    expect(
      () => AppData.migrate({'version': AppData.currentVersion + 1}),
      throwsFormatException,
    );
  });
}
