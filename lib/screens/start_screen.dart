import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';

/// A quiet placeholder home screen until the feed arrives in Phase 4.
/// It uses the Class Day header: Sun, with a rounded bottom edge.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: TeachHopeColors.sun,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(TeachHopeDesign.headerRadius),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 28),
                child: Text(
                  'TeachHope',
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(color: TeachHopeColors.ink),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
