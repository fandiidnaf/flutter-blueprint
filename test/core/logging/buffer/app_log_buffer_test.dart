import 'package:flutter_blueprint/core/logging/buffer/app_log_buffer.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InMemoryLogBuffer', () {
    test('maintains bounded FIFO ring and preserves pinned critical events', () {
      final buffer = InMemoryLogBuffer(
        maxCapacity: 3,
        maxPinnedCapacity: 2,
      );

      buffer.add(
        level: AppLogLevel.error,
        category: AppLogCategory.error,
        tag: 'API',
        message: 'First critical error',
      );
      buffer.add(
        level: AppLogLevel.info,
        category: AppLogCategory.general,
        tag: 'APP',
        message: 'Event 2',
      );
      buffer.add(
        level: AppLogLevel.info,
        category: AppLogCategory.general,
        tag: 'APP',
        message: 'Event 3',
      );
      buffer.add(
        level: AppLogLevel.info,
        category: AppLogCategory.general,
        tag: 'APP',
        message: 'Event 4',
      );

      expect(buffer.logs.map((e) => e.message), <String>[
        'Event 2',
        'Event 3',
        'Event 4',
      ]);
      expect(buffer.pinnedLogs, hasLength(1));
      expect(buffer.pinnedLogs.single.message, 'First critical error');

      final report = buffer.buildDiagnosticReport(
        appLabel: 'flutter-blueprint',
        envLabel: 'dev',
      );
      expect(report, contains('PINNED CRITICAL EVENTS (1 preserved):'));
      expect(report, contains('First critical error'));
      expect(report, contains('RECENT TIMELINE (3 events):'));
    });

    test('truncates oversized details safely', () {
      final buffer = InMemoryLogBuffer(maxDetailsBytes: 32);
      buffer.add(
        level: AppLogLevel.debug,
        category: AppLogCategory.general,
        tag: 'APP',
        message: 'Big payload',
        details: 'A' * 100,
      );

      expect(buffer.logs.single.details, contains('... (truncated)'));
    });
  });
}
