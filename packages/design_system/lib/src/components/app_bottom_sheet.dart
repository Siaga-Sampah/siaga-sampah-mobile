import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_typography.dart';

/// Standard modal bottom sheet with handle, title, close action, and
/// keyboard-aware padding.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.padding = AppSpacing.sheetPadding,
    this.showHandle = true,
  });

  final Widget child;
  final String? title;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry padding;
  final bool showHandle;

  /// Opens the sheet through the app router's navigator.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      barrierColor: AppColors.scrim,
      builder: (sheetContext) => AppBottomSheet(
        title: title,
        onClose: () => Navigator.of(sheetContext).pop(),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHandle)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: AppSpacing.sm),
                decoration: const BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadii.chip,
                ),
              ),
            ),
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(title!, style: AppTypography.title)),
                  if (onClose != null)
                    IconButton(
                      onPressed: onClose,
                      tooltip: 'Tutup',
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
