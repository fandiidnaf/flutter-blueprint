import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_shimmer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildHost({required Widget child, bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: MaterialApp(
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('AppShimmer', () {
    testWidgets('sweeps a ShaderMask over its child while animating', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildHost(
          child: const AppShimmer(
            child: AppShimmerBox(
              key: ValueKey<String>('shimmer-box'),
              width: 120,
              height: 16,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('shimmer-box')), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isTrue);

      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders static placeholders when disableAnimations is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildHost(
          disableAnimations: true,
          child: const AppShimmer(child: AppShimmerBox(width: 120, height: 16)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ShaderMask), findsNothing);
      expect(find.byType(AppShimmerBox), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('uses theme surface container colors by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildHost(
          disableAnimations: true,
          child: const AppShimmer(child: AppShimmerBox(width: 120, height: 16)),
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(AppShimmerBox));
      final colorScheme = Theme.of(context).colorScheme;
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(AppShimmerBox),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;

      expect(decoration.color, colorScheme.surfaceContainerHighest);
      expect(decoration.borderRadius, AppRadius.smallBorder);
    });
  });
}
