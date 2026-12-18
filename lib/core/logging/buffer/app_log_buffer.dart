import 'dart:collection';
import 'dart:convert';

import 'package:flutter_blueprint/core/logging/buffer/log_redactor.dart';
import 'package:flutter_blueprint/core/logging/models/log_entry.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';

/// Contract for in-memory retention of sanitized user-journey and diagnostic
/// log events (active across both debug and release builds).
abstract interface class ILogBuffer {
  /// Currently active route/screen identifier attached to subsequent entries.
  String? get currentRoute;

  /// Updates the active route/screen identifier.
  void setCurrentRoute(String? route);

  /// Immutable snapshot of recent ring-buffered entries (oldest -> newest).
  List<AppLogEntry> get logs;

  /// Immutable snapshot of critical error/HTTP entries retained even when the
  /// main ring buffer rolls over.
  List<AppLogEntry> get pinnedLogs;

  /// Records a new entry into the buffer (applying redaction & size bounds).
  void add({
    required AppLogLevel level,
    required AppLogCategory category,
    required String tag,
    required String message,
    String? route,
    Object? details,
    bool isErrorEvent = false,
  });

  /// Formats buffered events into a plain-text report for export/upload.
  String buildDiagnosticReport({
    String? appLabel,
    String? envLabel,
    Map<String, String>? contextMetadata,
  });

  /// Clears all buffered and pinned entries.
  void clear();
}

/// Bounded in-memory ring buffer with pinned critical-event preservation.
class InMemoryLogBuffer implements ILogBuffer {
  InMemoryLogBuffer({
    this.maxCapacity = defaultMaxCapacity,
    this.maxPinnedCapacity = defaultMaxPinnedCapacity,
    this.maxDetailsBytes = defaultMaxDetailsBytes,
  });

  static const int defaultMaxCapacity = 1000;
  static const int defaultMaxPinnedCapacity = 100;
  static const int defaultMaxDetailsBytes = 2048;

  final int maxCapacity;
  final int maxPinnedCapacity;
  final int maxDetailsBytes;

  final ListQueue<AppLogEntry> _ring = ListQueue<AppLogEntry>();
  final ListQueue<AppLogEntry> _pinned = ListQueue<AppLogEntry>();

  String? _currentRoute;

  @override
  String? get currentRoute => _currentRoute;

  @override
  void setCurrentRoute(String? route) {
    final normalized = route?.trim();
    if (normalized == null || normalized.isEmpty) return;
    _currentRoute = normalized;
  }

  @override
  List<AppLogEntry> get logs => List<AppLogEntry>.unmodifiable(_ring);

  @override
  List<AppLogEntry> get pinnedLogs => List<AppLogEntry>.unmodifiable(_pinned);

  @override
  void add({
    required AppLogLevel level,
    required AppLogCategory category,
    required String tag,
    required String message,
    String? route,
    Object? details,
    bool isErrorEvent = false,
  }) {
    final sanitizedDetails = _sanitizeDetails(details);
    final entry = AppLogEntry(
      timestamp: DateTime.now(),
      level: level,
      category: category,
      tag: tag,
      route: route ?? _currentRoute,
      message: LogRedactor.redactJsonString(message),
      details: sanitizedDetails,
      isErrorEvent: isErrorEvent,
    );

    if (maxCapacity > 0) {
      while (_ring.length >= maxCapacity) {
        _ring.removeFirst();
      }
      _ring.addLast(entry);
    }

    if (_isCriticalEntry(entry) && maxPinnedCapacity > 0) {
      while (_pinned.length >= maxPinnedCapacity) {
        _pinned.removeFirst();
      }
      _pinned.addLast(entry);
    }
  }

  @override
  String buildDiagnosticReport({
    String? appLabel,
    String? envLabel,
    Map<String, String>? contextMetadata,
  }) {
    final sb = StringBuffer()
      ..writeln('===================================================')
      ..writeln('APPLICATION DIAGNOSTIC LOG REPORT')
      ..writeln('===================================================');
    if (appLabel != null && appLabel.isNotEmpty) {
      sb.writeln('App         : $appLabel');
    }
    if (envLabel != null && envLabel.isNotEmpty) {
      sb.writeln('Environment : $envLabel');
    }
    if (_currentRoute != null) {
      sb.writeln('Last Route  : $_currentRoute');
    }
    sb.writeln('Report Time : ${DateTime.now().toIso8601String()}');
    if (contextMetadata != null && contextMetadata.isNotEmpty) {
      sb.writeln('---------------------------------------------------');
      for (final entry in contextMetadata.entries) {
        sb.writeln('${entry.key}: ${entry.value}');
      }
    }

    final currentRingSet = _ring.toSet();
    final overflowPinned = _pinned
        .where((entry) => !currentRingSet.contains(entry))
        .toList(growable: false);

    if (overflowPinned.isNotEmpty) {
      sb
        ..writeln('===================================================')
        ..writeln(
          'PINNED CRITICAL EVENTS (${overflowPinned.length} preserved):',
        );
      for (final entry in overflowPinned) {
        sb.writeln(entry.formatPlain());
      }
    }

    sb
      ..writeln('===================================================')
      ..writeln('RECENT TIMELINE (${_ring.length} events):');
    for (final entry in _ring) {
      sb.writeln(entry.formatPlain());
    }
    sb.writeln('===================================================');
    return sb.toString();
  }

  @override
  void clear() {
    _ring.clear();
    _pinned.clear();
    _currentRoute = null;
  }

  bool _isCriticalEntry(AppLogEntry entry) {
    if (entry.isErrorEvent ||
        entry.level.severity >= AppLogLevel.error.severity) {
      return true;
    }
    if (entry.category == AppLogCategory.httpResp) {
      return true;
    }
    return false;
  }

  String? _sanitizeDetails(Object? details) {
    if (details == null) return null;
    try {
      final redacted = LogRedactor.redactValue(details);
      final encoded = (redacted is Map || redacted is List)
          ? jsonEncode(redacted)
          : redacted.toString();
      if (encoded.trim().isEmpty) return null;
      return _truncateUtf8(encoded, maxDetailsBytes);
    } catch (_) {
      return _truncateUtf8(details.toString(), maxDetailsBytes);
    }
  }

  static String _truncateUtf8(String input, int maxBytes) {
    if (maxBytes <= 0) return input;
    final bytes = utf8.encode(input);
    if (bytes.length <= maxBytes) return input;
    final sliced = bytes.sublist(0, maxBytes);
    return '${utf8.decode(sliced, allowMalformed: true)}... (truncated)';
  }
}
