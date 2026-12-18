import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Requires every editable numeric or phone `AppTextFormField` / `TextFormField`
/// inside `lib/features/**` and `lib/navigation/**` to configure both
/// `inputFormatters:` and `validator:` (or `errorText:`).
class NumericInputValidationRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'numeric_input_validation',
    'Numeric and phone text fields must configure inputFormatters and '
        'validation ({0}).',
    correctionMessage:
        'Pass both non-empty inputFormatters: (e.g. '
        'FilteringTextInputFormatter.digitsOnly) and validator: or errorText:.',
    severity: DiagnosticSeverity.ERROR,
  );

  NumericInputValidationRule()
    : super(
        name: 'numeric_input_validation',
        description:
            'Enforces inputFormatters and validator/errorText on numeric and '
            'phone text fields in features and navigation.',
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

  final NumericInputValidationRule rule;

  static const Set<String> _excludedAppConstructors = <String>{'compact'};
  static const Set<String> _numericTypeProperties = <String>{
    'number',
    'phone',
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

    final keyboardTypeArg = findNamedArgument(
      node.argumentList,
      'keyboardType',
    );
    if (keyboardTypeArg == null ||
        !_isNumericKeyboardType(keyboardTypeArg.argumentExpression)) {
      return;
    }

    final formattersArg = findNamedArgument(
      node.argumentList,
      'inputFormatters',
    );
    final hasFormatters =
        formattersArg != null &&
        formattersArg.argumentExpression is! NullLiteral &&
        !(formattersArg.argumentExpression is ListLiteral &&
            (formattersArg.argumentExpression as ListLiteral)
                .elements
                .isEmpty);

    final hasValidation =
        hasNonNullNamedArgument(node.argumentList, 'validator') ||
        hasNonNullNamedArgument(node.argumentList, 'errorText');

    if (hasFormatters && hasValidation) {
      return;
    }

    final reason = switch ((hasFormatters, hasValidation)) {
      (false, false) => 'missing inputFormatters and validator/errorText',
      (false, true) => 'missing inputFormatters',
      (true, false) => 'missing validator or errorText',
      (true, true) => '',
    };

    rule.reportAtNode(node, arguments: <Object>[reason]);
  }

  bool _isNumericKeyboardType(Expression expr) {
    if (expr is PrefixedIdentifier) {
      return expr.prefix.name == 'TextInputType' &&
          _numericTypeProperties.contains(expr.identifier.name);
    }
    if (expr is PropertyAccess) {
      final target = expr.target;
      return target is SimpleIdentifier &&
          target.name == 'TextInputType' &&
          _numericTypeProperties.contains(expr.propertyName.name);
    }
    if (expr is DotShorthandPropertyAccess) {
      return _numericTypeProperties.contains(expr.propertyName.name);
    }
    if (expr is InstanceCreationExpression) {
      return expr.constructorName.type.name.lexeme == 'TextInputType' &&
          expr.constructorName.name?.name == 'numberWithOptions';
    }
    if (expr is MethodInvocation) {
      final target = expr.target;
      return target is SimpleIdentifier &&
          target.name == 'TextInputType' &&
          expr.methodName.name == 'numberWithOptions';
    }
    return false;
  }
}
