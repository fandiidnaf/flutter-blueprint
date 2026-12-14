import 'package:material_ui/material_ui.dart';

/// Custom semantic and extended color tokens outside standard M3 [ColorScheme].
///
/// Includes semantic status roles (`success*`, `warning*`), brand/surface
/// gradients (`gradient*`, `headerMint*`, `headerSky*`), text hierarchy roles,
/// and legacy/convenience roles (`background`, `onBackground`, `surfaceVariant`).
@immutable
class AppExtendedColors extends ThemeExtension<AppExtendedColors> {
  const AppExtendedColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.gradientPrimary,
    required this.gradientSecondary,
    required this.gradientTertiary,
    required this.gradientQuaternary,
    required this.headerMintTop,
    required this.headerMintMid,
    required this.headerMintBottom,
    required this.headerSkyTop,
    required this.headerSkyBottom,
    required this.primaryVariant,
    required this.background,
    required this.onBackground,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color gradientPrimary;
  final Color gradientSecondary;
  final Color gradientTertiary;
  final Color gradientQuaternary;
  final Color headerMintTop;
  final Color headerMintMid;
  final Color headerMintBottom;
  final Color headerSkyTop;
  final Color headerSkyBottom;
  final Color primaryVariant;
  final Color background;
  final Color onBackground;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  static const AppExtendedColors light = AppExtendedColors(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF052E16),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF451A03),
    gradientPrimary: Color(0xFF5C7CFA),
    gradientSecondary: Color(0xFF4263EB),
    gradientTertiary: Color(0xFF3B5BDB),
    gradientQuaternary: Color(0xFF2B44B3),
    headerMintTop: Color(0xFFE6F4FF),
    headerMintMid: Color(0xFFE6FCFA),
    headerMintBottom: Color(0xFFE8FFF4),
    headerSkyTop: Color(0xFFDCEBFF),
    headerSkyBottom: Color(0xFFEDF4FF),
    primaryVariant: Color(0xFF4C6EF5),
    background: Color(0xFFF8FAFC),
    onBackground: Color(0xFF0F172A),
    surfaceVariant: Color(0xFFEEF2FF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
  );

  static const AppExtendedColors dark = AppExtendedColors(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFDCFCE7),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF451A03),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFEF3C7),
    gradientPrimary: Color(0xFF5C7CFA),
    gradientSecondary: Color(0xFF4263EB),
    gradientTertiary: Color(0xFF3B5BDB),
    gradientQuaternary: Color(0xFF2B44B3),
    headerMintTop: Color(0xFF132238),
    headerMintMid: Color(0xFF132B30),
    headerMintBottom: Color(0xFF122923),
    headerSkyTop: Color(0xFF14213D),
    headerSkyBottom: Color(0xFF171E2E),
    primaryVariant: Color(0xFF748FFC),
    background: Color(0xFF0B0D11),
    onBackground: Color(0xFFE2E8F0),
    surfaceVariant: Color(0xFF1E222B),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
  );

  @override
  AppExtendedColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? gradientPrimary,
    Color? gradientSecondary,
    Color? gradientTertiary,
    Color? gradientQuaternary,
    Color? headerMintTop,
    Color? headerMintMid,
    Color? headerMintBottom,
    Color? headerSkyTop,
    Color? headerSkyBottom,
    Color? primaryVariant,
    Color? background,
    Color? onBackground,
    Color? surfaceVariant,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
  }) {
    return AppExtendedColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      gradientPrimary: gradientPrimary ?? this.gradientPrimary,
      gradientSecondary: gradientSecondary ?? this.gradientSecondary,
      gradientTertiary: gradientTertiary ?? this.gradientTertiary,
      gradientQuaternary: gradientQuaternary ?? this.gradientQuaternary,
      headerMintTop: headerMintTop ?? this.headerMintTop,
      headerMintMid: headerMintMid ?? this.headerMintMid,
      headerMintBottom: headerMintBottom ?? this.headerMintBottom,
      headerSkyTop: headerSkyTop ?? this.headerSkyTop,
      headerSkyBottom: headerSkyBottom ?? this.headerSkyBottom,
      primaryVariant: primaryVariant ?? this.primaryVariant,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  AppExtendedColors lerp(
    covariant ThemeExtension<AppExtendedColors>? other,
    double t,
  ) {
    if (other is! AppExtendedColors) {
      return this;
    }

    return AppExtendedColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      gradientPrimary: Color.lerp(gradientPrimary, other.gradientPrimary, t)!,
      gradientSecondary: Color.lerp(
        gradientSecondary,
        other.gradientSecondary,
        t,
      )!,
      gradientTertiary: Color.lerp(
        gradientTertiary,
        other.gradientTertiary,
        t,
      )!,
      gradientQuaternary: Color.lerp(
        gradientQuaternary,
        other.gradientQuaternary,
        t,
      )!,
      headerMintTop: Color.lerp(headerMintTop, other.headerMintTop, t)!,
      headerMintMid: Color.lerp(headerMintMid, other.headerMintMid, t)!,
      headerMintBottom: Color.lerp(
        headerMintBottom,
        other.headerMintBottom,
        t,
      )!,
      headerSkyTop: Color.lerp(headerSkyTop, other.headerSkyTop, t)!,
      headerSkyBottom: Color.lerp(headerSkyBottom, other.headerSkyBottom, t)!,
      primaryVariant: Color.lerp(primaryVariant, other.primaryVariant, t)!,
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppExtendedColors &&
        other.success == success &&
        other.onSuccess == onSuccess &&
        other.successContainer == successContainer &&
        other.onSuccessContainer == onSuccessContainer &&
        other.warning == warning &&
        other.onWarning == onWarning &&
        other.warningContainer == warningContainer &&
        other.onWarningContainer == onWarningContainer &&
        other.gradientPrimary == gradientPrimary &&
        other.gradientSecondary == gradientSecondary &&
        other.gradientTertiary == gradientTertiary &&
        other.gradientQuaternary == gradientQuaternary &&
        other.headerMintTop == headerMintTop &&
        other.headerMintMid == headerMintMid &&
        other.headerMintBottom == headerMintBottom &&
        other.headerSkyTop == headerSkyTop &&
        other.headerSkyBottom == headerSkyBottom &&
        other.primaryVariant == primaryVariant &&
        other.background == background &&
        other.onBackground == onBackground &&
        other.surfaceVariant == surfaceVariant &&
        other.textPrimary == textPrimary &&
        other.textSecondary == textSecondary &&
        other.textMuted == textMuted;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    success,
    onSuccess,
    successContainer,
    onSuccessContainer,
    warning,
    onWarning,
    warningContainer,
    onWarningContainer,
    gradientPrimary,
    gradientSecondary,
    gradientTertiary,
    gradientQuaternary,
    headerMintTop,
    headerMintMid,
    headerMintBottom,
    headerSkyTop,
    headerSkyBottom,
    primaryVariant,
    background,
    onBackground,
    surfaceVariant,
    textPrimary,
    textSecondary,
    textMuted,
  ]);
}
