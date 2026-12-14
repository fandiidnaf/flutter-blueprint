import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Warns when vertical `SingleChildScrollView` wraps a `Column` (directly or
/// through common layout wrappers) and recommends `ListView` instead.
class AvoidSingleChildScrollViewColumnRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_single_child_scroll_view_column',
    'Avoid wrapping Column inside vertical SingleChildScrollView.',
    correctionMessage:
        'Use ListView (or CustomScrollView) instead for lazy layout and cleaner scrolling.',
    severity: DiagnosticSeverity.WARNING,
  );

  AvoidSingleChildScrollViewColumnRule()
    : super(
        name: 'avoid_single_child_scroll_view_column',
        description:
            'Warns on vertical SingleChildScrollView wrapping Column and suggests ListView.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (relativeLibPath(context) == null) return;
    registry.addInstanceCreationExpression(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AvoidSingleChildScrollViewColumnRule rule;

  static const Set<String> _singleChildWrappers = <String>{
    'Padding',
    'Center',
    'Align',
    'SafeArea',
    'ConstrainedBox',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme != 'SingleChildScrollView') {
      return;
    }

    final scrollDir = findNamedArgument(node.argumentList, 'scrollDirection');
    if (scrollDir != null && _isHorizontalAxis(scrollDir.argumentExpression)) {
      return;
    }

    final childArg = findNamedArgument(node.argumentList, 'child');
    if (childArg == null) return;

    if (_containsDirectColumn(childArg.argumentExpression)) {
      rule.reportAtNode(node);
    }
  }

  bool _isHorizontalAxis(Expression expr) {
    if (expr is PrefixedIdentifier) {
      return expr.prefix.name == 'Axis' && expr.identifier.name == 'horizontal';
    }
    if (expr is PropertyAccess) {
      final target = expr.target;
      return target is SimpleIdentifier &&
          target.name == 'Axis' &&
          expr.propertyName.name == 'horizontal';
    }
    if (expr is DotShorthandPropertyAccess) {
      return expr.propertyName.name == 'horizontal';
    }
    return false;
  }

  bool _containsDirectColumn(Expression expr, [int depth = 0]) {
    if (depth > 5) return false;
    if (expr is! InstanceCreationExpression) return false;

    final typeName = expr.constructorName.type.name.lexeme;
    if (typeName == 'Column') return true;
    if (!_singleChildWrappers.contains(typeName)) return false;

    final nestedChild = findNamedArgument(expr.argumentList, 'child');
    if (nestedChild == null) return false;
    return _containsDirectColumn(nestedChild.argumentExpression, depth + 1);
  }
}
