import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';
import 'feed_screen.dart';
import 'timetable_screen.dart';

/// The two main screens with the Feed / Timetable bar from Class Day.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [FeedScreen(), TimetableScreen()],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: TeachHopeColors.white,
          border: Border(top: BorderSide(color: TeachHopeColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Row(
              children: [
                _tabButton('Feed', 0),
                const SizedBox(width: 8),
                _tabButton('Timetable', 1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _tab == index;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
            backgroundColor: selected ? TeachHopeColors.plum : null,
            foregroundColor: selected
                ? TeachHopeColors.white
                : TeachHopeColors.ink,
            textStyle: const TextStyle(
              fontFamily: TeachHopeFonts.body,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: () => setState(() => _tab = index),
          child: Text(label),
        ),
      ),
    );
  }
}
