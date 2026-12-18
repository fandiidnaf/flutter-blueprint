import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Enforces centralized `AppBottomSheet`, `AppDialog`, and `AppSnackBar` usage
/// by blocking raw modal/snackbar triggers and widget constructions outside
/// `lib/core/widgets/` and `lib/core/theme/`.
class AvoidRawModalsAndSnackbarsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_raw_modals_and_snackbars',
    'Avoid raw modal or snackbar call ({0}) outside lib/core/widgets/.',
    correctionMessage:
        'Use showAppBottomSheet / showAppSelectionBottomSheet, showAppDialog / '
        'showAppConfirmDialog / showAppInfoDialog, or AppSnackBar.show / '
        'AppSnackBar.showFailure instead.',
    severity: DiagnosticSeverity.ERROR,
  );

  AvoidRawModalsAndSnackbarsRule()
    : super(
        name: 'avoid_raw_modals_and_snackbars',
        description:
            'Disallows raw showModalBottomSheet, showDialog, ScaffoldMessenger, '
            'SnackBar, AlertDialog, SimpleDialog, Dialog, and BottomSheet '
            'outside lib/core/widgets/ and lib/core/theme/.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (relPath == null ||
        relPath.startsWith('lib/core/widgets/') ||
        relPath.startsWith('lib/core/theme/')) {
      return;
    }

    final visitor = _Visitor(this);
    registry.addMethodInvocation(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AvoidRawModalsAndSnackbarsRule rule;

  static const Set<String> _forbiddenTopLevelFunctions = <String>{
    'showModalBottomSheet',
    'showBottomSheet',
    'showDialog',
    'showAdaptiveDialog',
    'showGeneralDialog',
    'showAboutDialog',
  };

  static const Set<String> _forbiddenWidgets = <String>{
    'Dialog',
    'AlertDialog',
    'SimpleDialog',
    'BottomSheet',
    'SnackBar',
  };

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final methodName = node.methodName.name;

    if (node.target == null && !node.isCascaded) {
      if (_forbiddenTopLevelFunctions.contains(methodName)) {
        rule.reportAtNode(node, arguments: <Object>['$methodName(...)']);
      }
      return;
    }

    if (methodName == 'showSnackBar') {
      rule.reportAtNode(node, arguments: <Object>['showSnackBar(...)']);
      return;
    }

    final target = node.target;
    if (target is SimpleIdentifier &&
        target.name == 'ScaffoldMessenger' &&
        (methodName == 'of' || methodName == 'maybeOf')) {
      rule.reportAtNode(
        node,
        arguments: <Object>['ScaffoldMessenger.$methodName(...)'],
      );
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (_forbiddenWidgets.contains(typeName)) {
      rule.reportAtNode(node, arguments: <Object>['$typeName(...)']);
    }
  }
}
