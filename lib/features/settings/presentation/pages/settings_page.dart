import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/generated/assets.gen.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/layout/tab_placeholder_view.dart';
import 'package:material_ui/material_ui.dart';

/// Settings tab demonstrating runtime Light/Dark theme and `en`/`id` locale switching.
class SettingsPage extends StatelessWidget {
  const SettingsPage({required this.onOpenShowcase, super.key});

  final VoidCallback onOpenShowcase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: TabPlaceholderView(
        icon: Assets.icons.icSettings,
        title: l10n.settingsTitle,
        subtitle: l10n.settingsPlaceholderSubtitle(tab: l10n.navSettings),
        action: Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.space100,
          runSpacing: AppSpacing.space100,
          children: <Widget>[
            AppButton.filled(
              label: l10n.settingsThemeToggle,
              size: AppButtonSize.small,
              ensureMinTapTarget: true,
              leadingIcon: const Icon(Icons.brightness_6_outlined),
              onPressed: () => context.read<ThemeModeCubit>().toggleLightDark(),
            ),
            AppButton.outlined(
              label: l10n.settingsLocaleToggle,
              size: AppButtonSize.small,
              ensureMinTapTarget: true,
              leadingIcon: const Icon(Icons.translate),
              onPressed: () => context.read<LocaleCubit>().toggleLocale(),
            ),
            AppButton.text(
              label: l10n.settingsOpenShowcase,
              size: AppButtonSize.small,
              ensureMinTapTarget: true,
              onPressed: onOpenShowcase,
            ),
          ],
        ),
      ),
    );
  }
}
