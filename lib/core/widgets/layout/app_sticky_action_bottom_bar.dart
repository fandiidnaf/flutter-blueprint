import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Sticky surface-elevated bottom confirmation bar containing a full-width
/// [AppButton.filled] inside `SafeArea(top: false)`.
class AppStickyActionBottomBar extends StatelessWidget {
  const AppStickyActionBottomBar({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.medium),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.12),
            blurRadius: 22,
            spreadRadius: 3,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space200),
          child: AppButton.filled(
            label: label,
            expand: true,
            ensureMinTapTarget: true,
            isLoading: isLoading,
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}
