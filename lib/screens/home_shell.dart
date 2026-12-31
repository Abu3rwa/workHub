import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../data/ideas.dart';
import 'common.dart';
import 'feed_screen.dart';
import 'idea_screen.dart';
import 'timetable_screen.dart';

/// The two main screens with the Feed / Timetable bar from Class Day.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromWidget());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _openFromWidget();
  }

  /// A tap on the home screen widget: a class opens Today, an idea opens
  /// that idea.
  Future<void> _openFromWidget() async {
    final request = await AppScope.read(context).widget.takeOpenRequest();
    if (request == null || !mounted) return;
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    setState(() => _tab = 0);
    if (request == 'today') {
      await showTodaySheet(context);
    } else if (request.startsWith('idea:')) {
      final number = int.tryParse(request.substring(5));
      final idea = ideas.where((i) => i.number == number).firstOrNull;
      if (idea != null) {
        await navigator.push(
          MaterialPageRoute<void>(builder: (_) => IdeaScreen(idea: idea)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [FeedScreen(), TimetableScreen()],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: pageColor(context),
          border: Border(top: BorderSide(color: lineColor(context))),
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
            backgroundColor: selected
                ? (isDark(context) ? TeachHopeColors.sun : TeachHopeColors.plum)
                : null,
            foregroundColor: selected
                ? (isDark(context)
                      ? TeachHopeColors.ink
                      : TeachHopeColors.white)
                : Theme.of(context).colorScheme.onSurface,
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
