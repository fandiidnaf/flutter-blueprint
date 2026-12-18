import 'package:flutter_blueprint/core/config/logging_config.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/buffer/app_log_buffer.dart';
import 'package:flutter_blueprint/core/logging/log_printer.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';
import 'package:flutter_blueprint/core/logging/observers/app_user_action_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLogger & AppUserActionTracker', () {
    tearDown(AppUserActionTracker.unbind);

    test(
      'writes to buffer even when enabled is false (release mode) without printing',
      () {
        final buffer = InMemoryLogBuffer();
        final printedLines = <String>[];
        final logger = AppLogger(
          enabled: false,
          config: const LoggingConfig(
            output: LogOutputSink.console,
            useColor: false,
          ),
          buffer: buffer,
          printer: LogPrinter(
            config: const LoggingConfig(
              output: LogOutputSink.console,
              useColor: false,
            ),
            consoleWriter: printedLines.add,
          ),
        );

        logger.nav('/example', action: 'SwitchTab');
        logger.action('Tap "Save"', details: <String, Object?>{'pin': '1234'});
        logger.info('Silent info log');

        expect(printedLines, isEmpty);
        expect(buffer.currentRoute, '/example');
        expect(buffer.logs, hasLength(3));
        expect(buffer.logs[0].category, AppLogCategory.nav);
        expect(buffer.logs[1].details, '{"pin":"***"}');
      },
    );

    test(
      'prints line-by-line to console writer when enabled is true and chunks long lines',
      () {
        final buffer = InMemoryLogBuffer();
        final printedLines = <String>[];
        const config = LoggingConfig(
          output: LogOutputSink.console,
          useColor: false,
        );
        final logger = AppLogger(
          enabled: true,
          config: config,
          buffer: buffer,
          printer: LogPrinter(config: config, consoleWriter: printedLines.add),
        );

        final longDetail = 'x' * 900;
        logger.debug('Hello CLI', tag: 'TEST', details: longDetail);

        expect(printedLines.first, '[APP] [TEST] Hello CLI');
        expect(printedLines.length, greaterThanOrEqualTo(3));
      },
    );

    test(
      'AppUserActionTracker records taps when bound and is no-op when unbound',
      () {
        final buffer = InMemoryLogBuffer();
        final logger = AppLogger(enabled: false, buffer: buffer);

        AppUserActionTracker.trackTap('Ignored');
        expect(buffer.logs, isEmpty);

        AppUserActionTracker.bind(logger);
        logger.setCurrentRoute('/settings');
        AppUserActionTracker.trackTap('Logout', source: 'AppButton');

        expect(buffer.logs, hasLength(1));
        expect(buffer.logs.single.message, 'Tap "Logout" (AppButton)');
        expect(buffer.logs.single.route, '/settings');
      },
    );
  });
}
