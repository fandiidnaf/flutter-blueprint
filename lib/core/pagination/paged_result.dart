import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';
import 'package:flutter_blueprint/core/pagination/paged_query.dart';

/// Immutable response envelope for a single fetched page/batch of [T].
class PagedResult<T> extends Equatable implements LogFieldsConvertible {
  const PagedResult({
    required this.items,
    required this.hasMore,
    this.nextQuery,
  });

  /// Infers [hasMore] and [nextQuery] from `items.length >= query.pageSize`
  /// when the backend omits an explicit cursor or next URL.
  factory PagedResult.fromBatch({
    required List<T> items,
    required PagedQuery query,
    bool? hasMoreOverride,
  }) {
    final resolvedHasMore = hasMoreOverride ?? (items.length >= query.pageSize);
    final PagedQuery? resolvedNextQuery;
    if (!resolvedHasMore) {
      resolvedNextQuery = null;
    } else if (query is OffsetQuery) {
      resolvedNextQuery = query.next(receivedCount: items.length);
    } else {
      resolvedNextQuery = query.next();
    }

    return PagedResult<T>(
      items: List<T>.unmodifiable(items),
      hasMore: resolvedHasMore,
      nextQuery: resolvedNextQuery,
    );
  }

  final List<T> items;
  final bool hasMore;
  final PagedQuery? nextQuery;

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'itemCount': items.length,
    'hasMore': hasMore,
    'hasNextQuery': nextQuery != null,
  };

  @override
  List<Object?> get props => <Object?>[items, hasMore, nextQuery];
}
