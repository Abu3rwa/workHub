import 'package:material_ui/material_ui.dart';

import 'screens/common.dart';
import 'screens/first_run_screen.dart';
import 'screens/home_shell.dart';
import 'services/app_controller.dart';
import 'theme/app_theme.dart';
import 'theme/colors.dart';

/// The TeachHope app.
class TeachHopeApp extends StatefulWidget {
  const TeachHopeApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<TeachHopeApp> createState() => _TeachHopeAppState();
}

class _TeachHopeAppState extends State<TeachHopeApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Ticks made from a notification while the app was away.
    if (state == AppLifecycleState.resumed && widget.controller.loaded) {
      widget.controller.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: MaterialApp(
        title: 'TeachHope',
        debugShowCheckedModeBanner: false,
        theme: TeachHopeTheme.light(),
        darkTheme: TeachHopeTheme.dark(),
        home: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final c = widget.controller;
            if (!c.loaded) {
              return const ColoredBox(color: TeachHopeColors.sun);
            }
            return AnimatedSwitcher(
              duration: motion(context),
              child: c.data.settings.firstRunDone
                  ? const HomeShell()
                  : const FirstRunScreen(),
            );
          },
        ),
      ),
    );
  }
}
