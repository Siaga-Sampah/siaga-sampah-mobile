import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('NikFormatter', () {
    const nik = '3275011504800012';

    test('masks with configurable prefix and suffix', () {
      expect(NikFormatter.mask(nik), '3275…0012');
      expect(NikFormatter.mask(nik, visiblePrefix: 6), '327501…0012');
    });

    test('returns dash for empty input', () {
      expect(NikFormatter.mask(null), '-');
      expect(NikFormatter.mask('  '), '-');
    });

    test('keeps short values intact', () {
      expect(NikFormatter.mask('123'), '123');
    });
  });
}
