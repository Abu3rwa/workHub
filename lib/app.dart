import 'package:material_ui/material_ui.dart';

import 'screens/start_screen.dart';
import 'theme/app_theme.dart';

/// The TeachHope app.
class TeachHopeApp extends StatelessWidget {
  const TeachHopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TeachHope',
      debugShowCheckedModeBanner: false,
      theme: TeachHopeTheme.light(),
      darkTheme: TeachHopeTheme.dark(),
      home: const StartScreen(),
    );
  }
}
