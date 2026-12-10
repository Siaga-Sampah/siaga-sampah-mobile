import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_typography.dart';

/// Visual variants of [AppButton].
enum AppButtonVariant { primary, secondary, ghost, danger }

/// Primary action button used across all four apps.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final progressColor = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => AppColors.surface,
      AppButtonVariant.secondary || AppButtonVariant.ghost => AppColors.primary,
    };

    final child = isLoading
        ? SizedBox(
            width: AppSizes.icon,
            height: AppSizes.icon,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: progressColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconSm),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(label),
            ],
          );

    const shape = RoundedRectangleBorder(borderRadius: AppRadii.button);
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.lg);

    final button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.buttonHeight),
          padding: padding,
          shape: shape,
          elevation: 0,
          textStyle: AppTypography.button,
        ),
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.buttonHeight),
          padding: padding,
          shape: shape,
          side: const BorderSide(color: AppColors.border),
          textStyle: AppTypography.button,
        ),
        child: child,
      ),
      AppButtonVariant.ghost => TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSizes.touchTarget),
          padding: padding,
          textStyle: AppTypography.button,
        ),
        child: child,
      ),
      AppButtonVariant.danger => ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.surface,
          minimumSize: const Size(0, AppSizes.buttonHeight),
          padding: padding,
          shape: shape,
          elevation: 0,
          textStyle: AppTypography.button,
        ),
        child: child,
      ),
    };

    return SizedBox(
      width: expand ? double.infinity : null,
      height: AppSizes.buttonHeight,
      child: button,
    );
  }
}
