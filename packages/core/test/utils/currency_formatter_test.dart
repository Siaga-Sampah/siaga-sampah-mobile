import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('rupiah groups thousands with dots', () {
      expect(CurrencyFormatter.rupiah(0), 'Rp0');
      expect(CurrencyFormatter.rupiah(25000), 'Rp25.000');
      expect(CurrencyFormatter.rupiah(3250000), 'Rp3.250.000');
      expect(CurrencyFormatter.rupiah(1000000000), 'Rp1.000.000.000');
    });

    test('rupiah supports an optional space and negative values', () {
      expect(
        CurrencyFormatter.rupiah(3250000, withSpace: true),
        'Rp 3.250.000',
      );
      expect(CurrencyFormatter.rupiah(-25000), '-Rp25.000');
    });

    test('rupiah supports decimals with a comma separator', () {
      expect(CurrencyFormatter.rupiah(1234.5, fractionDigits: 2), 'Rp1.234,50');
    });

    test('compact uses rb and jt suffixes', () {
      expect(CurrencyFormatter.compact(500), 'Rp500');
      expect(CurrencyFormatter.compact(1000), 'Rp1rb');
      expect(CurrencyFormatter.compact(650000), 'Rp650rb');
      expect(CurrencyFormatter.compact(4350000), 'Rp4,35jt');
      expect(CurrencyFormatter.compact(12000000), 'Rp12jt');
      expect(CurrencyFormatter.compact(-650000), '-Rp650rb');
    });
  });
}
