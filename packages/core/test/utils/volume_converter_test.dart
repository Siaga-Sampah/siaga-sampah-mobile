import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('VolumeConverter', () {
    test('converts liters to cubic meters and back', () {
      expect(VolumeConverter.litersToCubicMeters(120), 0.12);
      expect(VolumeConverter.litersToCubicMeters(800), 0.8);
      expect(VolumeConverter.cubicMetersToLiters(0.45), 450);
    });

    test('formats liters and cubic meters with Indonesian decimals', () {
      expect(VolumeConverter.formatLiters(120), '120 L');
      expect(VolumeConverter.formatCubicMeters(0.12), '0,12 m³');
      expect(VolumeConverter.formatCubicMeters(3.2), '3,20 m³');
    });
  });
}
