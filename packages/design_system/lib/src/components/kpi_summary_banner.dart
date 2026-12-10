import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_typography.dart';

/// One metric displayed inside a [KpiSummaryBanner].
class KpiMetric {
  const KpiMetric({required this.value, required this.label, this.icon});

  final String value;
  final String label;
  final IconData? icon;
}

/// Dark teal KPI banner used at the top of every role dashboard.
class KpiSummaryBanner extends StatelessWidget {
  const KpiSummaryBanner({
    super.key,
    required this.metrics,
    this.backgroundColor = AppColors.primaryDark,
  });

  final List<KpiMetric> metrics;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadii.card,
      ),
      child: Row(
        children: [
          for (var index = 0; index < metrics.length; index++) ...[
            if (index > 0)
              Container(width: 1, height: 40, color: AppColors.kpiDivider),
            Expanded(child: _MetricColumn(metric: metrics[index])),
          ],
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({required this.metric});

  final KpiMetric metric;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (metric.icon != null) ...[
          Icon(metric.icon, size: 18, color: AppColors.onPrimaryMuted),
          const SizedBox(height: AppSpacing.xs),
        ],
        Text(metric.value, style: AppTypography.kpiValue),
        const SizedBox(height: 2),
        Text(
          metric.label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.kpiLabel,
        ),
      ],
    );
  }
}
