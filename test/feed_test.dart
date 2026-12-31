import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/data/ideas.dart';
import 'package:teachhope/screens/feed_screen.dart';
import 'package:teachhope/services/feed_order.dart';

void main() {
  test('the shuffled feed never puts two ideas of one category together', () {
    for (var seed = 0; seed < 50; seed++) {
      final order = shuffledFeedOrder(ideas, Random(seed));
      expect(order.toSet(), hasLength(ideas.length), reason: 'seed $seed');
      expect(hasNoNeighbourRepeats(order, ideas), isTrue, reason: 'seed $seed');
    }
  });

  test('the feed shows a quote after every 20 ideas and wraps around', () {
    final byNumber = {for (final i in ideas) i.number: i};
    final order = [
      for (final n in shuffledFeedOrder(ideas, Random(1))) byNumber[n]!,
    ];
    final entries = [for (var i = 0; i < 230; i++) feedEntryAt(order, 0, i)];
    for (var i = 0; i < entries.length; i++) {
      expect(entries[i].quote != null, (i + 1) % 21 == 0, reason: 'entry $i');
    }
    final shown = entries.where((e) => e.idea != null).map((e) => e.idea!);
    expect(shown.take(100).toSet(), hasLength(100));
    expect(shown.elementAt(100), order.first);
  });

  test('the feed starts where it was left', () {
    final order = [...ideas];
    expect(feedEntryAt(order, 37, 0).idea, ideas[37]);
    expect(feedEntryAt(order, 99, 1).idea, ideas[0]);
  });
}
