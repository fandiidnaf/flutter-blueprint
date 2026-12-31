import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Enforces centralized `ApiEnvelope` usage inside remote datasources and
/// `lib/core/network/` (excluding `api_envelope.dart` itself).
///
/// Flags:
/// 1. Duplicated private envelope helpers (`_unwrap`, `_unwrapObject`,
///    `_unwrapData`, `_asMap`).
/// 2. Direct string-index access `['data']` on response maps outside
///    `ApiEnvelope`.
class PreferApiEnvelopeRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'prefer_api_envelope',
    'Use ApiEnvelope instead of manually unwrapping response data.',
    correctionMessage:
        'Call ApiEnvelope.unwrap, ApiEnvelope.unwrapMap, or ApiEnvelope.asMap from lib/core/network/api_envelope.dart.',
    severity: DiagnosticSeverity.ERROR,
  );

  PreferApiEnvelopeRule()
    : super(
        name: 'prefer_api_envelope',
        description:
            'Requires datasources and core network helpers to use ApiEnvelope instead of manual data unwrapping.',
      );

  static const Set<String> _forbiddenHelpers = <String>{
    '_unwrap',
    '_unwrapObject',
    '_unwrapData',
    '_asMap',
  };

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (relPath == null || relPath == 'lib/core/network/api_envelope.dart') {
      return;
    }

    final isDatasource =
        relPath.startsWith('lib/features/') &&
        relPath.contains('/data/datasource/');
    final isCoreNetwork = relPath.startsWith('lib/core/network/');
    if (!isDatasource && !isCoreNetwork) return;

    final visitor = _Visitor(this);
    registry.addMethodDeclaration(this, visitor);
    registry.addFunctionDeclaration(this, visitor);
    registry.addIndexExpression(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final PreferApiEnvelopeRule rule;

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (PreferApiEnvelopeRule._forbiddenHelpers.contains(node.name.lexeme)) {
      rule.reportAtToken(node.name);
    }
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (PreferApiEnvelopeRule._forbiddenHelpers.contains(node.name.lexeme)) {
      rule.reportAtToken(node.name);
    }
  }

  @override
  void visitIndexExpression(IndexExpression node) {
    final index = node.index;
    if (index is SimpleStringLiteral && index.value == 'data') {
      rule.reportAtNode(node);
    }
  }
}
