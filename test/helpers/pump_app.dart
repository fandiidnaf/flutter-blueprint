import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blueprint/core/theme/app_theme.dart';
import 'package:flutter_blueprint/core/theme/locale_cubit.dart';
import 'package:flutter_blueprint/core/theme/theme_mode_cubit.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_toast.dart';
import 'package:flutter_blueprint/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

/// Pumps [child] inside a Material 3 + localized widget test harness.
Future<void> pumpTestApp(
  WidgetTester tester,
  Widget child, {
  ThemeModeCubit? themeModeCubit,
  LocaleCubit? localeCubit,
  bool settle = true,
}) async {
  final ownedThemeCubit = themeModeCubit ?? ThemeModeCubit();
  final ownedLocaleCubit = localeCubit ?? LocaleCubit();

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeModeCubit>.value(value: ownedThemeCubit),
        BlocProvider<LocaleCubit>.value(value: ownedLocaleCubit),
      ],
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return ToastificationWrapper(
                config: AppToast.defaultConfig,
                child: MaterialApp(
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: themeMode,
                  locale: locale,
                  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                    AppLocalizations.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: child,
                ),
              );
            },
          );
        },
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// Verifies Flutter's built-in label accessibility guidelines, optional tap-target
/// checks, and optional WCAG AA text contrast guidelines.
Future<void> expectAccessibilityGuidelines(
  WidgetTester tester, {
  bool checkContrast = false,
  bool checkTapTarget = true,
}) async {
  final handle = tester.ensureSemantics();
  try {
    if (checkTapTarget) {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    }
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    if (checkContrast) {
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
  } finally {
    handle.dispose();
  }
}
