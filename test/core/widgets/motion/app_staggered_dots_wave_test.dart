import 'package:flutter_blueprint/core/theme/app_theme.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_staggered_dots_wave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders staggered wave loader with requested size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Center(child: AppStaggeredDotsWave(size: 48)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(AppStaggeredDotsWave), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppStaggeredDotsWave)),
      const Size(48, 48),
    );
  });

  testWidgets('renders static balanced wave when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Center(child: AppStaggeredDotsWave(size: 40)),
        ),
      ),
    );

    expect(find.byType(AppStaggeredDotsWave), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
