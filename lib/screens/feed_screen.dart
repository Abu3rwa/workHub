import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../art/idea_picture.dart';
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

/// The home screen: next class, today's ticks, then the idea feed.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  FeedFilter _filter = const AllIdeas();
  Timer? _tick;
  final Map<int, GlobalKey> _visible = {};

  @override
  void initState() {
    super.initState();
    // Keep "in 25 min" and today's list current.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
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

  Future<void> _chooseFilter() async {
    final picked = await showModalBottomSheet<FeedFilter>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TeachHopeDesign.sheetRadius),
        ),
      ),
      builder: (context) => SafeArea(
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
    );
    if (picked != null && mounted) setState(() => _filter = picked);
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

  /// Remembers the top idea on screen, so the feed opens there next time.
  void _rememberPosition() {
    if (_filter is! AllIdeas) return;
    int? best;
    double bestTop = double.infinity;
    for (final entry in _visible.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      if (bottom > 120 && top < bestTop) {
        bestTop = top;
        best = entry.key;
      }
    }
    if (best != null) AppScope.read(context).setLastPage(best);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final now = app.now();
    final list = _ideasFor(_filter);
    final start = _filter is AllIdeas
        ? app.data.settings.lastPage.clamp(0, ideas.length - 1)
        : 0;
    return NotificationListener<ScrollEndNotification>(
      onNotification: (_) {
        _rememberPosition();
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: NextClassHeader(now: now)),
          SliverToBoxAdapter(child: TodaySection(now: now)),
          if (_filter is! AllIdeas)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Showing: $_filterLabel',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _filter = const AllIdeas()),
                      child: const Text('Show all'),
                    ),
                  ],
                ),
              ),
            ),
          if (list.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  _filter is SavedIdeas
                      ? 'No saved ideas yet. Open an idea and tap the bookmark.'
                      : 'No ideas here.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 32),
              sliver: SliverList.builder(
                // After the last idea the feed starts again, so it has no end.
                itemCount: _filter is AllIdeas ? null : list.length,
                itemBuilder: (context, index) {
                  final entry = _filter is AllIdeas
                      ? feedEntryAt(list, start, index)
                      : FeedEntry.idea(list[index], index);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: entry.idea != null
                        ? _TrackedCard(
                            position: entry.position,
                            registry: _visible,
                            child: IdeaCard(
                              idea: entry.idea!,
                              onLongPress: _chooseFilter,
                            ),
                          )
                        : QuoteCard(quote: entry.quote!),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _TrackedCard extends StatefulWidget {
  const _TrackedCard({
    required this.position,
    required this.registry,
    required this.child,
  });

  final int position;
  final Map<int, GlobalKey> registry;
  final Widget child;

  @override
  State<_TrackedCard> createState() => _TrackedCardState();
}

class _TrackedCardState extends State<_TrackedCard> {
  final GlobalKey _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.registry[widget.position] = _key;
  }

  @override
  void dispose() {
    if (widget.registry[widget.position] == _key) {
      widget.registry.remove(widget.position);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: _key, child: widget.child);
}

/// The Sun header with the next class.
class NextClassHeader extends StatelessWidget {
  const NextClassHeader({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final text = nextClassText(app.timetable, now);
    final theme = Theme.of(context).textTheme;
    const ink = TeachHopeColors.ink;
    return RoundHeader(
      color: TeachHopeColors.sun,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Stack(
        children: [
          const Positioned(
            right: -8,
            top: 8,
            width: 140,
            height: 140,
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: BookSunPainter(
                  book: TeachHopeColors.plum,
                  sun: TeachHopeColors.coral,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weekdayName(now.weekday),
                style: theme.labelLarge?.copyWith(color: ink),
              ),
              const SizedBox(height: 96),
              Text(
                text.kicker,
                style: theme.labelLarge?.copyWith(color: ink, fontSize: 17),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  text.name,
                  maxLines: 1,
                  style: theme.displayLarge?.copyWith(color: ink),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                text.detail,
                style: theme.labelLarge?.copyWith(color: ink, fontSize: 18),
              ),
            ],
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
                    color: TeachHopeColors.mutedInk,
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
                    color: TeachHopeColors.mutedInk,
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
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: TeachHopeColors.line)),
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
                    color: done ? TeachHopeColors.mutedInk : null,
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
                  color: TeachHopeColors.mutedInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An idea in the feed: picture, title, Try line and source.
class IdeaCard extends StatelessWidget {
  const IdeaCard({super.key, required this.idea, this.onLongPress});

  final Idea idea;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(TeachHopeDesign.sheetRadius),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => IdeaScreen(idea: idea))),
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IdeaPicture(idea: idea),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
            child: Text(idea.title, style: theme.headlineSmall),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(idea.tryLine, style: theme.bodyLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              idea.source,
              style: theme.bodySmall?.copyWith(color: TeachHopeColors.mutedInk),
            ),
          ),
        ],
      ),
    );
  }
}

/// A quote on Plum, with a quiet picture of stacked books below.
class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: TeachHopeColors.plum,
        borderRadius: BorderRadius.circular(TeachHopeDesign.sheetRadius),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
