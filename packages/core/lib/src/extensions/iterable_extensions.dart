/// Collection helpers used by mock data, analytics, and day-grouped lists.
extension IterableExtensions<T> on Iterable<T> {
  /// Groups items by a key, preserving first-seen key order.
  Map<K, List<T>> groupBy<K>(K Function(T item) keyOf) {
    final grouped = <K, List<T>>{};
    for (final item in this) {
      grouped.putIfAbsent(keyOf(item), () => <T>[]).add(item);
    }
    return grouped;
  }

  /// Sums a numeric projection over all items.
  num sumBy(num Function(T item) selector) =>
      fold<num>(0, (sum, item) => sum + selector(item));

  /// Returns a new list sorted by a comparable projection.
  List<T> sortedBy<K extends Comparable<K>>(K Function(T item) selector) {
    final list = toList()..sort((a, b) => selector(a).compareTo(selector(b)));
    return list;
  }
}
