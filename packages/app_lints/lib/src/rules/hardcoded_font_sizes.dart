import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Blocks `TextStyle(fontSize: ...)` and `.copyWith(fontSize: ...)` in UI layers.
class HardcodedFontSizesRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'hardcoded_font_sizes',
    'Avoid hardcoding fontSize in UI code.',
    correctionMessage:
        'Use context.textTheme.* roles and adjust weight/color via TextStyleExt.',
    severity: DiagnosticSeverity.ERROR,
  );

  HardcodedFontSizesRule()
    : super(
        name: 'hardcoded_font_sizes',
        description:
            'Blocks TextStyle(fontSize: ...) and copyWith(fontSize: ...) in features and navigation.',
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
    registry.addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final HardcodedFontSizesRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme != 'TextStyle') return;
    final arg = findNamedArgument(node.argumentList, 'fontSize');
    if (arg != null) {
      rule.reportAtNode(arg);
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name != 'copyWith') return;
    final arg = findNamedArgument(node.argumentList, 'fontSize');
    if (arg == null) return;

    final targetType = node.realTarget?.staticType?.getDisplayString();
    if (targetType == null || targetType.startsWith('TextStyle')) {
      rule.reportAtNode(arg);
    }
  }
}
