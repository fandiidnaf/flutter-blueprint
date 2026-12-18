import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Blocks:
/// 1. `ListView` having a single `Column` child (directly or through
///    single-child layout wrappers / local variables),
/// 2. Width/alignment wrappers (`Center`, `Align`, width-constraining
///    `ConstrainedBox`) placed outside `ListView`, and
/// 3. `Column` inside `SliverFillRemaining(hasScrollBody: false)` without
///    `mainAxisSize: MainAxisSize.min` (which stretches cards vertically).
///
/// Recommends flattening children directly inside `ListView` (or
/// `CustomScrollView` + `Sliver*`) with `LayoutBuilder` and
/// `AppBreakpoints.readableHorizontalPadding` for centering.
class AvoidNestedScrollColumnOrWidthWrapperRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_nested_scroll_column_or_width_wrapper',
    '{0}',
    correctionMessage:
        'Flatten children directly in ListView (or CustomScrollView) and center via LayoutBuilder + AppBreakpoints.readableHorizontalPadding.',
    severity: DiagnosticSeverity.ERROR,
  );

  AvoidNestedScrollColumnOrWidthWrapperRule()
    : super(
        name: 'avoid_nested_scroll_column_or_width_wrapper',
        description:
            'Forbids single-Column ListView children and outer Center/Align/maxWidth wrappers around ListView.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (relativeLibPath(context) == null) return;
    registry.addInstanceCreationExpression(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AvoidNestedScrollColumnOrWidthWrapperRule rule;

  static const Set<String> _singleChildColumnWrappers = <String>{
    'Padding',
    'Center',
    'Align',
    'SafeArea',
    'ConstrainedBox',
    'SizedBox',
    'Semantics',
  };

  static const Set<String> _outerAlignmentOrWidthWrappers = <String>{
    'Center',
    'Align',
    'ConstrainedBox',
  };

  static const Set<String> _outerTransparentWrappers = <String>{
    'Padding',
    'SafeArea',
    'Center',
    'Align',
    'ConstrainedBox',
  };

  static const Set<String> _sliverFillColumnWrappers = <String>{
    'Padding',
    'Center',
    'Align',
    'SafeArea',
    'ConstrainedBox',
    'SizedBox',
    'Semantics',
    'Card',
    'Container',
    'DecoratedBox',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'ListView') {
      _checkListViewSingleColumn(node);
      return;
    }
    if (typeName == 'SliverFillRemaining') {
      _checkSliverFillRemainingColumn(node);
      return;
    }

    if (_outerAlignmentOrWidthWrappers.contains(typeName) &&
        !_hasOuterWrapperParent(node) &&
        _isWidthOrAlignmentWrapper(node, typeName) &&
        _wrapsListView(node)) {
      rule.reportAtNode(
        node,
        arguments: <Object>[
          'Avoid wrapping ListView in $typeName because it narrows scroll hit-testing.',
        ],
      );
    }
  }

  void _checkListViewSingleColumn(InstanceCreationExpression node) {
    if (node.constructorName.name != null) return;
    final childrenArg = findNamedArgument(node.argumentList, 'children');
    if (childrenArg == null) return;

    final listExpr = childrenArg.argumentExpression;
    if (listExpr is! ListLiteral || listExpr.elements.length != 1) return;

    final onlyElement = listExpr.elements.single;
    if (onlyElement is! Expression) return;

    if (_isColumnOrWrappedColumn(onlyElement)) {
      rule.reportAtNode(
        node,
        arguments: <Object>['Avoid placing a single Column inside ListView.'],
      );
    }
  }

  void _checkSliverFillRemainingColumn(InstanceCreationExpression node) {
    final hasScrollBodyArg = findNamedArgument(
      node.argumentList,
      'hasScrollBody',
    );
    if (hasScrollBodyArg == null) return;
    final hasScrollBodyExpr = hasScrollBodyArg.argumentExpression;
    if (hasScrollBodyExpr is! BooleanLiteral || hasScrollBodyExpr.value) {
      return;
    }

    final childArg = findNamedArgument(node.argumentList, 'child');
    if (childArg == null) return;

    final columnNode = _findWrappedColumnForSliverFill(
      childArg.argumentExpression,
    );
    if (columnNode == null) return;

    final mainAxisSizeArg = findNamedArgument(
      columnNode.argumentList,
      'mainAxisSize',
    );
    if (mainAxisSizeArg != null &&
        _isMinMainAxisSize(mainAxisSizeArg.argumentExpression)) {
      return;
    }

    rule.reportAtNode(
      columnNode,
      arguments: <Object>[
        'Set mainAxisSize: MainAxisSize.min on Column inside SliverFillRemaining(hasScrollBody: false) so it does not stretch vertically.',
      ],
    );
  }

  InstanceCreationExpression? _findWrappedColumnForSliverFill(
    Expression expr, [
    int depth = 0,
  ]) {
    if (depth > 8) return null;
    final resolved = expr is SimpleIdentifier
        ? _resolveLocalInitializer(expr)
        : expr;
    if (resolved is! InstanceCreationExpression) return null;

    final typeName = resolved.constructorName.type.name.lexeme;
    if (typeName == 'Column') return resolved;
    if (!_sliverFillColumnWrappers.contains(typeName)) return null;

    final childArg = findNamedArgument(resolved.argumentList, 'child');
    if (childArg == null) return null;
    return _findWrappedColumnForSliverFill(
      childArg.argumentExpression,
      depth + 1,
    );
  }

  bool _isMinMainAxisSize(Expression expr) {
    if (expr is PrefixedIdentifier) {
      return expr.prefix.name == 'MainAxisSize' &&
          expr.identifier.name == 'min';
    }
    if (expr is PropertyAccess) {
      final target = expr.target;
      return target is SimpleIdentifier &&
          target.name == 'MainAxisSize' &&
          expr.propertyName.name == 'min';
    }
    if (expr is DotShorthandPropertyAccess) {
      return expr.propertyName.name == 'min';
    }
    return false;
  }

  bool _isColumnOrWrappedColumn(Expression expr, [int depth = 0]) {
    if (depth > 8) return false;
    final resolved = expr is SimpleIdentifier
        ? _resolveLocalInitializer(expr)
        : expr;
    if (resolved is! InstanceCreationExpression) return false;

    final typeName = resolved.constructorName.type.name.lexeme;
    if (typeName == 'Column') return true;
    if (!_singleChildColumnWrappers.contains(typeName)) return false;

    final childArg = findNamedArgument(resolved.argumentList, 'child');
    if (childArg == null) return false;
    return _isColumnOrWrappedColumn(childArg.argumentExpression, depth + 1);
  }

  Expression? _resolveLocalInitializer(SimpleIdentifier identifier) {
    final name = identifier.name;
    AstNode? cursor = identifier.parent;
    while (cursor != null) {
      if (cursor is Block) {
        for (final statement in cursor.statements) {
          if (statement.offset >= identifier.offset) break;
          if (statement is VariableDeclarationStatement) {
            for (final decl in statement.variables.variables) {
              if (decl.name.lexeme == name) {
                return decl.initializer;
              }
            }
          }
        }
      }
      if (cursor is FunctionBody) break;
      cursor = cursor.parent;
    }
    return null;
  }

  bool _hasOuterWrapperParent(InstanceCreationExpression node) {
    AstNode? cursor = node;
    for (var depth = 0; depth < 5; depth++) {
      final parent = cursor?.parent;
      if (parent is! NamedArgument || parent.name.lexeme != 'child') {
        return false;
      }
      final enclosing = parent.parent?.parent;
      if (enclosing is! InstanceCreationExpression) return false;
      final enclosingType = enclosing.constructorName.type.name.lexeme;
      if (_outerAlignmentOrWidthWrappers.contains(enclosingType) &&
          _isWidthOrAlignmentWrapper(enclosing, enclosingType)) {
        return true;
      }
      if (!_outerTransparentWrappers.contains(enclosingType)) {
        return false;
      }
      cursor = enclosing;
    }
    return false;
  }

  bool _isWidthOrAlignmentWrapper(
    InstanceCreationExpression node,
    String typeName,
  ) {
    if (typeName == 'Center' || typeName == 'Align') return true;
    if (typeName != 'ConstrainedBox') return false;

    final constraintsArg = findNamedArgument(node.argumentList, 'constraints');
    if (constraintsArg == null) return false;
    final source = constraintsArg.argumentExpression.toSource();
    return source.contains('maxWidth') || source.contains('minWidth');
  }

  bool _wrapsListView(InstanceCreationExpression node) {
    final childArg = findNamedArgument(node.argumentList, 'child');
    if (childArg == null) return false;
    return _containsListView(childArg.argumentExpression);
  }

  bool _containsListView(Expression expr, [int depth = 0]) {
    if (depth > 5) return false;
    if (expr is! InstanceCreationExpression) return false;

    final typeName = expr.constructorName.type.name.lexeme;
    if (typeName == 'ListView') return true;
    if (!_outerTransparentWrappers.contains(typeName)) return false;
    if (typeName == 'ConstrainedBox' &&
        !_isWidthOrAlignmentWrapper(expr, typeName)) {
      return false;
    }

    final childArg = findNamedArgument(expr.argumentList, 'child');
    if (childArg == null) return false;
    return _containsListView(childArg.argumentExpression, depth + 1);
  }
}
