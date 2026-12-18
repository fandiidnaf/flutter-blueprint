import 'package:flutter/widgets.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/buffer/app_log_buffer.dart';
import 'package:flutter_blueprint/navigation/config/app_route_observer.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestRoute extends PageRouteBuilder<void> {
  _TestRoute(String name)
    : super(
        settings: RouteSettings(name: name),
        pageBuilder: (_, _, _) => const SizedBox.shrink(),
      );
}

void main() {
  test(
    'AppRouteObserver tracks push, replace, and pop into AppLogger/ILogBuffer',
    () {
      final buffer = InMemoryLogBuffer();
      final logger = AppLogger(enabled: false, buffer: buffer);
      final observer = AppRouteObserver(logger: logger);

      final home = _TestRoute('home');
      final detail = _TestRoute('example_detail');
      final settings = _TestRoute('settings');

      observer.didPush(home, null);
      expect(buffer.currentRoute, 'home');

      observer.didPush(detail, home);
      expect(buffer.currentRoute, 'example_detail');

      observer.didReplace(newRoute: settings, oldRoute: detail);
      expect(buffer.currentRoute, 'settings');

      observer.didPop(settings, home);
      expect(buffer.currentRoute, 'home');
      expect(buffer.logs.map((e) => e.message), <String>[
        'Push -> home',
        'Push -> example_detail',
        'Replace -> settings',
        'Return -> home',
      ]);
    },
  );
}
