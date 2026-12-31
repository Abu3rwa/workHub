import 'package:material_ui/material_ui.dart';

import '../models/class_slot.dart';
import '../models/clock_time.dart';
import '../services/reminders.dart';
import '../services/words.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import 'common.dart';

/// What happened on the Edit class screen.
class EditResult {
  const EditResult.saved() : removed = null;
  const EditResult.removed(ClassSlot this.removed);

  /// The class that was removed, so it can be put back with Undo.
  final ClassSlot? removed;
}

/// Add or edit one class.
class EditClassScreen extends StatefulWidget {
  const EditClassScreen({
    super.key,
    required this.weekday,
    required this.period,
    this.existing,
  });

  final int weekday;
  final int period;
  final ClassSlot? existing;

  @override
  State<EditClassScreen> createState() => _EditClassScreenState();
}

class _EditClassScreenState extends State<EditClassScreen> {
  late final TextEditingController _name;
  late ClockTime _start;
  late ClockTime _end;
  late bool _remindStart;
  late bool _remindEnd;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final app = AppScope.read(context);
    final bell = app.timetable.bellFor(widget.period);
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _start = e?.start ?? bell?.start ?? const ClockTime.hm(8, 0);
    _end = e?.end ?? bell?.end ?? const ClockTime.hm(8, 45);
    _remindStart = e?.remindStart ?? true;
    _remindEnd = e?.remindEnd ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool start) async {
    final initial = start ? _start : _end;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t == null) return;
    setState(() {
      final picked = ClockTime.hm(t.hour, t.minute);
      start ? _start = picked : _end = picked;
    });
  }

  String? get _problem {
    if (_name.text.trim().isEmpty) return 'Give the class a name.';
    if (!_end.isAfter(_start)) return 'The class must end after it starts.';
    return null;
  }

  Future<void> _save() async {
    final app = AppScope.read(context);
    final slot = ClassSlot(
      id: widget.existing?.id ?? app.newClassId(),
      weekday: widget.weekday,
      period: widget.period,
      name: _name.text.trim(),
      start: _start,
      end: _end,
      remindStart: _remindStart,
      remindEnd: _remindEnd,
    );
    final overlaps = app.overlapsWith(slot);
    if (overlaps.isNotEmpty) {
      final names = overlaps
          .map((c) => '${c.name} (${c.start.format()} – ${c.end.format()})')
          .join(', ');
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('These times overlap'),
          content: Text('This class overlaps $names.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Change times'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save anyway'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    await app.saveClass(slot);
    if (mounted) Navigator.pop(context, const EditResult.saved());
  }

  Future<void> _remove() async {
    final existing = widget.existing!;
    await AppScope.read(context).removeClass(existing);
    if (mounted) Navigator.pop(context, EditResult.removed(existing));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context).textTheme;
    final problem = _problem;
    final names = app.usedNames;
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
                  label: 'Back to timetable',
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.existing == null ? 'Add class' : 'Edit class',
                  style: theme.displaySmall?.copyWith(
                    color: TeachHopeColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${weekdayName(widget.weekday)}, period ${widget.period}',
                  style: theme.labelLarge?.copyWith(
                    fontSize: 18,
                    color: TeachHopeColors.ink,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  style: theme.labelLarge?.copyWith(fontSize: 18),
                  decoration: InputDecoration(
                    labelText: 'Class',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        TeachHopeDesign.fieldRadius,
                      ),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (names.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final n in names)
                        ActionChip(
                          label: Text(n),
                          onPressed: () => setState(() => _name.text = n),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _TimeField(
                        label: 'Starts',
                        time: _start,
                        onTap: () => _pickTime(true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TimeField(
                        label: 'Ends',
                        time: _end,
                        onTap: () => _pickTime(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Reminders', style: theme.titleLarge),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '5 minutes before class',
                    style: theme.labelLarge?.copyWith(fontSize: 18),
                  ),
                  subtitle: Text('Rings at ${ringsAt(_start)}'),
                  value: _remindStart,
                  onChanged: (v) => setState(() => _remindStart = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '5 minutes before the end',
                    style: theme.labelLarge?.copyWith(fontSize: 18),
                  ),
                  subtitle: Text('Rings at ${ringsAt(_end)}'),
                  value: _remindEnd,
                  onChanged: (v) => setState(() => _remindEnd = v),
                ),
                if (problem != null && _name.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      problem,
                      style: theme.bodyLarge?.copyWith(
                        color: TeachHopeColors.danger,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                PillButton(
                  label: 'Save class',
                  onPressed: problem == null ? _save : null,
                ),
                if (widget.existing != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: TeachHopeColors.danger,
                    ),
                    onPressed: _remove,
                    child: const Text('Remove class'),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String label;
  final ClockTime time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label ${time.format()}. Change',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(TeachHopeDesign.fieldRadius),
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(TeachHopeDesign.fieldRadius),
            ),
          ),
          child: Text(
            time.format(),
            style: theme.labelLarge?.copyWith(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
