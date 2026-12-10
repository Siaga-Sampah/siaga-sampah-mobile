import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('tokens', () {
    test('brand colors match DESIGN.md', () {
      expect(AppColors.primary, const Color(0xFF0D6E5B));
      expect(AppColors.primaryDark, const Color(0xFF094D40));
      expect(AppColors.primaryTint, const Color(0xFFE6F4F1));
      expect(AppColors.background, const Color(0xFFF4F7F6));
      expect(AppColors.border, const Color(0xFFE5E7EB));
    });

    test('spacing follows the 4-pt scale', () {
      expect(AppSpacing.xs, 4);
      expect(AppSpacing.sm, 8);
      expect(AppSpacing.md, 12);
      expect(AppSpacing.lg, 16);
      expect(AppSpacing.xl, 24);
      expect(AppSpacing.xxl, 32);
    });

    test('radii and sizes expose the documented values', () {
      expect(AppRadii.card, const BorderRadius.all(Radius.circular(16)));
      expect(AppSizes.touchTarget, 48);
      expect(AppSizes.buttonHeight, 48);
      expect(AppDurations.normal, const Duration(milliseconds: 250));
    });
  });

  group('AppTheme', () {
    test('builds a Material 3 light theme with Forest Teal', () {
      final theme = AppTheme.light;

      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.surface, AppColors.surface);
      expect(theme.textTheme.headlineLarge?.fontSize, 26);
    });

    test('configures shared input and navigation styling', () {
      final theme = AppTheme.light;

      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.inputDecorationTheme.fillColor, AppColors.surface);
      expect(theme.navigationBarTheme.height, AppSizes.bottomNavHeight);
      expect(
        theme.navigationBarTheme.labelBehavior,
        NavigationDestinationLabelBehavior.alwaysShow,
      );
    });
  });
}
