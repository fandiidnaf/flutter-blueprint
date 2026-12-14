import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Flags hardcoded user-facing string literals in `Text(...)` and
/// `InputDecoration(labelText/hintText)` inside `lib/features/**` & `lib/navigation/**`.
class HardcodedUiStringsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'hardcoded_ui_strings',
    'Avoid hardcoded user-facing strings in UI widgets.',
    correctionMessage:
        'Move copy to lib/l10n/*.arb and read it via context.l10n.*.',
    severity: DiagnosticSeverity.WARNING,
  );

  HardcodedUiStringsRule()
    : super(
        name: 'hardcoded_ui_strings',
        description:
            'Encourages context.l10n.* over inline string literals in UI widgets.',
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

  final HardcodedUiStringsRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'Text' && node.constructorName.name == null) {
      final firstArg = node.argumentList.arguments.firstOrNull;
      if (firstArg != null &&
          firstArg is! NamedArgument &&
          containsUiLetters(firstArg.argumentExpression)) {
        rule.reportAtNode(firstArg);
      }
      return;
    }

    if (typeName == 'InputDecoration') {
      for (final param in const <String>['labelText', 'hintText']) {
        final arg = findNamedArgument(node.argumentList, param);
        if (arg != null && containsUiLetters(arg.argumentExpression)) {
          rule.reportAtNode(arg);
        }
      }
    }
  }
}
