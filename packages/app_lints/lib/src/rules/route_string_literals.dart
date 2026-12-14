import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Flags inline route string literals in `go_router` navigation calls
/// (`context.go('/...')`, `context.push('/...')`, `context.goNamed('...')`, etc.).
class RouteStringLiteralsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'route_string_literals',
    'Avoid raw route string literals in navigation calls.',
    correctionMessage:
        'Use <Feature>Routes.* / AppRoute with context.goRoute or context.pushRoute.',
    severity: DiagnosticSeverity.WARNING,
  );

  RouteStringLiteralsRule()
    : super(
        name: 'route_string_literals',
        description:
            'Encourages typed <Feature>Routes / AppRoute helpers over inline route strings.',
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

    registry.addMethodInvocation(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final RouteStringLiteralsRule rule;

  static const Set<String> _routerMethods = <String>{
    'go',
    'push',
    'goNamed',
    'pushNamed',
    'pushReplacement',
    'pushReplacementNamed',
    'replace',
    'replaceNamed',
  };

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (!_routerMethods.contains(node.methodName.name)) return;

    final firstArg = node.argumentList.arguments.firstOrNull;
    if (firstArg == null || firstArg.argumentExpression is! StringLiteral) {
      return;
    }

    final target = node.realTarget;
    final targetType = target?.staticType?.getDisplayString();
    final isRouterCall =
        (targetType != null &&
            (targetType.startsWith('BuildContext') ||
                targetType.startsWith('GoRouter'))) ||
        (target is SimpleIdentifier && target.name == 'context');

    if (isRouterCall) {
      rule.reportAtNode(firstArg);
    }
  }
}
