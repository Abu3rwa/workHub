import 'package:material_ui/material_ui.dart';

import '../services/reminders.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import 'common.dart';

/// Shows whether reminders can ring on time, with a way to fix each part.
class CheckRemindersScreen extends StatefulWidget {
  const CheckRemindersScreen({super.key});

  @override
  State<CheckRemindersScreen> createState() => _CheckRemindersScreenState();
}

class _CheckRemindersScreenState extends State<CheckRemindersScreen>
    with WidgetsBindingObserver {
  ReminderHealth? _health;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from a settings page: check again.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final health = await AppScope.read(context).reminders.health();
    if (mounted) setState(() => _health = health);
  }

  @override
  Widget build(BuildContext context) {
    final reminders = AppScope.read(context).reminders;
    final theme = Theme.of(context).textTheme;
    final h = _health;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          RoundHeader(
            color: TeachHopeColors.sky,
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
                  'Check reminders',
                  style: theme.displaySmall?.copyWith(
                    color: TeachHopeColors.ink,
                  ),
                ),
              ],
            ),
          ),
          if (h == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            _CheckRow(
              title: 'Notifications',
              ok: h.notificationsAllowed,
              okText: 'Allowed',
              badText: 'Turned off. Reminders cannot show.',
              onFix: reminders.openNotificationSettings,
            ),
            _CheckRow(
              title: 'Exact timing',
              ok: h.exactAlarmsAllowed,
              okText: 'Allowed. Reminders ring on the minute.',
              badText: 'Not allowed. Reminders may ring a few minutes late.',
              onFix: reminders.openExactAlarmSettings,
            ),
            _CheckRow(
              title: 'Battery saving',
              ok: !h.batteryMayDelay,
              okText: 'TeachHope is not limited.',
              badText: 'Battery saving may delay reminders.',
              onFix: reminders.openBatterySettings,
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(20),
            child: PillButton(
              label: 'Send a test reminder in 10 seconds',
              onPressed: () async {
                await reminders.sendTest();
                if (context.mounted) {
                  showNote(context, 'A test reminder will ring in 10 seconds.');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.title,
    required this.ok,
    required this.okText,
    required this.badText,
    required this.onFix,
  });

  final String title;
  final bool ok;
  final String okText;
  final String badText;
  final Future<void> Function() onFix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: lineColor(context))),
      ),
      child: Row(
        children: [
          ClassTick(done: ok, size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.labelLarge?.copyWith(fontSize: 18)),
                Text(
                  ok ? okText : badText,
                  style: theme.bodySmall?.copyWith(fontSize: 15),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onFix,
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }
}
