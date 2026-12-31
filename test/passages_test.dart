import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/data/ideas.dart';
import 'package:teachhope/data/passages.dart';
import 'package:teachhope/services/passage_text.dart';

int _words(String s) =>
    s.replaceAll(RegExp(r'[*=]'), '').split(RegExp(r'\s+')).length;

void main() {
  test('every idea has a passage', () {
    expect(passages.keys.toSet(), {for (final i in ideas) i.number});
  });

  for (final idea in ideas) {
    test('passage ${idea.number} is well formed', () {
      final p = passages[idea.number]!;
      final parts = parsePassage(p);
      expect(parts.map((x) => x.text).join(), isNot(contains('**')));
      expect(parts.map((x) => x.text).join(), isNot(contains('==')));
      expect(
        parts.where((x) => x.mark == PassageMark.mainIdea),
        isNotEmpty,
        reason: 'needs a main idea',
      );
      expect(keyWords(p).length, inInclusiveRange(3, 8));
      expect(_words(p), inInclusiveRange(80, 170));
      // The passage names the idea's source author.
      final author = idea.source.split(RegExp(r'[ ,&]')).first;
      expect(p, contains(author), reason: idea.source);
    });
  }

  test('marks are read in order and unclosed marks stay plain', () {
    expect(parsePassage('A **b** c ==d e== f'), const [
      PassagePart('A ', PassageMark.plain),
      PassagePart('b', PassageMark.keyWord),
      PassagePart(' c ', PassageMark.plain),
      PassagePart('d e', PassageMark.mainIdea),
      PassagePart(' f', PassageMark.plain),
    ]);
    expect(parsePassage('A **b c'), const [
      PassagePart('A **b c', PassageMark.plain),
    ]);
    expect(keyWords('**Map** and **map** and **key**'), ['Map', 'key']);
  });
}
