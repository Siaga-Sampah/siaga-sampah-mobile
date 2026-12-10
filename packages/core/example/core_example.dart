// ignore_for_file: avoid_print
import 'package:core/core.dart';

void main() {
  final today = DateTime(2026, 11, 27);

  print(CurrencyFormatter.rupiah(25000)); // Rp25.000
  print(CurrencyFormatter.compact(650000)); // Rp650rb
  print(DateFormatter.formatDateTime(DateTime(2026, 11, 27, 9, 15)));
  print(VolumeConverter.formatCubicMeters(3.2)); // 3,20 m³
  print(Validators.pickupDate(DateTime(2026, 11, 28), today: today)); // null
}
