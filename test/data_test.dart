import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/data/ideas.dart';
import 'package:teachhope/data/quotes.dart';
import 'package:teachhope/data/starting_timetable.dart';
import 'package:teachhope/models/idea_category.dart';

void main() {
  group('ideas', () {
    test('there are exactly 100 ideas', () {
      expect(ideas, hasLength(expectedIdeaCount));
    });

    test('every category has at least 12 ideas', () {
      for (final category in IdeaCategory.values) {
        expect(
          ideas.where((i) => i.category == category).length,
          greaterThanOrEqualTo(12),
          reason: category.label,
        );
      }
    });

    test('numbers run 1, 2, 3 ... with no gaps', () {
      expect(
        [for (final i in ideas) i.number],
        [for (var n = 1; n <= ideas.length; n++) n],
      );
    });

    test('titles are unique', () {
      final titles = ideas.map((i) => i.title.toLowerCase()).toList();
      expect(titles.toSet(), hasLength(titles.length));
    });

    test('every field is filled', () {
      for (final idea in ideas) {
        for (final field in [
          idea.title,
          idea.tryLine,
          idea.why,
          idea.source,
          idea.picture,
        ]) {
          expect(field.trim(), isNotEmpty, reason: 'idea ${idea.number}');
        }
      }
    });

    test('pictures describe different scenes', () {
      final pictures = ideas.map((i) => i.picture.toLowerCase()).toList();
      expect(pictures.toSet(), hasLength(pictures.length));
    });

    test('sources read "Author, year"', () {
      final pattern = RegExp(r'^.+, (19|20)\d\d$');
      for (final idea in ideas) {
        expect(idea.source, matches(pattern), reason: 'idea ${idea.number}');
      }
    });
  });

  test('there is a quote for every 20 ideas, each with text and author', () {
    expect(quotes.length, greaterThanOrEqualTo(expectedIdeaCount ~/ 20));
    for (final quote in quotes) {
      expect(quote.text.trim(), isNotEmpty);
      expect(quote.author, matches(RegExp(r'^.+, (19|20)\d\d$')));
    }
  });

  group('starting timetable', () {
    final t = startingTimetable();

    test('has eight bells, each ending after it starts', () {
      expect(t.bells, hasLength(8));
      for (final b in t.bells) {
        expect(b.end.isAfter(b.start), isTrue);
      }
    });

    test('has 19 classes on Sunday to Thursday', () {
      expect(t.classes, hasLength(19));
      expect(t.classes.map((c) => c.id).toSet(), hasLength(19));
      expect(
        t.classes.where(
          (c) => c.weekday == DateTime.friday || c.weekday == DateTime.saturday,
        ),
        isEmpty,
      );
    });

    test('each class uses its period bell times', () {
      for (final c in t.classes) {
        final bell = t.bellFor(c.period)!;
        expect(c.start, bell.start);
        expect(c.end, bell.end);
      }
    });
  });
}
