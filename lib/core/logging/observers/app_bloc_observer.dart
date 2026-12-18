import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/logging/buffer/log_redactor.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';
import 'package:flutter_blueprint/core/logging/models/log_level.dart';

/// Global [BlocObserver] recording Bloc events, named-field multi-line state
/// diffs (`old -> new`), and errors into [AppLogger] (`ILogBuffer`).
class AppBlocObserver extends BlocObserver {
  AppBlocObserver({required this.logger});

  final AppLogger logger;

  static const int _inlineCollectionMaxItems = 2;
  static const int _inlineCollectionMaxChars = 60;
  static const int _maxStringLength = 60;
  static const int _maxErrorMessageLength = 140;

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (event == null) return;
    logger.bloc(
      '${bloc.runtimeType} <- ${formatEvent(event)}',
      tag: 'BLOC',
      level: AppLogLevel.debug,
    );
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    final current = change.currentState;
    final next = change.nextState;

    if (current is LogFieldsConvertible && next is LogFieldsConvertible) {
      final diffBlock = formatTransitionDiff(current, next);
      if (diffBlock.isEmpty) return;
      logger.bloc(
        '${bloc.runtimeType} (${next.runtimeType})',
        tag: 'BLOC',
        level: AppLogLevel.verbose,
        details: diffBlock,
      );
      return;
    }

    final currentSummary = formatState(current);
    final nextSummary = formatState(next);
    if (currentSummary == nextSummary) return;

    logger.bloc(
      '${bloc.runtimeType}: $currentSummary -> $nextSummary',
      tag: 'BLOC',
      level: AppLogLevel.verbose,
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    logger.error(
      'Unhandled error in ${bloc.runtimeType}',
      tag: 'BLOC',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }

  /// Formats a Bloc [event] with named fields when it implements
  /// [LogFieldsConvertible].
  static String formatEvent(Object event) {
    if (event is LogFieldsConvertible) {
      final fields = event.toLogFields();
      if (fields.isEmpty) return '${event.runtimeType}';
      final formatted = fields.entries
          .map((e) => '${e.key}: ${_formatFieldValue(e.key, e.value)}')
          .join(', ');
      return '${event.runtimeType}($formatted)';
    }
    return '${event.runtimeType}';
  }

  /// Formats a multi-line named-field diff between [previous] and [next],
  /// rendering unchanged fields once and changed fields as `old -> new`.
  static String formatTransitionDiff(
    LogFieldsConvertible previous,
    LogFieldsConvertible next,
  ) {
    final prevFields = previous.toLogFields();
    final nextFields = next.toLogFields();
    final keys = <String>{...prevFields.keys, ...nextFields.keys};
    final lines = <String>[];

    for (final key in keys) {
      final prevFormatted = _formatFieldValue(key, prevFields[key]);
      final nextFormatted = _formatFieldValue(key, nextFields[key]);
      if (prevFormatted == nextFormatted) {
        lines.add('  $key: $nextFormatted');
      } else {
        lines.add('  $key: $prevFormatted -> $nextFormatted');
      }
    }
    return lines.join('\n');
  }

  /// Formats any [state] cleanly, showing named fields when implementing
  /// [LogFieldsConvertible] and collapsing long lists to `[...x(N)]`.
  static String formatState(Object? state) {
    if (state == null) return 'null';
    if (state is LogFieldsConvertible) {
      return _formatConvertible(state, multiLine: true);
    }
    if (state is Equatable) {
      return _formatEquatable(state);
    }
    return state.toString();
  }

  static String _formatConvertible(
    LogFieldsConvertible value, {
    bool multiLine = false,
  }) {
    final fields = value.toLogFields();
    if (fields.isEmpty) return '${value.runtimeType}()';
    if (multiLine) {
      final lines = fields.entries
          .map((e) => '  ${e.key}: ${_formatFieldValue(e.key, e.value)}')
          .join('\n');
      return '${value.runtimeType}:\n$lines';
    }
    final inline = fields.entries
        .map((e) => '${e.key}: ${_formatFieldValue(e.key, e.value)}')
        .join(', ');
    return '${value.runtimeType}($inline)';
  }

  static String _formatEquatable(Equatable value) {
    if (value.stringify == true) {
      return value.toString();
    }
    final formattedProps = value.props
        .map<String>((prop) => _formatValue(prop))
        .join(', ');
    return '${value.runtimeType}($formattedProps)';
  }

  static String _formatFieldValue(String key, Object? value) {
    final lowerKey = key.toLowerCase();
    if (LogRedactor.defaultBodyKeys.contains(lowerKey)) {
      if (value == null) return 'null';
      final masked = LogRedactor.maskValue(value);
      return masked.isEmpty ? "''" : masked;
    }
    final stringLimit = lowerKey == 'message' || lowerKey == 'debugdetail'
        ? _maxErrorMessageLength
        : _maxStringLength;
    return _formatValue(value, maxStringLength: stringLimit);
  }

  static String _formatValue(
    Object? value, {
    int maxStringLength = _maxStringLength,
  }) {
    if (value == null) return 'null';
    if (value is Enum) return value.name;
    if (value is String) {
      if (value.length <= maxStringLength) return value;
      return '${value.substring(0, maxStringLength)}...';
    }
    if (value is List<dynamic>) {
      if (value.isEmpty) return '[]';
      if (value.length <= _inlineCollectionMaxItems) {
        final inline =
            '[${value.map<String>((e) => _formatValue(e, maxStringLength: maxStringLength)).join(', ')}]';
        if (inline.length <= _inlineCollectionMaxChars) {
          return inline;
        }
      }
      return '[...x(${value.length})]';
    }
    if (value is Set<dynamic>) {
      if (value.isEmpty) return '{}';
      if (value.length <= _inlineCollectionMaxItems) {
        final inline =
            '{${value.map<String>((e) => _formatValue(e, maxStringLength: maxStringLength)).join(', ')}}';
        if (inline.length <= _inlineCollectionMaxChars) {
          return inline;
        }
      }
      return '{...x(${value.length})}';
    }
    if (value is Map<dynamic, dynamic>) {
      if (value.isEmpty) return '{}';
      if (value.length <= _inlineCollectionMaxItems) {
        final inline =
            '{${value.entries.map((e) => '${e.key}: ${_formatValue(e.value, maxStringLength: maxStringLength)}').join(', ')}}';
        if (inline.length <= _inlineCollectionMaxChars) {
          return inline;
        }
      }
      return '{...x(${value.length})}';
    }
    if (value is LogFieldsConvertible) {
      return _formatConvertible(value);
    }
    if (value is Equatable) {
      return _formatEquatable(value);
    }
    return value.toString();
  }
}
