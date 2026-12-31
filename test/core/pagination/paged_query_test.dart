import 'package:flutter_blueprint/core/pagination/paged_query.dart';
import 'package:flutter_blueprint/core/pagination/paged_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PageQuery & OffsetQuery', () {
    test('PageQuery emits query params, advances, and resets cleanly', () {
      const q = PageQuery(page: 0, size: 15, initialPage: 0);
      expect(q.toQueryParameters(), <String, dynamic>{'page': 0, 'size': 15});
      expect(q.next().toQueryParameters(), <String, dynamic>{
        'page': 1,
        'size': 15,
      });
      expect(q.next().reset(), q);
    });

    test('OffsetQuery advances by receivedCount and resets to 0', () {
      const q = OffsetQuery(offset: 0, limit: 20);
      expect(q.toQueryParameters(), <String, dynamic>{
        'offset': 0,
        'limit': 20,
      });
      final next = q.next(receivedCount: 12);
      expect(next.offset, 12);
      expect(next.reset(), q);
    });

    test('PagedResult.fromBatch infers hasMore from query.pageSize', () {
      const query = OffsetQuery(offset: 0, limit: 2);
      final full = PagedResult<int>.fromBatch(
        items: const <int>[1, 2],
        query: query,
      );
      expect(full.hasMore, isTrue);
      expect(full.nextQuery, const OffsetQuery(offset: 2, limit: 2));

      final partial = PagedResult<int>.fromBatch(
        items: const <int>[1],
        query: query,
      );
      expect(partial.hasMore, isFalse);
      expect(partial.nextQuery, isNull);
    });
  });
}
