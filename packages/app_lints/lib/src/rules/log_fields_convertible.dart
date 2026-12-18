import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Enforces that every `Equatable` domain entity and Bloc/Cubit state/event
/// under `lib/features/**` implements `LogFieldsConvertible` so `AppBlocObserver`
/// can log named fields cleanly without tuple truncation.
class LogFieldsConvertibleRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'log_fields_convertible',
    'Equatable class "{0}" must implement LogFieldsConvertible.',
    correctionMessage:
        'Implement LogFieldsConvertible (toLogFields()) from package:flutter_blueprint/core/logging/models/log_fields_convertible.dart.',
    severity: DiagnosticSeverity.ERROR,
  );

  LogFieldsConvertibleRule()
    : super(
        name: 'log_fields_convertible',
        description:
            'Requires Equatable entities, states, and events under lib/features/ to implement LogFieldsConvertible.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (!_isTargetPath(relPath)) return;

    registry.addClassDeclaration(this, _Visitor(this));
  }

  static bool _isTargetPath(String? relPath) {
    if (relPath == null || !relPath.startsWith('lib/features/')) return false;
    final isDomainEntity = relPath.contains('/domain/entity/');
    final isBlocStateOrEvent =
        (relPath.contains('/presentation/bloc/') ||
            relPath.contains('/presentation/cubit/')) &&
        (relPath.endsWith('_state.dart') || relPath.endsWith('_event.dart'));
    return isDomainEntity || isBlocStateOrEvent;
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final LogFieldsConvertibleRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    if (className.startsWith('_')) return;

    final element = node.declaredFragment?.element;
    final extendsEquatableAst =
        node.extendsClause?.superclass.name.lexeme == 'Equatable';
    final supertypes = element?.allSupertypes;
    final isEquatable =
        extendsEquatableAst ||
        (supertypes != null &&
            supertypes.any((t) => t.element.name == 'Equatable'));

    if (!isEquatable) return;

    final implementsDirectlyAst =
        node.implementsClause?.interfaces.any(
          (i) => i.name.lexeme == 'LogFieldsConvertible',
        ) ??
        false;
    final implementsViaType =
        supertypes != null &&
        supertypes.any((t) => t.element.name == 'LogFieldsConvertible');

    if (!implementsDirectlyAst && !implementsViaType) {
      rule.reportAtToken(
        node.namePart.typeName,
        arguments: <Object>[className],
      );
    }
  }
}
