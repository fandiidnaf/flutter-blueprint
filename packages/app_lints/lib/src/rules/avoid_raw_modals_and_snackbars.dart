import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Enforces centralized `AppBottomSheet`, `AppDialog`, and `AppToast` usage.
///
/// - Raw Flutter snackbars (`SnackBar`, `ScaffoldMessenger.of/maybeOf`,
///   `showSnackBar`, `hideCurrentSnackBar`) are disallowed EVERYWHERE in
///   `lib/**` (including `lib/core/widgets/` and `lib/core/theme/`).
/// - Raw modals (`showModalBottomSheet`, `showDialog`, `Dialog`, `AlertDialog`,
///   `SimpleDialog`, `BottomSheet`) remain disallowed outside
///   `lib/core/widgets/` and `lib/core/theme/`.
class AvoidRawModalsAndSnackbarsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_raw_modals_and_snackbars',
    'Avoid raw modal or snackbar call ({0}).',
    correctionMessage:
        'Use showAppBottomSheet / showAppSelectionBottomSheet, showAppDialog / '
        'showAppConfirmDialog / showAppInfoDialog, or AppToast.show / '
        'AppToast.showFailure instead.',
    severity: DiagnosticSeverity.ERROR,
  );

  AvoidRawModalsAndSnackbarsRule()
    : super(
        name: 'avoid_raw_modals_and_snackbars',
        description:
            'Disallows raw SnackBar/ScaffoldMessenger everywhere in lib/** and '
            'raw modal triggers/widgets outside lib/core/widgets/ and '
            'lib/core/theme/.',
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

    final allowModals =
        relPath.startsWith('lib/core/widgets/') ||
        relPath.startsWith('lib/core/theme/');

    final visitor = _Visitor(this, allowModals: allowModals);
    registry.addMethodInvocation(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, {required this.allowModals});

  final AvoidRawModalsAndSnackbarsRule rule;
  final bool allowModals;

  static const Set<String> _forbiddenTopLevelFunctions = <String>{
    'showModalBottomSheet',
    'showBottomSheet',
    'showDialog',
    'showAdaptiveDialog',
    'showGeneralDialog',
    'showAboutDialog',
  };

  static const Set<String> _forbiddenModalWidgets = <String>{
    'Dialog',
    'AlertDialog',
    'SimpleDialog',
    'BottomSheet',
  };

  static const Set<String> _forbiddenSnackbarMethods = <String>{
    'showSnackBar',
    'hideCurrentSnackBar',
  };

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final methodName = node.methodName.name;

    if (node.target == null && !node.isCascaded) {
      if (!allowModals && _forbiddenTopLevelFunctions.contains(methodName)) {
        rule.reportAtNode(node, arguments: <Object>['$methodName(...)']);
      }
      return;
    }

    if (_forbiddenSnackbarMethods.contains(methodName)) {
      rule.reportAtNode(node, arguments: <Object>['$methodName(...)']);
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
    if (typeName == 'SnackBar') {
      rule.reportAtNode(node, arguments: <Object>['$typeName(...)']);
      return;
    }
    if (!allowModals && _forbiddenModalWidgets.contains(typeName)) {
      rule.reportAtNode(node, arguments: <Object>['$typeName(...)']);
    }
  }
}
