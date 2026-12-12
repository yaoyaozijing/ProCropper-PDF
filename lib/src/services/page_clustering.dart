import 'dart:isolate';
import 'dart:typed_data';

import 'page_analysis_service.dart';

/// Order-independent grouping of pages by layout fingerprint.
///
/// Average-linkage agglomerative clustering: repeatedly merge the two closest
/// groups, where the distance between groups is the mean distance between
/// their pages, until every remaining pair is farther apart than the
/// threshold. The result depends only on the pages themselves, not on the
/// order they are visited in (ties are broken by index).
class PageClustering {
  /// Above this many items the distance matrix gets large, so near-identical
  /// pages are first collapsed into weighted representatives.
  static const int _maxDirectItems = 3000;

  /// Collapsing radius: far below any grouping threshold (0.13 / 0.2).
  static const double _collapseDistance = 0.02;

  /// Groups [fingerprints] in a background isolate. Returns groups of indices
  /// into [fingerprints]; each group sorted ascending, groups ordered by their
  /// first index.
  static Future<List<List<int>>> cluster(
    List<PageFingerprint> fingerprints,
    double threshold,
  ) {
    if (fingerprints.length <= 1) {
      return Future.value([
        for (var i = 0; i < fingerprints.length; i++) [i],
      ]);
    }
    return Isolate.run(() => clusterSync(fingerprints, threshold));
  }

  static List<List<int>> clusterSync(
    List<PageFingerprint> fingerprints,
    double threshold,
  ) {
    // Representatives and the original indices each one stands for.
    var representatives = fingerprints;
    var members = [
      for (var i = 0; i < fingerprints.length; i++) [i],
    ];
    if (fingerprints.length > _maxDirectItems) {
      final collapsed = _collapseNearDuplicates(fingerprints);
      representatives = [for (final group in collapsed) fingerprints[group.first]];
      members = collapsed;
    }

    final groups = _averageLinkage(
      representatives,
      [for (final m in members) m.length],
      threshold,
    );

    final result = [
      for (final group in groups)
        [for (final item in group) ...members[item]]..sort(),
    ]..sort((a, b) => a.first.compareTo(b.first));
    return result;
  }

  /// Nearest-neighbour-chain average linkage, O(n^2) time and memory.
  /// [weights] are the initial cluster sizes.
  static List<List<int>> _averageLinkage(
    List<PageFingerprint> items,
    List<int> weights,
    double threshold,
  ) {
    final n = items.length;
    final distances = Float64List(n * (n - 1) ~/ 2);
    int index(int i, int j) {
      if (i > j) {
        final t = i;
        i = j;
        j = t;
      }
      return i * n - (i * (i + 1)) ~/ 2 + (j - i - 1);
    }

    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        distances[index(i, j)] = items[i].distanceTo(items[j]);
      }
    }

    final size = Int64List.fromList(weights);
    final active = List<bool>.filled(n, true);
    var activeCount = n;

    // Union-find over items. Average linkage is reducible, so merge heights
    // are monotone up the tree: cutting at the threshold equals applying
    // exactly the merges whose height is <= threshold, in any order.
    final parent = List<int>.generate(n, (i) => i);
    int find(int x) {
      while (parent[x] != x) {
        parent[x] = parent[parent[x]];
        x = parent[x];
      }
      return x;
    }

    final chain = <int>[];
    while (activeCount > 1) {
      if (chain.isEmpty) {
        chain.add(active.indexOf(true));
      }
      final a = chain.last;
      final previous = chain.length >= 2 ? chain[chain.length - 2] : -1;

      var best = -1;
      var bestDistance = double.infinity;
      for (var k = 0; k < n; k++) {
        if (!active[k] || k == a) {
          continue;
        }
        final d = distances[index(a, k)];
        // Prefer the previous chain element on ties (required for the
        // algorithm to terminate); otherwise the lowest index wins.
        if (d < bestDistance || (d == bestDistance && k == previous)) {
          bestDistance = d;
          best = k;
        }
      }

      if (best != previous) {
        chain.add(best);
        continue;
      }

      // a and previous are reciprocal nearest neighbours: merge previous into a.
      chain
        ..removeLast()
        ..removeLast();
      final b = previous;
      if (bestDistance <= threshold) {
        parent[find(b)] = find(a);
      }
      final sizeA = size[a];
      final sizeB = size[b];
      final total = sizeA + sizeB;
      for (var k = 0; k < n; k++) {
        if (!active[k] || k == a || k == b) {
          continue;
        }
        distances[index(a, k)] =
            (sizeA * distances[index(a, k)] + sizeB * distances[index(b, k)]) /
                total;
      }
      size[a] = total;
      active[b] = false;
      activeCount--;
    }

    final byRoot = <int, List<int>>{};
    for (var i = 0; i < n; i++) {
      byRoot.putIfAbsent(find(i), () => <int>[]).add(i);
    }
    return byRoot.values.toList();
  }

  /// Collapses pages whose fingerprints are nearly identical, so very large
  /// buckets stay within memory. The radius is tiny compared with the grouping
  /// thresholds, so this does not change the outcome in practice.
  static List<List<int>> _collapseNearDuplicates(List<PageFingerprint> items) {
    final groups = <List<int>>[];
    for (var i = 0; i < items.length; i++) {
      List<int>? target;
      for (final group in groups) {
        if (items[group.first].distanceTo(items[i]) <= _collapseDistance) {
          target = group;
          break;
        }
      }
      if (target == null) {
        groups.add([i]);
      } else {
        target.add(i);
      }
    }
    return groups;
  }
}
