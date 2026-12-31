import 'package:material_ui/material_ui.dart';

import '../art/idea_picture.dart';
import '../data/passages.dart';
import '../models/idea.dart';
import '../services/passage_text.dart';
import '../services/schedule.dart';
import '../services/words.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import 'common.dart';

/// One idea, opened from the feed: picture, Try line, the reading passage
/// with its key words and main idea marked, and why it works.
class IdeaScreen extends StatelessWidget {
  const IdeaScreen({super.key, required this.idea});

  final Idea idea;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context).textTheme;
    final saved = app.isSaved(idea);
    final tried = app.triedOn(idea);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              IdeaPicture(idea: idea, radius: 0),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      RoundIconButton(
                        icon: THIcon.back,
                        label: 'Back to feed',
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      RoundIconButton(
                        icon: saved ? THIcon.bookmarkFilled : THIcon.bookmark,
                        label: saved ? 'Saved. Tap to unsave' : 'Save idea',
                        onPressed: () => app.toggleSaved(idea),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(idea.title, style: theme.displaySmall),
                const SizedBox(height: 14),
                Text(
                  idea.tryLine,
                  style: theme.bodyLarge?.copyWith(fontSize: 19),
                ),
                const SizedBox(height: 8),
                Text(
                  idea.category.label,
                  style: theme.bodySmall?.copyWith(color: mutedText(context)),
                ),
              ],
            ),
          ),
          if (passages[idea.number] case final passage?)
            PassageView(source: passage),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 32, 16, 0),
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            decoration: BoxDecoration(
              color: TeachHopeColors.sun,
              borderRadius: BorderRadius.circular(TeachHopeDesign.sheetRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Why it works',
                  style: theme.titleLarge?.copyWith(color: TeachHopeColors.ink),
                ),
                const SizedBox(height: 12),
                Text(
                  idea.why,
                  style: theme.bodyLarge?.copyWith(color: TeachHopeColors.ink),
                ),
                const SizedBox(height: 14),
                Text(
                  idea.source,
                  style: theme.bodySmall?.copyWith(
                    fontSize: 15,
                    color: TeachHopeColors.ink,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PillButton(
                  label: 'Tried it',
                  onPressed: () async {
                    await app.markTried(idea);
                    if (context.mounted) {
                      showNote(context, 'Marked as tried today.');
                    }
                  },
                ),
                if (tried != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      'Last tried on ${dayAndDate(parseDateKey(tried))}',
                      textAlign: TextAlign.center,
                      style: theme.bodySmall?.copyWith(
                        fontSize: 15,
                        color: mutedText(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The reading passage, with key words and the main idea highlighted.
class PassageView extends StatelessWidget {
  const PassageView({super.key, required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final body = theme.bodyLarge?.copyWith(fontSize: 18, height: 1.55);
    final words = keyWords(source);
    // On the dark page the key word gets solid Sun, so Ink text stays clear.
    final keyBackground = isDark(context)
        ? TeachHopeColors.sun
        : const Color(0x66FFC22E);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Read more', style: theme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in words)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: TeachHopeColors.sun,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    w,
                    style: theme.bodySmall?.copyWith(
                      color: TeachHopeColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(
              style: body,
              children: [
                for (final part in parsePassage(source))
                  TextSpan(
                    text: part.text,
                    style: switch (part.mark) {
                      PassageMark.plain => null,
                      PassageMark.keyWord => TextStyle(
                        fontWeight: FontWeight.w600,
                        color: TeachHopeColors.ink,
                        backgroundColor: keyBackground,
                      ),
                      PassageMark.mainIdea => const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: TeachHopeColors.ink,
                        backgroundColor: TeachHopeColors.lavender,
                      ),
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _key(context, keyBackground, 'Key word'),
              const SizedBox(width: 16),
              _key(context, TeachHopeColors.lavender, 'Main idea'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _key(BuildContext context, Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: mutedText(context)),
      ),
    ],
  );
}
