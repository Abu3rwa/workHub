import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../art/idea_picture.dart';
import '../art/kit.dart';
import '../data/ideas.dart';
import '../data/quotes.dart';
import '../models/idea.dart';
import '../models/idea_category.dart';
import '../models/quote.dart';
import '../services/next_class_text.dart';
import '../services/schedule.dart';
import '../services/words.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import 'common.dart';
import 'idea_screen.dart';

/// Which ideas the feed shows.
sealed class FeedFilter {
  const FeedFilter();
}

class AllIdeas extends FeedFilter {
  const AllIdeas();
}

class SavedIdeas extends FeedFilter {
  const SavedIdeas();
}

class CategoryIdeas extends FeedFilter {
  const CategoryIdeas(this.category);
  final IdeaCategory category;
}

/// One entry in the feed: an idea, or a quote after every 20 ideas.
class FeedEntry {
  const FeedEntry.idea(this.idea, this.position) : quote = null;
  const FeedEntry.quote(this.quote, this.position) : idea = null;

  final Idea? idea;
  final Quote? quote;

  /// Index into the feed order (ideas) or quote number (quotes).
  final int position;
}

/// The feed's entries for list index [index]: after every 20 ideas comes
/// one quote, and after the last idea it starts again.
FeedEntry feedEntryAt(List<Idea> order, int start, int index) {
  if (order.isEmpty) throw StateError('No ideas to show');
  const block = 21;
  final round = index ~/ block, slot = index % block;
  final ideasBefore = round * 20;
  if (slot == 20 && quotes.isNotEmpty) {
    final q = (start ~/ 20 + round) % quotes.length;
    return FeedEntry.quote(quotes[q], q);
  }
  final i = (start + ideasBefore + slot.clamp(0, 19)) % order.length;
  return FeedEntry.idea(order[i], i);
}

/// The home screen: a short next-class bar, then one idea per screen.
/// Swipe up for the next idea, like a short-video feed.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  FeedFilter _filter = const AllIdeas();
  Timer? _tick;
  PageController _pages = PageController();
  int _start = 0;
  bool _startRead = false;

  @override
  void initState() {
    super.initState();
    // Keep "in 25 min" and today's list current.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_startRead) {
      _startRead = true;
      _start = AppScope.read(context).data.settings.lastPage
          .clamp(0, ideas.length - 1);
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _pages.dispose();
    super.dispose();
  }

  List<Idea> _ideasFor(FeedFilter filter) {
    final app = AppScope.read(context);
    final order = app.feedIdeas;
    return switch (filter) {
      AllIdeas() => order,
      SavedIdeas() => [
        for (final i in order)
          if (app.isSaved(i)) i,
      ],
      CategoryIdeas(:final category) => [
        for (final i in order)
          if (i.category == category) i,
      ],
    };
  }

  void _setFilter(FeedFilter filter) {
    final old = _pages;
    setState(() {
      if (filter is AllIdeas) {
        _start = AppScope.read(context).data.settings.lastPage
            .clamp(0, ideas.length - 1);
      }
      _filter = filter;
      _pages = PageController();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  Future<void> _chooseFilter() async {
    final picked = await showModalBottomSheet<FeedFilter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TeachHopeDesign.sheetRadius),
        ),
      ),
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              _filterRow(context, 'All ideas', const AllIdeas()),
              _filterRow(context, 'Saved', const SavedIdeas()),
              for (final c in IdeaCategory.values)
                _filterRow(context, c.label, CategoryIdeas(c)),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) _setFilter(picked);
  }

  Widget _filterRow(BuildContext context, String label, FeedFilter f) {
    return ListTile(
      minTileHeight: TeachHopeDesign.minTouchTarget,
      title: Text(label, style: Theme.of(context).textTheme.labelLarge),
      onTap: () => Navigator.pop(context, f),
    );
  }

  String get _filterLabel => switch (_filter) {
    AllIdeas() => 'All ideas',
    SavedIdeas() => 'Saved ideas',
    CategoryIdeas(:final category) => category.label,
  };

  Future<void> _openToday() => showTodaySheet(context);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final now = app.now();
    final list = _ideasFor(_filter);
    final all = _filter is AllIdeas;
    return Column(
      children: [
        NextClassBar(now: now, onToday: _openToday, onFilter: _chooseFilter),
        if (!all)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Showing: $_filterLabel',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => _setFilter(const AllIdeas()),
                  child: const Text('Show all'),
                ),
              ],
            ),
          ),
        Expanded(
          child: list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      _filter is SavedIdeas
                          ? 'No saved ideas yet. Tap the bookmark on an idea.'
                          : 'No ideas here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                )
              : PageView.builder(
                  key: ValueKey(_filter.runtimeType.toString() + _filterLabel),
                  controller: _pages,
                  scrollDirection: Axis.vertical,
                  // The whole feed starts again after the last idea.
                  itemCount: all ? null : list.length,
                  onPageChanged: (index) {
                    if (!all) return;
                    final entry = feedEntryAt(list, _start, index);
                    if (entry.idea != null) app.setLastPage(entry.position);
                  },
                  itemBuilder: (context, index) {
                    final entry = all
                        ? feedEntryAt(list, _start, index)
                        : FeedEntry.idea(list[index], index);
                    return entry.idea != null
                        ? IdeaSlide(
                            idea: entry.idea!,
                            onLongPress: _chooseFilter,
                          )
                        : QuoteSlide(quote: entry.quote!);
                  },
                ),
        ),
      ],
    );
  }
}

/// Today's classes with their ticks, in a sheet.
Future<void> showTodaySheet(BuildContext context) {
  final app = AppScope.read(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(TeachHopeDesign.sheetRadius),
      ),
    ),
    builder: (sheetContext) => AppScope(
      controller: app,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: TodaySection(now: app.now()),
        ),
      ),
    ),
  );
}

/// A short Sun bar: the next class, today's count, and the filter.
class NextClassBar extends StatelessWidget {
  const NextClassBar({
    super.key,
    required this.now,
    required this.onToday,
    required this.onFilter,
  });

  final DateTime now;
  final VoidCallback onToday;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final text = nextClassText(app.timetable, now);
    final done = doneCount(app.timetable, app.data.ticks, now);
    final theme = Theme.of(context).textTheme;
    const ink = TeachHopeColors.ink;
    return RoundHeader(
      color: TeachHopeColors.sun,
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.kicker,
                    style: theme.labelLarge?.copyWith(color: ink, fontSize: 15),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      text.name,
                      maxLines: 1,
                      style: theme.headlineSmall?.copyWith(color: ink),
                    ),
                  ),
                  Text(
                    text.detail,
                    style: theme.bodySmall?.copyWith(color: ink, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Today, ${done.label}',
            excludeSemantics: true,
            child: Material(
              color: TeachHopeColors.white,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onToday,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        done.total == 0
                            ? 'Today'
                            : 'Today ${done.done}/${done.total}',
                        style: theme.labelLarge?.copyWith(
                          color: ink,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          RoundIconButton(
            icon: THIcon.more,
            label: 'Choose which ideas to show',
            onPressed: onFilter,
          ),
        ],
      ),
    );
  }
}

/// One idea filling the screen: picture, idea, and Save and Tried on the
/// side. "Read the passage" opens the longer reading.
class IdeaSlide extends StatelessWidget {
  const IdeaSlide({super.key, required this.idea, this.onLongPress});

  final Idea idea;
  final VoidCallback? onLongPress;

  void _open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => IdeaScreen(idea: idea)));

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context).textTheme;
    final saved = app.isSaved(idea);
    final triedToday = app.triedOn(idea) == dateKey(app.now());
    return GestureDetector(
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: LayoutBuilder(
        builder: (context, box) {
          final pictureHeight = (box.maxHeight * 0.42).clamp(
            140.0,
            (box.maxWidth - 32) * Kit.height / Kit.width,
          );
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: pictureHeight,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: Kit.width / Kit.height,
                      child: GestureDetector(
                        onTap: () => _open(context),
                        child: IdeaPicture(idea: idea),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CategoryChip(category: idea.category),
                              const SizedBox(height: 10),
                              Text(
                                idea.title,
                                style: theme.displaySmall?.copyWith(
                                  fontSize: 30,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                idea.tryLine,
                                style: theme.bodyLarge?.copyWith(fontSize: 18),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                idea.source,
                                style: theme.bodySmall?.copyWith(
                                  color: mutedText(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,
                        child: Column(
                          children: [
                            SlideAction(
                              icon: saved
                                  ? THIcon.bookmarkFilled
                                  : THIcon.bookmark,
                              label: saved ? 'Saved' : 'Save',
                              on: saved,
                              semantics: saved
                                  ? 'Saved. Tap to unsave'
                                  : 'Save idea',
                              onPressed: () => app.toggleSaved(idea),
                            ),
                            const SizedBox(height: 14),
                            SlideAction(
                              icon: THIcon.check,
                              label: 'Tried',
                              on: triedToday,
                              semantics: triedToday
                                  ? 'Tried today'
                                  : 'Mark as tried today',
                              onPressed: () async {
                                await app.markTried(idea);
                                if (context.mounted) {
                                  showNote(context, 'Marked as tried today.');
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PillButton(
                  label: 'Read the passage',
                  onPressed: () => _open(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The category name in a small outlined pill.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category});

  final IdeaCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: TeachHopeColors.pictureBackground(category),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        category.label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: TeachHopeColors.ink, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// A round side button with a label under it.
class SlideAction extends StatelessWidget {
  const SlideAction({
    super.key,
    required this.icon,
    required this.label,
    required this.on,
    required this.semantics,
    required this.onPressed,
  });

  final THIcon icon;
  final String label;
  final bool on;
  final String semantics;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      child: Column(
        children: [
          Material(
            color: on ? TeachHopeColors.plum : TeachHopeColors.mist,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox.square(
                dimension: 52,
                child: Center(
                  child: THIconView(
                    icon,
                    color: on ? TeachHopeColors.sun : TeachHopeColors.ink,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: mutedText(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Today's classes with their ticks.
class TodaySection extends StatelessWidget {
  const TodaySection({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context).textTheme;
    final classes = classesForDay(app.timetable, now.weekday);
    final done = doneCount(app.timetable, app.data.ticks, now);
    final on = classOnNow(app.timetable, now);
    final next = nextClass(app.timetable, now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text('Today', style: theme.titleLarge)),
              if (classes.isNotEmpty)
                Text(
                  done.label,
                  style: theme.bodySmall?.copyWith(
                    fontSize: 15,
                    color: mutedText(context),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (classes.isEmpty) ...[
            Text('No classes today', style: theme.bodyLarge),
            if (next != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Next: ${next.slot.name}, '
                  '${weekdayName(next.startsAt.weekday)} '
                  '${next.slot.start.format()}',
                  style: theme.bodySmall?.copyWith(
                    fontSize: 15,
                    color: mutedText(context),
                  ),
                ),
              ),
          ],
          for (final c in classes)
            _TodayRow(
              name: c.name,
              time: c.start.format(),
              done: app.isDone(c, now),
              live: on?.id == c.id,
              onTap: () => app.toggleDone(c, now),
            ),
        ],
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({
    required this.name,
    required this.time,
    required this.done,
    required this.live,
    required this.onTap,
  });

  final String name;
  final String time;
  final bool done;
  final bool live;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      toggled: done,
      label: '$name at $time${live ? ', on now' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: lineColor(context))),
          ),
          child: Row(
            children: [
              ClassTick(done: done),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: theme.labelLarge?.copyWith(
                    fontSize: 18,
                    color: done ? mutedText(context) : null,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              if (live)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: const BoxDecoration(
                    color: TeachHopeColors.coral,
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                time,
                style: theme.bodySmall?.copyWith(
                  fontSize: 16,
                  color: mutedText(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A quote filling the screen on Plum, with stacked books below.
class QuoteSlide extends StatelessWidget {
  const QuoteSlide({super.key, required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: TeachHopeColors.plum,
        borderRadius: BorderRadius.circular(TeachHopeDesign.sheetRadius),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '\u201C${quote.text}\u201D',
            style: theme.headlineSmall?.copyWith(
              color: TeachHopeColors.white,
              fontSize: 29,
              height: 1.16,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            quote.author,
            style: theme.bodySmall?.copyWith(
              color: TeachHopeColors.lavender,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 18),
          const ExcludeSemantics(
            child: SizedBox(
              height: 90,
              width: double.infinity,
              child: CustomPaint(painter: _BookStackPainter()),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookStackPainter extends CustomPainter {
  const _BookStackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final books = [
      (TeachHopeColors.coral, 0.12, 0.74, h * 0.66),
      (TeachHopeColors.blue, 0.2, 0.66, h * 0.36),
      (TeachHopeColors.sun, 0.16, 0.56, h * 0.06),
    ];
    for (final (color, left, width, top) in books) {
      final r = Rect.fromLTWH(w * left, top, w * width, h * 0.3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(5)),
        Paint()..color = color,
      );
      canvas.drawRect(
        Rect.fromLTWH(r.left + 14, r.top + 6, r.width - 20, r.height - 12),
        Paint()..color = TeachHopeColors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_BookStackPainter oldDelegate) => false;
}
