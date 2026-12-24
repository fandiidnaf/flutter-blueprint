import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Restricts `get_it` to DI/composition roots & navigation, `dio` to
/// `lib/core/network/`, and `toastification` to `lib/core/widgets/feedback/`
/// and `lib/app.dart`.
class RestrictedImportsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'restricted_imports',
    'Restricted package import "{0}" is not allowed in this layer.',
    correctionMessage:
        'Use get_it only in DI/navigation/main_*.dart, dio only in '
        'lib/core/network/, and toastification only in '
        'lib/core/widgets/feedback/ or lib/app.dart (use AppToast instead).',
    severity: DiagnosticSeverity.ERROR,
  );

  RestrictedImportsRule()
    : super(
        name: 'restricted_imports',
        description:
            'Restricts get_it to DI/navigation roots, dio to core/network, '
            'and toastification to core/widgets/feedback and app.dart.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (relPath == null) return;

    registry.addImportDirective(this, _Visitor(this, relPath: relPath));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, {required this.relPath});

  final RestrictedImportsRule rule;
  final String relPath;

  static final RegExp _featureDiPattern = RegExp(r'^lib/features/[^/]+/di/');

  bool get _allowsGetIt =>
      relPath.startsWith('lib/di/') ||
      relPath.startsWith('lib/core/di/') ||
      relPath.startsWith('lib/navigation/') ||
      relPath.startsWith('lib/main_') ||
      _featureDiPattern.hasMatch(relPath);

  bool get _allowsDio => relPath.startsWith('lib/core/network/');

  bool get _allowsToastification =>
      relPath.startsWith('lib/core/widgets/feedback/') ||
      relPath == 'lib/app.dart';

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.uri.stringValue;
    if (uri == null) return;

    if (uri.startsWith('package:get_it/') && !_allowsGetIt) {
      rule.reportAtNode(node, arguments: <Object>['package:get_it']);
      return;
    }

    if (uri.startsWith('package:dio/') && !_allowsDio) {
      rule.reportAtNode(node, arguments: <Object>['package:dio']);
      return;
    }

    if (uri.startsWith('package:toastification/') && !_allowsToastification) {
      rule.reportAtNode(node, arguments: <Object>['package:toastification']);
    }
  }
}
