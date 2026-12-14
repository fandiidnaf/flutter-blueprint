import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Blocks non-zero raw numeric radius literals in `BorderRadius.circular(...)`
/// and `Radius.circular(...)` inside UI layers.
class RadiusTokensRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'radius_tokens',
    'Avoid raw numeric radius literals in UI code.',
    correctionMessage: 'Use AppRadius.* tokens instead.',
    severity: DiagnosticSeverity.ERROR,
  );

  RadiusTokensRule()
    : super(
        name: 'radius_tokens',
        description:
            'Enforces AppRadius.* tokens in BorderRadius.circular and Radius.circular.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (!isUiScopedPath(relPath)) return;

    registry.addInstanceCreationExpression(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final RadiusTokensRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    final ctorName = node.constructorName.name?.name;
    if ((typeName == 'BorderRadius' || typeName == 'Radius') &&
        ctorName == 'circular') {
      final firstArg = node.argumentList.arguments.firstOrNull;
      if (firstArg != null &&
          isNonZeroNumericLiteral(firstArg.argumentExpression)) {
        rule.reportAtNode(node);
      }
    }
  }
}
