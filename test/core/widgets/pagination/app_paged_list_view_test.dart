import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/pagination/app_paging_state.dart';
import 'package:flutter_blueprint/core/pagination/paged_query.dart';
import 'package:flutter_blueprint/core/widgets/pagination/app_paged_list_view.dart';
import 'package:flutter_blueprint/core/widgets/pagination/sliver_paged_footer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppPagedListView', () {
    testWidgets('renders initial error and triggers retry', (tester) async {
      var retried = 0;
      await pumpTestApp(
        tester,
        Scaffold(
          body: AppPagedListView<String>(
            state: const AppPagingState<String>(
              status: AppPagingStatus.failure,
              initialFailure: AppFailure.network(),
            ),
            onLoadMore: () {},
            onRetryInitial: () => retried++,
            itemBuilder: (_, item, _) => Text(item),
          ),
        ),
      );

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retried, 1);
    });

    testWidgets('renders empty state when loaded with no items', (tester) async {
      await pumpTestApp(
        tester,
        Scaffold(
          body: AppPagedListView<String>(
            state: const AppPagingState<String>(
              status: AppPagingStatus.loaded,
              items: <String>[],
            ),
            emptyTitle: 'No records yet',
            onLoadMore: () {},
            itemBuilder: (_, item, _) => Text(item),
          ),
        ),
      );

      expect(find.text('No records yet'), findsOneWidget);
    });

    testWidgets(
      'triggers onLoadMore near threshold, stops looping on error, and shows end-of-list',
      (tester) async {
        var loadMoreCalls = 0;
        final items = List<String>.generate(10, (i) => 'Item ${i + 1}');

        await pumpTestApp(
          tester,
          Scaffold(
            body: AppPagedListView<String>(
              state: AppPagingState<String>(
                status: AppPagingStatus.loaded,
                items: items,
                hasMore: true,
                nextQuery: const PageQuery(page: 1, size: 10),
              ),
              invisibleItemsThreshold: 3,
              onLoadMore: () => loadMoreCalls++,
              itemBuilder: (_, item, _) => SizedBox(
                height: 100,
                child: Text(item),
              ),
            ),
          ),
        );

        await tester.scrollUntilVisible(find.text('Item 10'), 300);
        await tester.pumpAndSettle();
        expect(loadMoreCalls, greaterThanOrEqualTo(1));

        var retryCalls = 0;
        loadMoreCalls = 0;
        await pumpTestApp(
          tester,
          Scaffold(
            body: AppPagedListView<String>(
              state: AppPagingState<String>(
                status: AppPagingStatus.loaded,
                items: items,
                hasMore: true,
                loadMoreFailure: const AppFailure.network(),
                nextQuery: const PageQuery(page: 1, size: 10),
              ),
              onLoadMore: () => loadMoreCalls++,
              onRetryLoadMore: () => retryCalls++,
              itemBuilder: (_, item, _) => SizedBox(
                height: 60,
                child: Text(item),
              ),
            ),
          ),
        );

        expect(loadMoreCalls, 0);
        await tester.scrollUntilVisible(find.text('Retry'), 200);
        await tester.tap(find.text('Retry'));
        await tester.pump();
        expect(retryCalls, 1);

        await pumpTestApp(
          tester,
          Scaffold(
            body: AppPagedListView<String>(
              state: const AppPagingState<String>(
                status: AppPagingStatus.loaded,
                items: <String>['One', 'Two'],
                hasMore: false,
              ),
              onLoadMore: () {},
              itemBuilder: (_, item, _) => ListTile(title: Text(item)),
            ),
          ),
        );

        expect(find.text('All items have been displayed'), findsOneWidget);
        await expectAccessibilityGuidelines(tester, checkContrast: true);
      },
    );

    testWidgets('SliverPagedFooter renders inside CustomScrollView', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        const Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverPagedFooter(isLoadingMore: false, hasMore: false),
            ],
          ),
        ),
      );
      expect(find.text('All items have been displayed'), findsOneWidget);
    });
  });
}
