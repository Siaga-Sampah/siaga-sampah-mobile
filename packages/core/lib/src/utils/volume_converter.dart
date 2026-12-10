/// Converts and formats waste volume between liters and cubic meters.
abstract final class VolumeConverter {
  static const double litersPerCubicMeter = 1000;

  static double litersToCubicMeters(num liters) => liters / litersPerCubicMeter;

  static double cubicMetersToLiters(num cubicMeters) =>
      cubicMeters * litersPerCubicMeter;

  /// `120 L`.
  static String formatLiters(num liters) => '${liters.toStringAsFixed(0)} L';

  /// `3,20 m³`.
  static String formatCubicMeters(num cubicMeters, {int fractionDigits = 2}) {
    final fixed = cubicMeters.toStringAsFixed(fractionDigits);
    return '${fixed.replaceAll('.', ',')} m³';
  }
}
