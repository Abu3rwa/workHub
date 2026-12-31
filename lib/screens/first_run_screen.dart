import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/icons.dart';
import 'common.dart';

/// Asks once for notification permission, then goes to the feed.
class FirstRunScreen extends StatelessWidget {
  const FirstRunScreen({super.key});

  Future<void> _finish(BuildContext context, {required bool ask}) async {
    final app = AppScope.read(context);
    if (ask) await app.reminders.requestPermission();
    await app.finishFirstRun();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            const SizedBox(
              height: 160,
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: BookSunPainter(
                    book: TeachHopeColors.plum,
                    sun: TeachHopeColors.sun,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text('Class reminders', style: theme.displaySmall),
            const SizedBox(height: 16),
            Text(
              'TeachHope can remind you 5 minutes before each class starts and '
              'ends, if you allow notifications.',
              style: theme.bodyLarge?.copyWith(fontSize: 19),
            ),
            const SizedBox(height: 40),
            PillButton(
              label: 'Allow notifications',
              onPressed: () => _finish(context, ask: true),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _finish(context, ask: false),
              child: const Text('Not now'),
            ),
          ],
        ),
      ),
    );
  }
}
