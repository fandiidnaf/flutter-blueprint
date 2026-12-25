import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/config/env_config.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable display metadata for [AppVersionFooter].
///
/// Resolved by route builders from platform app-info providers and [EnvConfig]
/// so UI widgets never touch `GetIt` directly.
class AppVersionInfo extends Equatable {
  const AppVersionInfo({
    required this.versionName,
    required this.buildNumber,
    this.flavor = AppFlavor.prod,
  });

  final String versionName;
  final String buildNumber;
  final AppFlavor flavor;

  /// Returns `true` when [flavor] should be displayed as a non-prod suffix.
  bool get showFlavorSuffix => flavor != AppFlavor.prod;

  @override
  List<Object?> get props => <Object?>[versionName, buildNumber, flavor];
}

/// Centered app-version footer displaying `<appTitle> v<version> (<build>)` on
/// production builds and appending `· <flavor>` on non-production builds.
class AppVersionFooter extends StatelessWidget {
  const AppVersionFooter({
    required this.info,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.space150),
    super.key,
  });

  final AppVersionInfo info;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final version = info.versionName.trim();
    if (version.isEmpty) {
      return const SizedBox.shrink();
    }
    final buildNumber = info.buildNumber.trim();
    final l10n = context.l10n;
    final label = info.showFlavorSuffix
        ? l10n.appVersionLabelWithFlavor(
            appName: l10n.appTitle,
            version: version,
            buildNumber: buildNumber,
            flavor: info.flavor.name,
          )
        : l10n.appVersionLabel(
            appName: l10n.appTitle,
            version: version,
            buildNumber: buildNumber,
          );

    return Padding(
      padding: padding,
      child: Center(
        heightFactor: 1,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.textTheme.bodySmall?.withColor(
            context.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

@AppPreview(
  group: 'Core Layout',
  name: 'AppVersionFooter (Dev)',
  size: Size(360, 80),
)
Widget previewAppVersionFooter() {
  return const AppVersionFooter(
    info: AppVersionInfo(
      versionName: '1.3.0',
      buildNumber: '4',
      flavor: AppFlavor.dev,
    ),
  );
}
