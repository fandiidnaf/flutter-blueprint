import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Requires every editable `AppTextFormField(...)` and `TextFormField(...)`
/// inside `lib/features/**` and `lib/navigation/**` to pass `textInputAction:`
/// explicitly.
class TextFieldInputActionRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'text_field_input_action',
    'Editable text fields must specify textInputAction explicitly.',
    correctionMessage:
        'Pass textInputAction: (e.g. TextInputAction.next, .done, or '
        '.newline) on editable AppTextFormField and TextFormField widgets.',
    severity: DiagnosticSeverity.ERROR,
  );

  TextFieldInputActionRule()
    : super(
        name: 'text_field_input_action',
        description:
            'Enforces explicit textInputAction on editable text fields in '
            'features and navigation.',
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

  final TextFieldInputActionRule rule;

  static const Set<String> _excludedAppConstructors = <String>{
    'search',
    'compact',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!isTargetTextFormField(
      node,
      excludedAppConstructors: _excludedAppConstructors,
    )) {
      return;
    }

    if (isReadOnlyOrTapTriggerField(node.argumentList)) {
      return;
    }

    if (!hasNonNullNamedArgument(node.argumentList, 'textInputAction')) {
      rule.reportAtNode(node);
    }
  }
}
