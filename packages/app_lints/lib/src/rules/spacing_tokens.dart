import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Blocks non-zero raw numeric spacing values in `EdgeInsets.*` and childless
/// `SizedBox(width: ..., height: ...)` inside UI layers.
class SpacingTokensRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'spacing_tokens',
    'Avoid raw numeric spacing literals in UI code.',
    correctionMessage:
        'Use AppSpacing.space* tokens (or 0 / AppSpacing.space0) instead.',
    severity: DiagnosticSeverity.ERROR,
  );

  SpacingTokensRule()
    : super(
        name: 'spacing_tokens',
        description:
            'Enforces AppSpacing.space* tokens in EdgeInsets and spacer SizedBox.',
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

  final SpacingTokensRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'EdgeInsets' || typeName == 'EdgeInsetsDirectional') {
      for (final arg in node.argumentList.arguments) {
        if (isNonZeroNumericLiteral(arg.argumentExpression)) {
          rule.reportAtNode(arg);
        }
      }
      return;
    }

    if (typeName == 'SizedBox') {
      final hasChild = findNamedArgument(node.argumentList, 'child') != null;
      if (hasChild) return;

      for (final dim in const <String>['width', 'height']) {
        final arg = findNamedArgument(node.argumentList, dim);
        if (arg != null && isNonZeroNumericLiteral(arg.argumentExpression)) {
          rule.reportAtNode(arg);
        }
      }
    }
  }
}
