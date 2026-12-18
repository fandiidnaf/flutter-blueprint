import 'package:flutter_blueprint/core/theme/app_theme.dart';
import 'package:flutter_blueprint/navigation/config/app_page_transitions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppPageTransitions', () {
    testWidgets(
      'adaptive supports iOS left-edge swipe back in GoRouter',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/',
          routes: <RouteBase>[
            GoRoute(
              path: '/',
              pageBuilder: (context, state) => AppPageTransitions.adaptive<void>(
                key: state.pageKey,
                child: Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => context.push('/detail'),
                      child: const Text('Open Detail'),
                    ),
                  ),
                ),
              ),
              routes: <RouteBase>[
                GoRoute(
                  path: 'detail',
                  pageBuilder: (context, state) =>
                      AppPageTransitions.adaptive<void>(
                        key: state.pageKey,
                        child: const Scaffold(body: Text('Detail Page')),
                      ),
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light().copyWith(platform: TargetPlatform.iOS),
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Detail'));
        await tester.pumpAndSettle();
        expect(find.text('Detail Page'), findsOneWidget);

        await tester.dragFrom(const Offset(5, 300), const Offset(500, 0));
        await tester.pumpAndSettle();

        expect(find.text('Open Detail'), findsOneWidget);
        expect(find.text('Detail Page'), findsNothing);
      },
    );

    testWidgets(
      'adaptive preserves iOS left-edge swipe back when disableAnimations is true',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/',
          routes: <RouteBase>[
            GoRoute(
              path: '/',
              pageBuilder: (context, state) => AppPageTransitions.adaptive<void>(
                key: state.pageKey,
                child: Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => context.push('/detail'),
                      child: const Text('Open Detail'),
                    ),
                  ),
                ),
              ),
              routes: <RouteBase>[
                GoRoute(
                  path: 'detail',
                  pageBuilder: (context, state) =>
                      AppPageTransitions.adaptive<void>(
                        key: state.pageKey,
                        child: const Scaffold(body: Text('Detail Page')),
                      ),
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MaterialApp.router(
              theme: AppTheme.light().copyWith(platform: TargetPlatform.iOS),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Detail'));
        await tester.pumpAndSettle();
        expect(find.text('Detail Page'), findsOneWidget);

        await tester.dragFrom(const Offset(5, 300), const Offset(500, 0));
        await tester.pumpAndSettle();

        expect(find.text('Open Detail'), findsOneWidget);
        expect(find.text('Detail Page'), findsNothing);
      },
    );
  });
}
