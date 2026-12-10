import 'package:flutter/painting.dart';

/// Forest Teal palette and semantic status colors from `DESIGN.md`.
abstract final class AppColors {
  // Brand.
  static const Color primary = Color(0xFF0D6E5B);
  static const Color primaryDark = Color(0xFF094D40);
  static const Color primaryTint = Color(0xFFE6F4F1);

  // Surfaces.
  static const Color background = Color(0xFFF4F7F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);

  // Text.
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF9CA3AF);
  static const Color onPrimaryMuted = Color(0xB3FFFFFF);
  static const Color kpiDivider = Color(0x33FFFFFF);

  // Semantic.
  static const Color success = Color(0xFF047857);
  static const Color successTint = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFB45309);
  static const Color warningTint = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorTint = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0369A1);
  static const Color infoTint = Color(0xFFE0F2FE);

  // Special surfaces.
  static const Color scannerOverlay = Color(0xFF0B2E26);
  static const Color scrim = Color(0x66111827);

  static const Color white = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);
}
