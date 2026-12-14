import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Warns when `Text(...)` in `lib/features/**` or `lib/navigation/**` sets
/// `maxLines` or truncating `overflow` without wrapping it in
/// `AppOverflowTooltip` (or `Tooltip` / `FittedBox`).
class OverflowTooltipTextRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'overflow_tooltip_text',
    'Text with maxLines or overflow should be wrapped in AppOverflowTooltip.',
    correctionMessage:
        'Wrap Text(...) with AppOverflowTooltip so users can view the full text on hover or long-press.',
    severity: DiagnosticSeverity.WARNING,
  );

  OverflowTooltipTextRule()
    : super(
        name: 'overflow_tooltip_text',
        description:
            'Encourages wrapping truncated Text widgets with AppOverflowTooltip.',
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

  final OverflowTooltipTextRule rule;

  static const Set<String> _exemptWrappers = <String>{
    'AppOverflowTooltip',
    'Tooltip',
    'FittedBox',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme != 'Text') {
      return;
    }

    final maxLinesArg = findNamedArgument(node.argumentList, 'maxLines');
    final hasNonNullMaxLines =
        maxLinesArg != null && maxLinesArg.argumentExpression is! NullLiteral;

    final overflowArg = findNamedArgument(node.argumentList, 'overflow');
    final hasTruncatingOverflow =
        overflowArg != null &&
        !_isNonTruncatingOverflow(overflowArg.argumentExpression);

    if (!hasNonNullMaxLines && !hasTruncatingOverflow) {
      return;
    }

    if (_hasExemptAncestor(node)) {
      return;
    }

    rule.reportAtNode(node);
  }

  bool _isNonTruncatingOverflow(Expression expr) {
    if (expr is NullLiteral) return true;
    if (expr is PrefixedIdentifier) {
      return expr.prefix.name == 'TextOverflow' &&
          expr.identifier.name == 'visible';
    }
    if (expr is PropertyAccess) {
      final target = expr.target;
      return target is SimpleIdentifier &&
          target.name == 'TextOverflow' &&
          expr.propertyName.name == 'visible';
    }
    if (expr is DotShorthandPropertyAccess) {
      return expr.propertyName.name == 'visible';
    }
    return false;
  }

  bool _hasExemptAncestor(AstNode node) {
    AstNode? current = node.parent;
    while (current != null) {
      if (current is FunctionBody) {
        return false;
      }
      if (current is InstanceCreationExpression) {
        final wrapperName = current.constructorName.type.name.lexeme;
        if (_exemptWrappers.contains(wrapperName)) {
          return true;
        }
      }
      current = current.parent;
    }
    return false;
  }
}
