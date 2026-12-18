import 'package:flutter/services.dart';
import 'package:flutter_blueprint/core/generated/fonts.gen.dart';
import 'package:flutter_blueprint/core/theme/app_extended_colors.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Material Design 3 theme factory with neutral Light and Dark color schemes
/// and [AppExtendedColors] theme extension.
abstract final class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF3B5BDB),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE0E7FF),
    onPrimaryContainer: Color(0xFF13215C),
    primaryFixed: Color(0xFFDCE4FF),
    primaryFixedDim: Color(0xFFB8C7FF),
    onPrimaryFixed: Color(0xFF0A1440),
    onPrimaryFixedVariant: Color(0xFF253D99),
    secondary: Color(0xFF0F766E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCCFBF1),
    onSecondaryContainer: Color(0xFF042F2E),
    secondaryFixed: Color(0xFFCCFBF1),
    secondaryFixedDim: Color(0xFF99F6E4),
    onSecondaryFixed: Color(0xFF042F2E),
    onSecondaryFixedVariant: Color(0xFF115E59),
    tertiary: Color(0xFFB45309),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFEF3C7),
    onTertiaryContainer: Color(0xFF451A03),
    tertiaryFixed: Color(0xFFFEF3C7),
    tertiaryFixedDim: Color(0xFFFDE68A),
    onTertiaryFixed: Color(0xFF451A03),
    onTertiaryFixedVariant: Color(0xFF78350F),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFEDEA),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    surfaceDim: Color(0xFFE2E8F0),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAFC),
    surfaceContainer: Color(0xFFF1F5F9),
    surfaceContainerHigh: Color(0xFFE2E8F0),
    surfaceContainerHighest: Color(0xFFCBD5E1),
    onSurfaceVariant: Color(0xFF475569),
    outline: Color(0xFFCBD5E1),
    outlineVariant: Color(0xFF94A3B8),
    shadow: Color(0x1F0F172A),
    scrim: Color(0x4C000000),
    inverseSurface: Color(0xFF1E293B),
    onInverseSurface: Color(0xFFF1F5F9),
    inversePrimary: Color(0xFFB8C7FF),
    surfaceTint: Color(0xFF3B5BDB),
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFB8C7FF),
    onPrimary: Color(0xFF162B75),
    primaryContainer: Color(0xFF253D99),
    onPrimaryContainer: Color(0xFFE0E7FF),
    primaryFixed: Color(0xFFDCE4FF),
    primaryFixedDim: Color(0xFFB8C7FF),
    onPrimaryFixed: Color(0xFF0A1440),
    onPrimaryFixedVariant: Color(0xFF253D99),
    secondary: Color(0xFF5EEAD4),
    onSecondary: Color(0xFF003832),
    secondaryContainer: Color(0xFF115E59),
    onSecondaryContainer: Color(0xFFCCFBF1),
    secondaryFixed: Color(0xFFCCFBF1),
    secondaryFixedDim: Color(0xFF99F6E4),
    onSecondaryFixed: Color(0xFF042F2E),
    onSecondaryFixedVariant: Color(0xFF115E59),
    tertiary: Color(0xFFFCD34D),
    onTertiary: Color(0xFF451A03),
    tertiaryContainer: Color(0xFF78350F),
    onTertiaryContainer: Color(0xFFFEF3C7),
    tertiaryFixed: Color(0xFFFEF3C7),
    tertiaryFixedDim: Color(0xFFFDE68A),
    onTertiaryFixed: Color(0xFF451A03),
    onTertiaryFixedVariant: Color(0xFF78350F),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF111318),
    onSurface: Color(0xFFE2E8F0),
    surfaceDim: Color(0xFF0B0D11),
    surfaceBright: Color(0xFF1E222B),
    surfaceContainerLowest: Color(0xFF0B0D11),
    surfaceContainerLow: Color(0xFF171A21),
    surfaceContainer: Color(0xFF1E222B),
    surfaceContainerHigh: Color(0xFF282C37),
    surfaceContainerHighest: Color(0xFF323744),
    onSurfaceVariant: Color(0xFF94A3B8),
    outline: Color(0xFF475569),
    outlineVariant: Color(0xFF334155),
    shadow: Color(0x3D000000),
    scrim: Color(0x66000000),
    inverseSurface: Color(0xFFE2E8F0),
    onInverseSurface: Color(0xFF0F172A),
    inversePrimary: Color(0xFF3B5BDB),
    surfaceTint: Color(0xFFB8C7FF),
  );

  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w400,
      fontSize: 57,
      letterSpacing: -0.25,
      height: 64 / 57,
    ),
    displayMedium: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w400,
      fontSize: 45,
      letterSpacing: 0,
      height: 52 / 45,
    ),
    displaySmall: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w400,
      fontSize: 36,
      letterSpacing: 0,
      height: 44 / 36,
    ),
    headlineLarge: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w400,
      fontSize: 32,
      letterSpacing: 0,
      height: 40 / 32,
    ),
    headlineMedium: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w400,
      fontSize: 28,
      letterSpacing: 0,
      height: 36 / 28,
    ),
    headlineSmall: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w400,
      fontSize: 24,
      letterSpacing: 0,
      height: 32 / 24,
    ),
    titleLarge: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w800,
      fontSize: 22,
      letterSpacing: 0,
      height: 28 / 22,
    ),
    titleMedium: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w700,
      fontSize: 16,
      letterSpacing: 0.15,
      height: 24 / 16,
    ),
    titleSmall: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w700,
      fontSize: 14,
      letterSpacing: 0.1,
      height: 20 / 14,
    ),
    bodyLarge: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w400,
      fontSize: 16,
      letterSpacing: 0.5,
      height: 24 / 16,
    ),
    bodyMedium: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w500,
      fontSize: 14,
      letterSpacing: 0.25,
      height: 20 / 14,
    ),
    bodySmall: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w500,
      fontSize: 12,
      letterSpacing: 0.4,
      height: 16 / 12,
    ),
    labelLarge: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w700,
      fontSize: 14,
      letterSpacing: 0.1,
      height: 20 / 14,
    ),
    labelMedium: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w600,
      fontSize: 12,
      letterSpacing: 0.5,
      height: 16 / 12,
    ),
    labelSmall: TextStyle(
      fontFamily: FontFamily.plusJakartaSans,
      fontWeight: FontWeight.w700,
      fontSize: 12,
      letterSpacing: 0.5,
      height: 16 / 12,
    ),
  );

  static ThemeData light() =>
      _buildTheme(_lightColorScheme, AppExtendedColors.light);

  static ThemeData dark() =>
      _buildTheme(_darkColorScheme, AppExtendedColors.dark);

  /// Edge-to-edge transparent system bars matching [brightness] so Android and
  /// iOS status/navigation bars never render solid black bands.
  static SystemUiOverlayStyle systemOverlayStyleFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;

    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static const PageTransitionsTheme _defaultMaterialTransitions =
      PageTransitionsTheme();

  static final PageTransitionsTheme _pageTransitionsTheme =
      PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: const _ReducedMotionPageTransitionsBuilder(
            delegate: PredictiveBackPageTransitionsBuilder(),
          ),
          TargetPlatform.iOS: _ReducedMotionPageTransitionsBuilder(
            delegate: _defaultMaterialTransitions.builders[TargetPlatform.iOS]!,
            preserveCupertinoSwipeBack: true,
          ),
          TargetPlatform.macOS: _ReducedMotionPageTransitionsBuilder(
            delegate:
                _defaultMaterialTransitions.builders[TargetPlatform.macOS]!,
            preserveCupertinoSwipeBack: true,
          ),
          TargetPlatform.windows: const _ReducedMotionPageTransitionsBuilder(
            delegate: ZoomPageTransitionsBuilder(),
          ),
          TargetPlatform.linux: const _ReducedMotionPageTransitionsBuilder(
            delegate: ZoomPageTransitionsBuilder(),
          ),
        },
      );

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    AppExtendedColors extendedColors,
  ) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: FontFamily.plusJakartaSans,
      textTheme: _textTheme,
    );

    return base.copyWith(
      scaffoldBackgroundColor: extendedColors.background,
      extensions: <ThemeExtension<dynamic>>[extendedColors],
      pageTransitionsTheme: _pageTransitionsTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        systemOverlayStyle: systemOverlayStyleFor(colorScheme.brightness),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumBorder),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.largeBorder,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: extendedColors.background,
        modalBackgroundColor: extendedColors.background,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.large),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumBorder),
        dismissDirection: DismissDirection.horizontal,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space150,
          vertical: AppSpacing.space150,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.smallBorder,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallBorder,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallBorder,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallBorder,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallBorder,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallBorder,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
    );
  }
}

/// Wraps a platform [PageTransitionsBuilder] to honor
/// `MediaQuery.disableAnimationsOf(context)` while keeping iOS/macOS
/// interactive edge-swipe back gestures enabled.
class _ReducedMotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const _ReducedMotionPageTransitionsBuilder({
    required this.delegate,
    this.preserveCupertinoSwipeBack = false,
  });

  final PageTransitionsBuilder delegate;
  final bool preserveCupertinoSwipeBack;

  @override
  Duration get transitionDuration => delegate.transitionDuration;

  @override
  Duration get reverseTransitionDuration => delegate.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => (
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) {
    if (AppMotion.isReducedMotion(context)) {
      return child;
    }
    return delegate.delegatedTransition?.call(
      context,
      animation,
      secondaryAnimation,
      allowSnapshotting,
      child,
    );
  };

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.isReducedMotion(context)) {
      if (preserveCupertinoSwipeBack) {
        final effectivePrimary = route.popGestureInProgress
            ? animation
            : kAlwaysCompleteAnimation;
        return delegate.buildTransitions<T>(
          route,
          context,
          effectivePrimary,
          kAlwaysDismissedAnimation,
          child,
        );
      }
      return child;
    }

    return delegate.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
