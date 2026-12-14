import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_extended_colors.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_theme.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Theme, Breakpoints, Motion & Cubits', () {
    test('AppTheme light and dark configure M3 color schemes and extension', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();

      expect(light.useMaterial3, isTrue);
      expect(light.colorScheme.brightness, Brightness.light);
      expect(light.extension<AppExtendedColors>(), AppExtendedColors.light);

      expect(dark.useMaterial3, isTrue);
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(dark.extension<AppExtendedColors>(), AppExtendedColors.dark);
    });

    test('AppWindowSize resolves compact, medium, and short-height landscape', () {
      expect(AppWindowSize.fromDimensions(360, 800), AppWindowSize.compact);
      expect(AppWindowSize.fromDimensions(700, 900), AppWindowSize.medium);
      expect(AppWindowSize.fromDimensions(900, 360), AppWindowSize.medium);
      expect(AppWindowSize.fromDimensions(1024, 768), AppWindowSize.expanded);
    });

    test('ThemeModeCubit and LocaleCubit toggle cleanly', () {
      final themeCubit = ThemeModeCubit();
      expect(themeCubit.state, ThemeMode.light);
      themeCubit.toggleLightDark();
      expect(themeCubit.state, ThemeMode.dark);
      themeCubit.close();

      final localeCubit = LocaleCubit();
      expect(localeCubit.state, const Locale('en'));
      localeCubit.toggleLocale();
      expect(localeCubit.state, const Locale('id'));
      localeCubit.close();
    });

    testWidgets('AppMotion respects disableAnimations and caps stagger index', (
      tester,
    ) async {
      Duration? normalDuration;
      Duration? reducedDuration;
      Duration? cappedStagger;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: Builder(
            builder: (context) {
              normalDuration = AppMotion.resolveDuration(
                context,
                AppMotion.medium,
              );
              cappedStagger = AppMotion.staggerDelay(
                context,
                AppMotion.maxStaggerIndex + 2,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              reducedDuration = AppMotion.resolveDuration(
                context,
                AppMotion.medium,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(normalDuration, AppMotion.medium);
      expect(cappedStagger, Duration.zero);
      expect(reducedDuration, Duration.zero);
    });
  });
}
