import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('IterableExtensions', () {
    test('groupBy preserves key order', () {
      final grouped = ['a', 'bb', 'c', 'dd'].groupBy((value) => value.length);

      expect(grouped.keys, [1, 2]);
      expect(grouped[1], ['a', 'c']);
      expect(grouped[2], ['bb', 'dd']);
    });

    test('sumBy adds the projection', () {
      expect([1, 2, 3].sumBy((value) => value * 10), 60);
      expect(<int>[].sumBy((value) => value), 0);
    });

    test('sortedBy returns a sorted copy', () {
      final original = [3, 1, 2];
      final sorted = original.sortedBy((value) => value);

      expect(sorted, [1, 2, 3]);
      expect(original, [3, 1, 2]);
    });
  });
}
