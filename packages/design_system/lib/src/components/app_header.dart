import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_typography.dart';
import 'role_badge.dart';

/// Screen header: greeting, bold title, role badge, and optional notification
/// action with an unread count.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.greeting,
    this.roleLabel,
    this.onNotificationTap,
    this.notificationCount = 0,
    this.trailing,
  });

  final String title;
  final String? greeting;
  final String? roleLabel;
  final VoidCallback? onNotificationTap;
  final int notificationCount;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (greeting != null) ...[
                Text(greeting!, style: AppTypography.caption),
                const SizedBox(height: AppSpacing.xs),
              ],
              Text(title, style: AppTypography.largeTitle),
            ],
          ),
        ),
        if (roleLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: RoleBadge(label: roleLabel!),
          ),
        if (onNotificationTap != null) ...[
          const SizedBox(width: AppSpacing.sm),
          _NotificationButton(
            onTap: onNotificationTap!,
            count: notificationCount,
          ),
        ],
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.onTap, required this.count});

  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onTap,
          tooltip: 'Notifikasi',
          icon: const Icon(Icons.notifications_outlined, size: AppSizes.iconLg),
        ),
        if (count > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              decoration: const BoxDecoration(
                color: AppColors.error,
                borderRadius: AppRadii.chip,
              ),
              child: Text(
                count > 9 ? '9+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 9,
                  height: 1.4,
                  fontWeight: FontWeight.w700,
                  color: AppColors.surface,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
