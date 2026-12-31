import 'dart:math';

import '../models/idea.dart';

/// Shuffles [ideas] once (with [random]) so that no two ideas from the same
/// category sit next to each other, also across the wrap from the last idea
/// back to the first. Returns idea numbers.
List<int> shuffledFeedOrder(List<Idea> ideas, Random random) {
  for (var attempt = 0; attempt < 200; attempt++) {
    final order = _greedy(ideas, random);
    if (order != null) return order;
  }
  // Should not happen with eight balanced categories; fall back to a
  // round-robin by category, which never repeats a category.
  return _roundRobin(ideas);
}

/// True when no two neighbours (including last and first) share a category.
bool hasNoNeighbourRepeats(List<int> order, List<Idea> ideas) {
  final byNumber = {for (final i in ideas) i.number: i};
  for (var i = 0; i < order.length; i++) {
    final a = byNumber[order[i]]!;
    final b = byNumber[order[(i + 1) % order.length]]!;
    if (order.length > 1 && a.category == b.category) return false;
  }
  return true;
}

List<int>? _greedy(List<Idea> ideas, Random random) {
  final pools = <Object, List<Idea>>{};
  for (final idea in ideas) {
    pools.putIfAbsent(idea.category, () => []).add(idea);
  }
  for (final pool in pools.values) {
    pool.shuffle(random);
  }
  final order = <Idea>[];
  Object? last;
  while (order.length < ideas.length) {
    final choices = pools.entries
        .where((e) => e.value.isNotEmpty && e.key != last)
        .toList();
    if (choices.isEmpty) return null;
    // Prefer the fullest pools, so no category is left over at the end.
    final most = choices.map((e) => e.value.length).reduce(max);
    final best = choices.where((e) => e.value.length >= most - 1).toList();
    final pick = best[random.nextInt(best.length)];
    order.add(pick.value.removeLast());
    last = pick.key;
  }
  final result = [for (final i in order) i.number];
  return hasNoNeighbourRepeats(result, ideas) ? result : null;
}

List<int> _roundRobin(List<Idea> ideas) {
  final pools = <Object, List<int>>{};
  for (final idea in ideas) {
    pools.putIfAbsent(idea.category, () => []).add(idea.number);
  }
  final result = <int>[];
  while (result.length < ideas.length) {
    for (final pool in pools.values) {
      if (pool.isNotEmpty) result.add(pool.removeAt(0));
    }
  }
  return result;
}
