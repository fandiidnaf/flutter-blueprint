import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';

/// Immutable structured log entry stored in `ILogBuffer`.
class AppLogEntry extends Equatable {
  const AppLogEntry({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.tag,
    required this.message,
    this.route,
    this.details,
    this.isErrorEvent = false,
  });

  final DateTime timestamp;
  final AppLogLevel level;
  final AppLogCategory category;
  final String tag;
  final String message;
  final String? route;
  final String? details;
  final bool isErrorEvent;

  String formatPlain() {
    final hh = timestamp.hour.toString().padLeft(2, '0');
    final mm = timestamp.minute.toString().padLeft(2, '0');
    final ss = timestamp.second.toString().padLeft(2, '0');
    final ms = timestamp.millisecond.toString().padLeft(3, '0');
    final routePart = route != null && route!.isNotEmpty ? ' @$route' : '';
    final tagPart = tag.toUpperCase() == category.label.toUpperCase()
        ? ''
        : ' [$tag]';
    final buffer = StringBuffer(
      '[$hh:$mm:$ss.$ms] [${category.label}]$tagPart$routePart $message',
    );
    if (details != null && details!.trim().isNotEmpty) {
      buffer.writeln();
      buffer.write(details);
    }
    return buffer.toString();
  }

  @override
  List<Object?> get props => <Object?>[
    timestamp,
    level,
    category,
    tag,
    message,
    route,
    details,
    isErrorEvent,
  ];
}
