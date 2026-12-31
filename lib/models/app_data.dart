import 'timetable.dart';

/// Everything TeachHope keeps on the phone, saved as versioned JSON.
class AppData {
  const AppData({
    required this.timetable,
    this.ticks = const {},
    this.savedIdeas = const {},
    this.triedIdeas = const {},
    this.settings = const AppSettings(),
  });

  /// The version written by this build. Raise it when the shape changes and
  /// add a step to [migrate].
  static const int currentVersion = 1;

  /// Reads saved data, upgrading older versions first.
  factory AppData.fromJson(
    Map<String, dynamic> json, {
    required Timetable fallbackTimetable,
  }) {
    final data = migrate(json);
    final timetableJson = data['timetable'];
    return AppData(
      timetable: timetableJson is Map<String, dynamic>
          ? Timetable.fromJson(timetableJson)
          : fallbackTimetable,
      ticks: {
        for (final entry in (data['ticks'] as Map? ?? {}).entries)
          entry.key as String: {
            for (final id in entry.value as List) id as String,
          },
      },
      savedIdeas: {for (final n in data['savedIdeas'] as List? ?? []) n as int},
      triedIdeas: {
        for (final entry in (data['triedIdeas'] as Map? ?? {}).entries)
          int.parse(entry.key as String): entry.value as String,
      },
      settings: AppSettings.fromJson(
        data['settings'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  /// Upgrades saved JSON from any older version to [currentVersion].
  ///
  /// Version 0 is data saved without a version number.
  static Map<String, dynamic> migrate(Map<String, dynamic> json) {
    final data = Map<String, dynamic>.of(json);
    var version = data['version'] as int? ?? 0;
    if (version > currentVersion) {
      throw FormatException(
        'Saved data is version $version, newer than this app ($currentVersion).',
      );
    }
    while (version < currentVersion) {
      switch (version) {
        case 0:
          // Version 0 had no settings block.
          data['settings'] ??= <String, dynamic>{};
      }
      version++;
    }
    data['version'] = currentVersion;
    return data;
  }

  final Timetable timetable;

  /// Classes marked done, by date ("2027-01-03") and class id.
  final Map<String, Set<String>> ticks;

  /// Idea numbers the teacher saved.
  final Set<int> savedIdeas;

  /// Idea number to the date ("2027-01-03") of the last "Tried it".
  final Map<int, String> triedIdeas;

  final AppSettings settings;

  AppData copyWith({
    Timetable? timetable,
    Map<String, Set<String>>? ticks,
    Set<int>? savedIdeas,
    Map<int, String>? triedIdeas,
    AppSettings? settings,
  }) => AppData(
    timetable: timetable ?? this.timetable,
    ticks: ticks ?? this.ticks,
    savedIdeas: savedIdeas ?? this.savedIdeas,
    triedIdeas: triedIdeas ?? this.triedIdeas,
    settings: settings ?? this.settings,
  );

  Map<String, dynamic> toJson() => {
    'version': currentVersion,
    'timetable': timetable.toJson(),
    'ticks': {
      for (final entry in ticks.entries)
        entry.key: (entry.value.toList()..sort()),
    },
    'savedIdeas': (savedIdeas.toList()..sort()),
    'triedIdeas': {
      for (final entry in triedIdeas.entries) '${entry.key}': entry.value,
    },
    'settings': settings.toJson(),
  };
}

/// Small settings that are not part of the timetable.
class AppSettings {
  const AppSettings({
    this.pausedUntil,
    this.lastPage = 0,
    this.feedOrder = const [],
    this.firstRunDone = false,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    pausedUntil: json['pausedUntil'] as String?,
    lastPage: json['lastPage'] as int? ?? 0,
    feedOrder: [for (final n in json['feedOrder'] as List? ?? []) n as int],
    firstRunDone: json['firstRunDone'] as bool? ?? false,
  );

  /// Reminders are paused until the start of this date ("2027-01-10").
  final String? pausedUntil;

  /// The feed page to open on.
  final int lastPage;

  /// The idea order fixed at install time (idea numbers).
  final List<int> feedOrder;

  /// The first-run notification screen has been shown.
  final bool firstRunDone;

  AppSettings copyWith({
    String? pausedUntil,
    bool clearPause = false,
    int? lastPage,
    List<int>? feedOrder,
    bool? firstRunDone,
  }) => AppSettings(
    pausedUntil: clearPause ? null : pausedUntil ?? this.pausedUntil,
    lastPage: lastPage ?? this.lastPage,
    feedOrder: feedOrder ?? this.feedOrder,
    firstRunDone: firstRunDone ?? this.firstRunDone,
  );

  Map<String, dynamic> toJson() => {
    if (pausedUntil != null) 'pausedUntil': pausedUntil,
    'lastPage': lastPage,
    'feedOrder': feedOrder,
    'firstRunDone': firstRunDone,
  };
}
