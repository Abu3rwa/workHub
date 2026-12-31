import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/bell.dart';
import '../models/class_slot.dart';
import '../models/clock_time.dart';
import '../services/schedule.dart';
import '../services/words.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import 'check_reminders_screen.dart';
import 'common.dart';
import 'edit_class_screen.dart';

/// The week's timetable: one day at a time, eight period rows.
class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int? _day;

  int _today(BuildContext context) => AppScope.read(context).now().weekday;

  Future<void> _openClass(int weekday, int period) async {
    final app = AppScope.read(context);
    final existing = app.classAt(weekday, period);
    final result = await Navigator.of(context).push<EditResult>(
      MaterialPageRoute(
        builder: (_) => EditClassScreen(
          weekday: weekday,
          period: period,
          existing: existing,
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.removed != null) {
      final removed = result.removed!;
      showNote(
        context,
        '${removed.name} removed',
        action: SnackBarAction(
          label: 'Undo',
          textColor: TeachHopeColors.sun,
          onPressed: () => app.saveClass(removed),
        ),
      );
    }
  }

  Future<void> _menu() async {
    final app = AppScope.read(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TeachHopeDesign.sheetRadius),
        ),
      ),
      builder: (context) {
        Widget row(String label, String value) => ListTile(
          minTileHeight: TeachHopeDesign.minTouchTarget,
          title: Text(label, style: Theme.of(context).textTheme.labelLarge),
          onTap: () => Navigator.pop(context, value),
        );
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              row('Check reminders', 'check'),
              row('Edit bell times', 'bells'),
              row('Copy a day to another day', 'copy'),
              app.paused
                  ? row('Resume reminders now', 'resume')
                  : row('Pause reminders until a date', 'pause'),
              row('Save a backup file', 'backup'),
              row('Restore a backup file', 'restore'),
              row('Reset to the starting timetable', 'reset'),
            ],
          ),
        );
      },
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'check':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CheckRemindersScreen()),
        );
      case 'bells':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const BellTimesScreen()),
        );
      case 'copy':
        await _copyDay();
      case 'pause':
        await _pause();
      case 'resume':
        await app.resumeReminders();
        if (mounted) showNote(context, 'Reminders are on again.');
      case 'backup':
        await _backup();
      case 'restore':
        await _restore();
      case 'reset':
        await _reset();
    }
  }

  Future<void> _copyDay() async {
    var from = _day ?? _today(context);
    var to = from == DateTime.thursday ? DateTime.sunday : from % 7 + 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('Copy a day'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dayPicker('From', from, (d) => setDialog(() => from = d)),
              const SizedBox(height: 12),
              _dayPicker('To', to, (d) => setDialog(() => to = d)),
              const SizedBox(height: 12),
              const Text("The second day's classes are replaced."),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Copy'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await AppScope.read(context).copyDay(from, to);
    if (mounted) {
      showNote(context, '${weekdayName(from)} copied to ${weekdayName(to)}.');
    }
  }

  Widget _dayPicker(String label, int value, ValueChanged<int> onChanged) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final d in schoolWeekOrder)
          DropdownMenuItem(value: d, child: Text(weekdayName(d))),
      ],
      onChanged: (d) => onChanged(d ?? value),
    );
  }

  Future<void> _pause() async {
    final app = AppScope.read(context);
    final now = app.now();
    final picked = await showDatePicker(
      context: context,
      helpText: 'Reminders start again on',
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    await app.pauseUntil(picked);
    if (mounted) {
      showNote(context, 'Reminders paused until ${dayAndDate(picked)}.');
    }
  }

  Future<void> _backup() async {
    final app = AppScope.read(context);
    try {
      final uri = await FilePicker.saveFile(
        fileName: 'teachhope-backup-${dateKey(app.now())}.json',
        bytes: app.backupBytes(),
        mimeType: 'application/json',
        dialogTitle: 'Save a TeachHope backup',
      );
      if (mounted && uri != null) showNote(context, 'Backup saved.');
    } on Object {
      if (mounted) showNote(context, 'The backup could not be saved.');
    }
  }

  Future<void> _restore() async {
    final app = AppScope.read(context);
    final file = await FilePicker.pickFile(
      dialogTitle: 'Choose a TeachHope backup',
    );
    if (file == null || !mounted) return;
    final sure = await _confirm(
      'Restore this backup?',
      'Your timetable, ticks and saved ideas will be replaced by the backup.',
      'Restore',
    );
    if (!sure) return;
    try {
      await app.restoreBackup(await file.readAsBytes());
      if (mounted) showNote(context, 'Backup restored.');
    } on Object {
      if (mounted) showNote(context, 'That file is not a TeachHope backup.');
    }
  }

  Future<void> _reset() async {
    final sure = await _confirm(
      'Reset the timetable?',
      'Every class goes back to the starting timetable. Ticks and saved ideas stay.',
      'Reset',
    );
    if (!sure || !mounted) return;
    await AppScope.read(context).resetTimetable();
    if (mounted) showNote(context, 'Timetable reset.');
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context).textTheme;
    final day = _day ?? app.now().weekday;
    final classes = classesForDay(app.timetable, day);
    final bells = [...app.timetable.bells]
      ..sort((a, b) => a.period.compareTo(b.period));
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: RoundHeader(
            color: TeachHopeColors.sky,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          'Timetable',
                          style: theme.displaySmall?.copyWith(
                            color: TeachHopeColors.ink,
                          ),
                        ),
                      ),
                    ),
                    RoundIconButton(
                      icon: THIcon.more,
                      label: 'Timetable menu',
                      onPressed: _menu,
                    ),
                  ],
                ),
                if (app.paused)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                    child: Text(
                      'Reminders paused until '
                      '${dayAndDate(parseDateKey(app.data.settings.pausedUntil!))}',
                      style: theme.labelLarge?.copyWith(
                        color: TeachHopeColors.ink,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (final d in schoolWeekOrder)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Semantics(
                            selected: d == day,
                            label: weekdayName(d),
                            excludeSemantics: true,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                padding: EdgeInsets.zero,
                                shape: const StadiumBorder(),
                                backgroundColor: d == day
                                    ? TeachHopeColors.plum
                                    : null,
                                foregroundColor: d == day
                                    ? TeachHopeColors.white
                                    : TeachHopeColors.ink,
                                textStyle: const TextStyle(
                                  fontFamily: TeachHopeFonts.body,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () => setState(() => _day = d),
                              child: FittedBox(
                                child: Text(weekdayShort[d - 1]),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (classes.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 56, 28, 24),
              child: Column(
                children: [
                  Text(
                    'Day off',
                    style: theme.displaySmall?.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No classes and no reminders. Your reading is in the feed.',
                    textAlign: TextAlign.center,
                    style: theme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  PillButton(
                    label: 'Add a class',
                    height: 48,
                    background: TeachHopeColors.sun,
                    foreground: TeachHopeColors.ink,
                    onPressed: () => _openClass(day, 1),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            sliver: SliverList.list(
              children: [
                for (final bell in bells)
                  _PeriodRow(
                    bell: bell,
                    slot: app.classAt(day, bell.period),
                    onTap: () => _openClass(day, bell.period),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PeriodRow extends StatelessWidget {
  const _PeriodRow({
    required this.bell,
    required this.slot,
    required this.onTap,
  });

  final Bell bell;
  final ClassSlot? slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final s = slot;
    final start = s?.start ?? bell.start, end = s?.end ?? bell.end;
    final time = '${start.format()} – ${end.format()}';
    final color = s == null
        ? pageColor(context)
        : TeachHopeColors.forSubject(s.name);
    // Subject rows are light colors, so their text is Ink in both themes.
    final ink = s == null
        ? Theme.of(context).colorScheme.onSurface
        : TeachHopeColors.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        button: true,
        label: s == null
            ? 'Period ${bell.period}, free, $time. Add a class'
            : 'Period ${bell.period}, ${s.name}, $time. Edit',
        excludeSemantics: true,
        child: Material(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TeachHopeDesign.rowRadius),
            side: s == null
                ? BorderSide(color: lineColor(context))
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(TeachHopeDesign.rowRadius),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 62),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text(
                        '${bell.period}',
                        style: theme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 26,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s?.name ?? 'Free',
                            style: theme.labelLarge?.copyWith(
                              fontSize: 18,
                              color: ink,
                            ),
                          ),
                          Text(
                            time,
                            style: theme.bodySmall?.copyWith(
                              fontSize: 15,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    THIconView(
                      s == null ? THIcon.plus : THIcon.pencil,
                      size: 20,
                      color: ink,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Edit the eight bell times.
class BellTimesScreen extends StatefulWidget {
  const BellTimesScreen({super.key});

  @override
  State<BellTimesScreen> createState() => _BellTimesScreenState();
}

class _BellTimesScreenState extends State<BellTimesScreen> {
  late List<Bell> _bells;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _bells = [...AppScope.read(context).timetable.bells]
        ..sort((a, b) => a.period.compareTo(b.period));
      _started = true;
    }
  }

  Future<ClockTime?> _pick(ClockTime initial) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    return t == null ? null : ClockTime.hm(t.hour, t.minute);
  }

  String? get _problem {
    for (final b in _bells) {
      if (!b.end.isAfter(b.start)) {
        return 'Period ${b.period} must end after it starts.';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final problem = _problem;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          RoundHeader(
            color: TeachHopeColors.sun,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RoundIconButton(
                  icon: THIcon.back,
                  label: 'Back',
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 20),
                Text(
                  'Bell times',
                  style: theme.displaySmall?.copyWith(
                    color: TeachHopeColors.ink,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < _bells.length; i++)
            ListTile(
              minTileHeight: 64,
              title: Text(
                'Period ${_bells[i].period}',
                style: theme.labelLarge,
              ),
              subtitle: Row(
                children: [
                  TextButton(
                    onPressed: () async {
                      final t = await _pick(_bells[i].start);
                      if (t != null) {
                        setState(
                          () => _bells[i] = Bell(
                            period: _bells[i].period,
                            start: t,
                            end: _bells[i].end,
                          ),
                        );
                      }
                    },
                    child: Text('Starts ${_bells[i].start.format()}'),
                  ),
                  TextButton(
                    onPressed: () async {
                      final t = await _pick(_bells[i].end);
                      if (t != null) {
                        setState(
                          () => _bells[i] = Bell(
                            period: _bells[i].period,
                            start: _bells[i].start,
                            end: t,
                          ),
                        );
                      }
                    },
                    child: Text('Ends ${_bells[i].end.format()}'),
                  ),
                ],
              ),
            ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                problem,
                style: theme.bodyLarge?.copyWith(color: TeachHopeColors.danger),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: PillButton(
              label: 'Save bell times',
              onPressed: problem != null
                  ? null
                  : () async {
                      await AppScope.read(context).setBells(_bells);
                      if (context.mounted) Navigator.pop(context);
                    },
            ),
          ),
        ],
      ),
    );
  }
}
