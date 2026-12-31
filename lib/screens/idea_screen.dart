import 'package:material_ui/material_ui.dart';

import '../art/idea_picture.dart';
import '../models/idea.dart';
import '../services/schedule.dart';
import '../services/words.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import 'common.dart';

/// One idea, opened from the feed: picture, Try line, and why it works.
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
                  style: theme.bodySmall?.copyWith(
                    color: TeachHopeColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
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
                Text('Why it works', style: theme.titleLarge),
                const SizedBox(height: 12),
                Text(idea.why, style: theme.bodyLarge),
                const SizedBox(height: 14),
                Text(
                  idea.source,
                  style: theme.bodySmall?.copyWith(fontSize: 15),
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
                        color: TeachHopeColors.mutedInk,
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
