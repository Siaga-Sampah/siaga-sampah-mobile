import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_typography.dart';

/// Semantic tone of a [StatusPill].
enum StatusTone { neutral, primary, success, warning, error, info }

/// Rounded status label that always pairs color with explicit text.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  ({Color background, Color foreground}) get _colors => switch (tone) {
    StatusTone.neutral => (
      background: AppColors.background,
      foreground: AppColors.textSecondary,
    ),
    StatusTone.primary => (
      background: AppColors.primaryTint,
      foreground: AppColors.primary,
    ),
    StatusTone.success => (
      background: AppColors.successTint,
      foreground: AppColors.success,
    ),
    StatusTone.warning => (
      background: AppColors.warningTint,
      foreground: AppColors.warning,
    ),
    StatusTone.error => (
      background: AppColors.errorTint,
      foreground: AppColors.error,
    ),
    StatusTone.info => (
      background: AppColors.infoTint,
      foreground: AppColors.info,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadii.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: colors.foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: AppTypography.pill.copyWith(color: colors.foreground),
          ),
        ],
      ),
    );
  }
}
