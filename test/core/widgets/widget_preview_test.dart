import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/theme/app_extended_colors.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_error_view.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppPreview', () {
    test('transform applies default theme, English l10n, and wrapper', () {
      const preview = AppPreview(name: 'Sample');
      final transformed = preview.transform();

      expect(transformed.name, 'Sample');
      expect(transformed.theme, isNotNull);
      expect(transformed.localizations, isNotNull);
      expect(transformed.wrapper, isNotNull);

      final locData = transformed.localizations!();
      expect(locData.locale, const Locale('en'));
      expect(locData.localizationsDelegates, isNotNull);
    });

    test('transform selects Indonesian localizations when locale is id', () {
      const preview = AppPreview(locale: Locale('id'));
      final transformed = preview.transform();

      final locData = transformed.localizations!();
      expect(locData.locale, const Locale('id'));
    });

    testWidgets(
      'AppPreviewThemeData applies light/dark M3 theme and AppExtendedColors',
      (tester) async {
        Brightness? observedBrightness;
        AppExtendedColors? observedExtendedColors;

        Widget buildHarness(Brightness brightness) {
          return MediaQuery(
            data: MediaQueryData(platformBrightness: brightness),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) {
                  return const AppPreviewThemeData().apply(
                    context,
                    Builder(
                      builder: (innerContext) {
                        observedBrightness =
                            innerContext.colorScheme.brightness;
                        observedExtendedColors = innerContext.extendedColors;
                        return const SizedBox.shrink();
                      },
                    ),
                  );
                },
              ),
            ),
          );
        }

        await tester.pumpWidget(buildHarness(Brightness.light));
        expect(observedBrightness, Brightness.light);
        expect(observedExtendedColors, AppExtendedColors.light);

        await tester.pumpWidget(buildHarness(Brightness.dark));
        expect(observedBrightness, Brightness.dark);
        expect(observedExtendedColors, AppExtendedColors.dark);
      },
    );

    testWidgets('appPreviewWrapper clamps text scaling to 0.85..2.0', (
      tester,
    ) async {
      double? observedScale;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(3.5)),
          child: appPreviewWrapper(
            Builder(
              builder: (context) {
                observedScale = MediaQuery.textScalerOf(context).scale(1);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(observedScale, 2.0);
    });

    testWidgets(
      'previewAppErrorViewInline renders with AppPreview theme and l10n',
      (tester) async {
        final preview = const AppPreview().transform();
        final locData = preview.localizations!();

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(),
            child: Localizations(
              locale: locData.locale!,
              delegates: locData.localizationsDelegates!.toList(),
              child: Builder(
                builder: (context) {
                  return preview.theme!().apply(
                    context,
                    preview.wrapper!(previewAppErrorViewInline()),
                  );
                },
              ),
            ),
          ),
        );

        expect(find.text('Something needs attention'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
      },
    );
  });
}
