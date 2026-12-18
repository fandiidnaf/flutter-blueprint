import 'package:flutter/foundation.dart';
import 'package:flutter_blueprint/core/config/logging_config.dart';
import 'package:flutter_blueprint/core/logging/log_printer.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogPrinter', () {
    test(
      'prepends ANSI reset before indented lines when useColor is true so logcat keeps JSON indentation',
      () {
        final lines = <String>[];
        final printer = LogPrinter(
          config: const LoggingConfig(
            output: LogOutputSink.console,
            useColor: true,
          ),
          consoleWriter: lines.add,
        );

        printer.printBlock(
          level: AppLogLevel.debug,
          tag: 'HTTP',
          title: '[HTTP REQ] GET https://api.example.com/test',
          sections: const <({String label, String content})>[
            (
              label: 'REQ HEADERS',
              content: '{\n  "Authorization": "Bas***XU="\n}',
            ),
          ],
        );

        final indentedLine = lines.firstWhere(
          (line) => line.contains('"Authorization"'),
        );
        expect(indentedLine, '\x1B[0m  "Authorization": "Bas***XU="');
      },
    );

    test(
      'disables ANSI escapes on TargetPlatform.iOS so Apple syslog never escapes ESC',
      () {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        final lines = <String>[];
        final printer = LogPrinter(
          config: const LoggingConfig(
            output: LogOutputSink.console,
            useColor: true,
          ),
          consoleWriter: lines.add,
        );

        printer.printBlock(
          level: AppLogLevel.debug,
          tag: 'HTTP',
          title: '[HTTP REQ] GET https://api.example.com/items',
          sections: const <({String label, String content})>[
            (
              label: 'REQ HEADERS',
              content: '{\n  "Authorization": "Bas***XU="\n}',
            ),
          ],
        );

        expect(lines.any((line) => line.contains('\x1B[')), isFalse);
        expect(
          lines,
          contains('[HTTP REQ] GET https://api.example.com/items'),
        );
      },
    );
  });
}
