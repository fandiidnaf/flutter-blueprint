import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Warns when hardcoded animation `Duration(...)` literals or `Curves.*` /
/// `Cubic(...)` expressions are used in `lib/features/**` or `lib/navigation/**`
/// instead of `AppMotion.*` tokens.
class MotionTokensRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'motion_tokens',
    'Avoid hardcoded animation durations or curves in UI code.',
    correctionMessage: 'Use AppMotion.* tokens (or Duration.zero) instead.',
    severity: DiagnosticSeverity.WARNING,
  );

  MotionTokensRule()
    : super(
        name: 'motion_tokens',
        description:
            'Encourages AppMotion.* duration and curve tokens in features and navigation.',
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

    final visitor = _Visitor(this);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addPrefixedIdentifier(this, visitor);
    registry.addPropertyAccess(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final MotionTokensRule rule;

  static const Set<String> _durationParamNames = <String>{
    'duration',
    'reverseDuration',
    'transitionDuration',
    'reverseTransitionDuration',
  };

  static const Set<String> _excludedDurationOwners = <String>{
    'SnackBar',
    'Tooltip',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'Cubic') {
      rule.reportAtNode(node);
      return;
    }

    if (_excludedDurationOwners.contains(typeName)) {
      return;
    }

    for (final arg in node.argumentList.arguments) {
      if (arg is! NamedArgument) continue;
      if (!_durationParamNames.contains(arg.name.lexeme)) continue;

      final expr = arg.argumentExpression;
      if (expr is InstanceCreationExpression &&
          expr.constructorName.type.name.lexeme == 'Duration' &&
          expr.constructorName.name == null) {
        rule.reportAtNode(arg);
      }
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name == 'Curves') {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    if (target is SimpleIdentifier && target.name == 'Curves') {
      rule.reportAtNode(node);
    }
  }
}
