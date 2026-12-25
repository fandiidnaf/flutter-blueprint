import 'dart:async';

import 'package:flutter_blueprint/core/widgets/overlays/app_loading_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'runWithAppLoadingDialog blocks taps and Back, then closes on completion',
    (tester) async {
      final completer = Completer<String>();
      var backgroundTaps = 0;
      String? result;

      await pumpTestApp(
        tester,
        Builder(
          builder: (context) => Column(
            children: <Widget>[
              ElevatedButton(
                onPressed: () async {
                  result = await runWithAppLoadingDialog<String>(
                    context,
                    action: () => completer.future,
                  );
                },
                child: const Text('Start'),
              ),
              ElevatedButton(
                onPressed: () => backgroundTaps++,
                child: const Text('Other'),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(AppLoadingDialog), findsOneWidget);
      expect(find.text('Please wait...'), findsOneWidget);
      await expectAccessibilityGuidelines(tester, checkTapTarget: false);

      await tester.tap(find.text('Other'), warnIfMissed: false);
      await tester.pump();
      expect(backgroundTaps, 0);

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(AppLoadingDialog), findsOneWidget);

      completer.complete('done');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(AppLoadingDialog), findsNothing);
      expect(result, 'done');
    },
  );

  testWidgets('runWithAppLoadingDialog closes even when action throws', (
    tester,
  ) async {
    Object? caught;

    await pumpTestApp(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            try {
              await runWithAppLoadingDialog<void>(
                context,
                action: () async {
                  await Future<void>.delayed(Duration.zero);
                  throw StateError('boom');
                },
              );
            } catch (error) {
              caught = error;
            }
          },
          child: const Text('Fail'),
        ),
      ),
    );

    await tester.tap(find.text('Fail'));
    await tester.pumpAndSettle();

    expect(caught, isA<StateError>());
    expect(find.byType(AppLoadingDialog), findsNothing);
  });

  testWidgets(
    'AppLoadingDialogListener removes exact route safely on redirect/dispose',
    (tester) async {
      final isLoading = ValueNotifier<bool>(false);
      addTearDown(isLoading.dispose);
      final showPage = ValueNotifier<bool>(true);
      addTearDown(showPage.dispose);

      await pumpTestApp(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: showPage,
          builder: (context, visible, _) {
            if (!visible) return const Text('Redirected Screen');
            return ValueListenableBuilder<bool>(
              valueListenable: isLoading,
              builder: (context, loading, _) => AppLoadingDialogListener(
                isLoading: loading,
                child: const Text('Form Screen'),
              ),
            );
          },
        ),
      );

      expect(find.byType(AppLoadingDialog), findsNothing);

      isLoading.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(AppLoadingDialog), findsOneWidget);

      showPage.value = false;
      isLoading.value = false;
      await tester.pumpAndSettle();

      expect(find.byType(AppLoadingDialog), findsNothing);
      expect(find.text('Redirected Screen'), findsOneWidget);
    },
  );
}
