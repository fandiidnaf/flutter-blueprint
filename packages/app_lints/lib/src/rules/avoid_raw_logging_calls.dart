import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Blocks raw `print(...)`, `debugPrint(...)`, and `dart:developer` `log(...)`
/// outside `lib/core/logging/` so all logs flow through `AppLogger` and
/// `ILogBuffer`.
class AvoidRawLoggingCallsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_raw_logging_calls',
    'Avoid raw logging calls ({0}) outside lib/core/logging/.',
    correctionMessage:
        'Inject and call AppLogger (from package:flutter_blueprint/core/logging/app_logger.dart) instead.',
    severity: DiagnosticSeverity.ERROR,
  );

  AvoidRawLoggingCallsRule()
    : super(
        name: 'avoid_raw_logging_calls',
        description:
            'Enforces centralized AppLogger usage by blocking print, debugPrint, and dart:developer outside lib/core/logging/.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (relPath == null || relPath.startsWith('lib/core/logging/')) return;

    final visitor = _Visitor(this);
    registry.addImportDirective(this, visitor);
    registry.addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AvoidRawLoggingCallsRule rule;

  static const Set<String> _forbiddenFunctions = <String>{
    'print',
    'debugPrint',
    'debugPrintSynchronously',
    'debugPrintThrottled',
  };

  @override
  void visitImportDirective(ImportDirective node) {
    if (node.uri.stringValue == 'dart:developer') {
      rule.reportAtNode(node, arguments: <Object>['dart:developer']);
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target != null) return;
    final name = node.methodName.name;
    if (_forbiddenFunctions.contains(name)) {
      rule.reportAtNode(node, arguments: <Object>['$name(...)']);
    }
  }
}
