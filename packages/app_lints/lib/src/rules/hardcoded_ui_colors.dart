import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Blocks hardcoded `Color(...)`, `Colors.*` (except `Colors.transparent`),
/// and `CupertinoColors.*` inside `lib/features/**` and `lib/navigation/**`.
class HardcodedUiColorsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'hardcoded_ui_colors',
    'Avoid hardcoded colors in UI code.',
    correctionMessage:
        'Use context.colorScheme.* or context.extendedColors.* instead.',
    severity: DiagnosticSeverity.ERROR,
  );

  HardcodedUiColorsRule()
    : super(
        name: 'hardcoded_ui_colors',
        description:
            'Disallows Color(...), Colors.*, and CupertinoColors.* in features and navigation.',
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

  final HardcodedUiColorsRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'Color') {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    final prefix = node.prefix.name;
    final prop = node.identifier.name;
    if ((prefix == 'Colors' && prop != 'transparent') ||
        prefix == 'CupertinoColors') {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    if (target is SimpleIdentifier) {
      final prefix = target.name;
      final prop = node.propertyName.name;
      if ((prefix == 'Colors' && prop != 'transparent') ||
          prefix == 'CupertinoColors') {
        rule.reportAtNode(node);
      }
    }
  }
}
