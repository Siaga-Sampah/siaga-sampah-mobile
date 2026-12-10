import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_typography.dart';

/// Horizontal numbered stepper used by the resident request progress card.
class StepProgressIndicator extends StatelessWidget {
  const StepProgressIndicator({
    super.key,
    required this.steps,
    required this.currentStep,
    this.activeColor = AppColors.primary,
    this.inactiveColor = AppColors.border,
  });

  final List<String> steps;
  final int currentStep;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < steps.length; index++) ...[
          if (index > 0)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSizes.stepDot / 2 - 1),
                child: Container(
                  height: 2,
                  color: index <= currentStep ? activeColor : inactiveColor,
                ),
              ),
            ),
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Container(
                  width: AppSizes.stepDot,
                  height: AppSizes.stepDot,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index <= currentStep
                        ? activeColor
                        : AppColors.surface,
                    border: Border.all(
                      color: index <= currentStep ? activeColor : inactiveColor,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: index <= currentStep
                          ? AppColors.surface
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  steps[index],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.small.copyWith(
                    color: index == currentStep
                        ? activeColor
                        : AppColors.textSecondary,
                    fontWeight: index == currentStep
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
