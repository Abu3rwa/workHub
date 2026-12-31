import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/ideas.dart';
import '../data/starting_timetable.dart';
import '../models/app_data.dart';
import '../models/bell.dart';
import '../models/class_slot.dart';
import '../models/idea.dart';
import '../models/timetable.dart';
import 'feed_order.dart';
import 'home_widget.dart';
import 'reminders.dart';
import 'schedule.dart';
import 'storage.dart';

/// Holds the app's data, saves every change at once and rebuilds the
/// reminders after any change to the timetable or the pause.
class AppController extends ChangeNotifier {
  AppController({
    required this.storage,
    required this.reminders,
    DateTime Function()? clock,
    Random? random,
    this.widget = const HomeWidgetBridge(),
  }) : now = clock ?? DateTime.now,
       _random = random ?? Random();

  final Storage storage;
  final ReminderScheduler reminders;

  /// The Android home screen widget, sent the week whenever it changes.
  final HomeWidgetBridge widget;

  /// The current local time. Tests pass a fixed clock.
  final DateTime Function() now;
  final Random _random;

  late AppData _data;
  AppData get data => _data;
  Timetable get timetable => _data.timetable;

  bool _loaded = false;
  bool get loaded => _loaded;

  /// Loads saved data, fixes the feed order on first run, and rebuilds the
  /// reminders, as on every app start.
  Future<void> load() async {
    _data = await storage.load();
    if (_data.settings.feedOrder.length != ideas.length) {
      _data = _data.copyWith(
        settings: _data.settings.copyWith(
          feedOrder: shuffledFeedOrder(ideas, _random),
        ),
      );
      await storage.save(_data);
    }
    _loaded = true;
    notifyListeners();
    await _rebuildReminders();
  }

  /// Reads saved data again (after "Mark done" from a notification).
  Future<void> reload() async {
    _data = await storage.load();
    notifyListeners();
  }

  Future<void> _save({bool remindersChanged = false}) async {
    notifyListeners();
    await storage.save(_data);
    if (remindersChanged) {
      await _rebuildReminders();
    } else {
      // Ticks and other changes: the widget redraws from the saved data.
      await widget.update(_data.timetable, feedIdeas);
    }
  }

  Future<void> _rebuildReminders() async {
    await widget.update(_data.timetable, feedIdeas);
    try {
      await reminders.rebuild(
        _data.timetable,
        pausedUntil: _data.settings.pausedUntil,
      );
    } on Object catch (e) {
      debugPrint('Reminder rebuild failed: $e');
    }
  }

  // ------------------------------------------------------------ ideas

  /// Ideas in the fixed feed order.
  List<Idea> get feedIdeas {
    final byNumber = {for (final i in ideas) i.number: i};
    return [for (final n in _data.settings.feedOrder) byNumber[n]!];
  }

  bool isSaved(Idea idea) => _data.savedIdeas.contains(idea.number);

  Future<void> toggleSaved(Idea idea) async {
    final saved = {..._data.savedIdeas};
    if (!saved.remove(idea.number)) saved.add(idea.number);
    _data = _data.copyWith(savedIdeas: saved);
    await _save();
  }

  /// The date ("2027-01-03") the idea was last tried, or null.
  String? triedOn(Idea idea) => _data.triedIdeas[idea.number];

  Future<void> markTried(Idea idea) async {
    _data = _data.copyWith(
      triedIdeas: {..._data.triedIdeas, idea.number: dateKey(now())},
    );
    await _save();
  }

  Future<void> setLastPage(int index) async {
    if (index == _data.settings.lastPage) return;
    _data = _data.copyWith(settings: _data.settings.copyWith(lastPage: index));
    await storage.save(_data);
  }

  Future<void> finishFirstRun() async {
    _data = _data.copyWith(
      settings: _data.settings.copyWith(firstRunDone: true),
    );
    await _save();
  }

  // ------------------------------------------------------------ ticks

  bool isDone(ClassSlot slot, DateTime date) =>
      _data.ticks[dateKey(date)]?.contains(slot.id) ?? false;

  Future<void> toggleDone(ClassSlot slot, DateTime date) async {
    final key = dateKey(date);
    final ticks = {
      for (final e in _data.ticks.entries) e.key: {...e.value},
    };
    final day = ticks.putIfAbsent(key, () => <String>{});
    if (!day.remove(slot.id)) day.add(slot.id);
    _data = _data.copyWith(ticks: ticks);
    await _save();
  }

  /// Marks a class done today (from a notification while the app is open).
  Future<void> markDoneToday(String classId) async {
    await reload();
    final key = dateKey(now());
    final ticks = {
      for (final e in _data.ticks.entries) e.key: {...e.value},
    };
    ticks.putIfAbsent(key, () => <String>{}).add(classId);
    _data = _data.copyWith(ticks: ticks);
    await _save();
  }

  // ------------------------------------------------------------ timetable

  /// The class in [period] on [weekday], if any.
  ClassSlot? classAt(int weekday, int period) {
    for (final c in timetable.classes) {
      if (c.weekday == weekday && c.period == period) return c;
    }
    return null;
  }

  /// Class names already used, for quick choices.
  List<String> get usedNames {
    final names = {for (final c in timetable.classes) c.name}.toList()..sort();
    return names;
  }

  /// Other classes on the same day whose times overlap [slot].
  List<ClassSlot> overlapsWith(ClassSlot slot) => [
    for (final c in classesForDay(timetable, slot.weekday))
      if (c.id != slot.id &&
          c.start.isBefore(slot.end) &&
          slot.start.isBefore(c.end))
        c,
  ];

  String newClassId() =>
      'c${now().microsecondsSinceEpoch}${_random.nextInt(1000)}';

  /// Adds or replaces a class (matched by id).
  Future<void> saveClass(ClassSlot slot) async {
    final classes = [
      for (final c in timetable.classes)
        if (c.id != slot.id) c,
      slot,
    ];
    _data = _data.copyWith(timetable: timetable.copyWith(classes: classes));
    await _save(remindersChanged: true);
  }

  Future<void> removeClass(ClassSlot slot) async {
    _data = _data.copyWith(
      timetable: timetable.copyWith(
        classes: [
          for (final c in timetable.classes)
            if (c.id != slot.id) c,
        ],
      ),
    );
    await _save(remindersChanged: true);
  }

  /// Changes bell times. Classes that used a period's old bell times move to
  /// the new times; classes with their own times keep them.
  Future<void> setBells(List<Bell> bells) async {
    final old = {for (final b in timetable.bells) b.period: b};
    final updated = [
      for (final c in timetable.classes)
        () {
          final before = old[c.period];
          final after = bells.where((b) => b.period == c.period).firstOrNull;
          if (before != null &&
              after != null &&
              c.start == before.start &&
              c.end == before.end) {
            return c.copyWith(start: after.start, end: after.end);
          }
          return c;
        }(),
    ];
    _data = _data.copyWith(
      timetable: Timetable(bells: bells, classes: updated),
    );
    await _save(remindersChanged: true);
  }

  /// Replaces [to]'s classes with copies of [from]'s.
  Future<void> copyDay(int from, int to) async {
    if (from == to) return;
    final copies = [
      for (final c in classesForDay(timetable, from))
        ClassSlot(
          id: '${newClassId()}-${c.period}',
          weekday: to,
          period: c.period,
          name: c.name,
          start: c.start,
          end: c.end,
          remindStart: c.remindStart,
          remindEnd: c.remindEnd,
        ),
    ];
    _data = _data.copyWith(
      timetable: timetable.copyWith(
        classes: [
          for (final c in timetable.classes)
            if (c.weekday != to) c,
          ...copies,
        ],
      ),
    );
    await _save(remindersChanged: true);
  }

  Future<void> pauseUntil(DateTime date) async {
    _data = _data.copyWith(
      settings: _data.settings.copyWith(pausedUntil: dateKey(date)),
    );
    await _save(remindersChanged: true);
  }

  Future<void> resumeReminders() async {
    _data = _data.copyWith(settings: _data.settings.copyWith(clearPause: true));
    await _save(remindersChanged: true);
  }

  bool get paused => remindersPaused(_data.settings.pausedUntil, now());

  Future<void> resetTimetable() async {
    _data = _data.copyWith(timetable: startingTimetable());
    await _save(remindersChanged: true);
  }

  // ------------------------------------------------------------ backup

  /// The whole saved data as a backup file.
  Uint8List backupBytes() => Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent('  ').convert(_data.toJson())),
  );

  /// Restores a backup. Throws [FormatException] if the file isn't one.
  Future<void> restoreBackup(Uint8List bytes) async {
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map<String, dynamic> || json['timetable'] == null) {
      throw const FormatException('This file is not a TeachHope backup.');
    }
    var restored = AppData.fromJson(
      json,
      fallbackTimetable: startingTimetable(),
    );
    if (restored.settings.feedOrder.length != ideas.length) {
      restored = restored.copyWith(
        settings: restored.settings.copyWith(
          feedOrder: _data.settings.feedOrder,
        ),
      );
    }
    _data = restored;
    await _save(remindersChanged: true);
  }
}
