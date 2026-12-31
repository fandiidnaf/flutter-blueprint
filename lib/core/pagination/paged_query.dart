import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';

/// Pure-Dart pagination query contract supporting both `page`/`size` and
/// `offset`/`limit` styles.
sealed class PagedQuery extends Equatable implements LogFieldsConvertible {
  const PagedQuery();

  /// Effective requested batch size used to infer `hasMore`.
  int get pageSize;

  /// Converts this query into HTTP query parameters.
  Map<String, dynamic> toQueryParameters();

  /// Returns the query for the next page/batch.
  PagedQuery next();

  /// Resets back to the first page/offset while preserving size/limit.
  PagedQuery reset();
}

/// Page-number pagination (`?page=0&size=20` or `?page=1&size=20`).
final class PageQuery extends PagedQuery {
  const PageQuery({
    this.page = 0,
    this.size = 20,
    this.initialPage = 0,
    this.pageKey = 'page',
    this.sizeKey = 'size',
  }) : assert(size > 0, 'size must be positive');

  final int page;
  final int size;
  final int initialPage;
  final String pageKey;
  final String sizeKey;

  @override
  int get pageSize => size;

  @override
  Map<String, dynamic> toQueryParameters() => <String, dynamic>{
    pageKey: page,
    sizeKey: size,
  };

  @override
  PageQuery next() => PageQuery(
    page: page + 1,
    size: size,
    initialPage: initialPage,
    pageKey: pageKey,
    sizeKey: sizeKey,
  );

  @override
  PageQuery reset() => PageQuery(
    page: initialPage,
    size: size,
    initialPage: initialPage,
    pageKey: pageKey,
    sizeKey: sizeKey,
  );

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'mode': 'page',
    'page': page,
    'size': size,
  };

  @override
  List<Object?> get props => <Object?>[page, size, initialPage, pageKey, sizeKey];
}

/// Offset-based pagination (`?offset=0&limit=20`).
final class OffsetQuery extends PagedQuery {
  const OffsetQuery({
    this.offset = 0,
    this.limit = 20,
    this.offsetKey = 'offset',
    this.limitKey = 'limit',
  }) : assert(offset >= 0, 'offset must be >= 0'),
       assert(limit > 0, 'limit must be positive');

  final int offset;
  final int limit;
  final String offsetKey;
  final String limitKey;

  @override
  int get pageSize => limit;

  @override
  Map<String, dynamic> toQueryParameters() => <String, dynamic>{
    offsetKey: offset,
    limitKey: limit,
  };

  @override
  OffsetQuery next({int? receivedCount}) => OffsetQuery(
    offset: offset + (receivedCount ?? limit),
    limit: limit,
    offsetKey: offsetKey,
    limitKey: limitKey,
  );

  @override
  OffsetQuery reset() => OffsetQuery(
    offset: 0,
    limit: limit,
    offsetKey: offsetKey,
    limitKey: limitKey,
  );

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'mode': 'offset',
    'offset': offset,
    'limit': limit,
  };

  @override
  List<Object?> get props => <Object?>[offset, limit, offsetKey, limitKey];
}
