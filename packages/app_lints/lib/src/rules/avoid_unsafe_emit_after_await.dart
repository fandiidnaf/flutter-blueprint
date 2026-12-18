import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Prevents `StateError('Cannot emit new states after calling close')` and
/// `Bloc` post-completion assertion errors by disallowing unguarded `emit(...)`
/// calls after an `await` or inside asynchronous callbacks without checking
/// `isClosed` / `emit.isDone` or using `safeEmit(...)`.
class AvoidUnsafeEmitAfterAwaitRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_unsafe_emit_after_await',
    'Avoid calling emit(...) after an await or async gap without guarding isClosed/emit.isDone or using safeEmit(...).',
    correctionMessage:
        'For Cubit, mix in SafeEmitMixin and call safeEmit(...) (and check if (isClosed) return; before follow-up steps). For Bloc, guard with if (emit.isDone || isClosed) return; after await.',
    severity: DiagnosticSeverity.ERROR,
  );

  AvoidUnsafeEmitAfterAwaitRule()
    : super(
        name: 'avoid_unsafe_emit_after_await',
        description:
            'Requires safeEmit or isClosed/emit.isDone guards before emitting states after await or inside async callbacks in Bloc/Cubit.',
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

    registry.addClassDeclaration(this, _ClassVisitor(this));
  }
}

class _ClassVisitor extends SimpleAstVisitor<void> {
  _ClassVisitor(this.rule);

  final AvoidUnsafeEmitAfterAwaitRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final element = node.declaredFragment?.element;
    final superName = node.extendsClause?.superclass.name.lexeme;
    final supertypes = element?.allSupertypes;

    final isCubit =
        superName == 'Cubit' ||
        (supertypes != null && supertypes.any((t) => t.element.name == 'Cubit'));
    final isBloc =
        superName == 'Bloc' ||
        (supertypes != null && supertypes.any((t) => t.element.name == 'Bloc'));

    if (!isCubit && !isBloc) return;

    final body = node.body;
    if (body is! BlockClassBody) return;

    for (final member in body.members) {
      if (member is MethodDeclaration) {
        _FlowScanner(
          rule,
        ).scanFunctionBody(member.body, initialAfterAwait: false);
      } else if (member is ConstructorDeclaration) {
        _FlowScanner(
          rule,
        ).scanFunctionBody(member.body, initialAfterAwait: false);
      }
    }
  }
}

class _FlowScanner {
  _FlowScanner(this.rule);

  final AvoidUnsafeEmitAfterAwaitRule rule;

  static const Set<String> _asyncCallbackTargets = <String>{
    'then',
    'whenComplete',
    'catchError',
    'listen',
  };

  static const Set<String> _asyncCallbackFunctions = <String>{
    'Future',
    'delayed',
    'microtask',
    'Timer',
    'periodic',
    'scheduleMicrotask',
  };

  void scanFunctionBody(FunctionBody body, {required bool initialAfterAwait}) {
    if (body is BlockFunctionBody) {
      _scanBlock(body.block, initialAfterAwait);
    } else if (body is ExpressionFunctionBody) {
      _scanExpression(body.expression, initialAfterAwait);
    }
  }

  /// Scans [block] and returns whether control can fall through with `afterAwait == true`.
  bool _scanBlock(Block block, bool initialAfterAwait) {
    var afterAwait = initialAfterAwait;
    for (final stmt in block.statements) {
      afterAwait = _scanStatement(stmt, afterAwait);
    }
    return afterAwait;
  }

  bool _scanStatement(Statement stmt, bool afterAwait) {
    if (stmt is Block) {
      return _scanBlock(stmt, afterAwait);
    }
    if (stmt is ExpressionStatement) {
      return _scanExpression(stmt.expression, afterAwait);
    }
    if (stmt is VariableDeclarationStatement) {
      return _scanExpression(stmt.variables, afterAwait);
    }
    if (stmt is ReturnStatement) {
      if (stmt.expression != null) {
        _scanExpression(stmt.expression!, afterAwait);
      }
      return false;
    }
    if (stmt is IfStatement) {
      final condAfter = _scanExpression(stmt.expression, afterAwait);

      if (_isEarlyReturnCloseGuard(stmt)) {
        _scanStatement(stmt.thenStatement, condAfter);
        return false;
      }

      if (_isPositiveCloseCheck(stmt.expression)) {
        final thenEnds = _alwaysExits(stmt.thenStatement);
        _scanStatement(stmt.thenStatement, condAfter);
        final elseStmt = stmt.elseStatement;
        if (elseStmt != null) {
          final elseAfter = _scanStatement(elseStmt, false);
          return thenEnds ? elseAfter : condAfter || elseAfter;
        }
        return condAfter;
      }

      if (_isNegatedCloseCheck(stmt.expression)) {
        final thenAfter = _scanStatement(stmt.thenStatement, false);
        final elseStmt = stmt.elseStatement;
        if (elseStmt != null) {
          final elseAfter = _scanStatement(elseStmt, condAfter);
          return thenAfter || elseAfter;
        }
        return condAfter || thenAfter;
      }

      final thenAfter = _scanStatement(stmt.thenStatement, condAfter);
      final elseStmt = stmt.elseStatement;
      if (elseStmt != null) {
        final elseAfter = _scanStatement(elseStmt, condAfter);
        return thenAfter || elseAfter;
      }
      return condAfter || thenAfter;
    }
    if (stmt is TryStatement) {
      final hasAwaitInTry = _containsAwaitWithoutNestedFunctions(stmt.body);
      final tryAfter = _scanBlock(stmt.body, afterAwait);
      final catchInitial = afterAwait || hasAwaitInTry;
      var anyBranchAfter = tryAfter && !_alwaysExits(stmt.body);

      for (final clause in stmt.catchClauses) {
        final catchAfter = _scanBlock(clause.body, catchInitial);
        if (catchAfter && !_alwaysExits(clause.body)) {
          anyBranchAfter = true;
        }
      }

      final finallyBlock = stmt.finallyBlock;
      if (finallyBlock != null) {
        final finallyAfter = _scanBlock(finallyBlock, catchInitial);
        anyBranchAfter = anyBranchAfter || finallyAfter;
      }
      return anyBranchAfter;
    }
    if (stmt is SwitchStatement) {
      final afterCond = _scanExpression(stmt.expression, afterAwait);
      var anyMemberAfter = afterCond;
      for (final member in stmt.members) {
        var memberAfter = afterCond;
        for (final s in member.statements) {
          memberAfter = _scanStatement(s, memberAfter);
        }
        if (memberAfter && !_statementsAlwaysExit(member.statements)) {
          anyMemberAfter = true;
        }
      }
      return anyMemberAfter;
    }
    if (stmt is ForStatement) {
      final curAfter = _scanNodeChildren(stmt.forLoopParts, afterAwait);
      final bodyAfter = _scanStatement(
        stmt.body,
        curAfter || _containsAwaitWithoutNestedFunctions(stmt.body),
      );
      return curAfter || bodyAfter;
    }
    if (stmt is WhileStatement) {
      final condAfter = _scanExpression(stmt.condition, afterAwait);
      final bodyAfter = _scanStatement(
        stmt.body,
        condAfter || _containsAwaitWithoutNestedFunctions(stmt.body),
      );
      return condAfter || bodyAfter;
    }
    if (stmt is DoStatement) {
      final hasAwait = _containsAwaitWithoutNestedFunctions(stmt.body);
      final bodyAfter = _scanStatement(stmt.body, afterAwait || hasAwait);
      return _scanExpression(stmt.condition, bodyAfter);
    }

    return _scanNodeChildren(stmt, afterAwait);
  }

  /// Visits AST expressions in evaluation order, propagating `afterAwait` across
  /// `AwaitExpression` nodes and reporting unsafe `emit(...)` calls.
  bool _scanExpression(AstNode node, bool afterAwait) {
    if (node is AwaitExpression) {
      _scanExpression(node.expression, afterAwait);
      return true;
    }

    if (node is MethodInvocation && _isRawEmitCall(node)) {
      final hasAwaitInArgs = _scanExpression(node.argumentList, afterAwait);
      if (hasAwaitInArgs) {
        rule.reportAtNode(node);
      }
      return hasAwaitInArgs;
    }

    if (node is FunctionExpressionInvocation && _isCallableEmit(node)) {
      final hasAwaitInArgs = _scanExpression(node.argumentList, afterAwait);
      if (hasAwaitInArgs) {
        rule.reportAtNode(node);
      }
      return hasAwaitInArgs;
    }

    if (node is FunctionExpression) {
      final isAsyncCallback = _isAsyncOrDeferredCallback(node);
      final initial = isAsyncCallback ? true : afterAwait;
      _FlowScanner(rule).scanFunctionBody(node.body, initialAfterAwait: initial);
      return afterAwait;
    }

    if (node is ConditionalExpression) {
      final condAfter = _scanExpression(node.condition, afterAwait);
      if (_isPositiveCloseCheck(node.condition)) {
        final thenAfter = _scanExpression(node.thenExpression, condAfter);
        final elseAfter = _scanExpression(node.elseExpression, false);
        return thenAfter || elseAfter;
      }
      if (_isNegatedCloseCheck(node.condition)) {
        final thenAfter = _scanExpression(node.thenExpression, false);
        final elseAfter = _scanExpression(node.elseExpression, condAfter);
        return thenAfter || elseAfter;
      }
      final thenAfter = _scanExpression(node.thenExpression, condAfter);
      final elseAfter = _scanExpression(node.elseExpression, condAfter);
      return thenAfter || elseAfter;
    }

    if (node is BinaryExpression) {
      if (node.operator.type == TokenType.AMPERSAND_AMPERSAND) {
        final leftAfter = _scanExpression(node.leftOperand, afterAwait);
        if (_isNegatedCloseCheck(node.leftOperand)) {
          _scanExpression(node.rightOperand, false);
          return leftAfter;
        }
        return _scanExpression(node.rightOperand, leftAfter);
      }
      if (node.operator.type == TokenType.BAR_BAR) {
        final leftAfter = _scanExpression(node.leftOperand, afterAwait);
        if (_isPositiveCloseCheck(node.leftOperand)) {
          _scanExpression(node.rightOperand, false);
          return leftAfter;
        }
        return _scanExpression(node.rightOperand, leftAfter);
      }
    }

    return _scanNodeChildren(node, afterAwait);
  }

  bool _scanNodeChildren(AstNode node, bool afterAwait) {
    var current = afterAwait;
    for (final entity in node.childEntities) {
      if (entity is AstNode) {
        current = _scanExpression(entity, current);
      }
    }
    return current;
  }

  static bool _isRawEmitCall(MethodInvocation node) {
    if (node.methodName.name != 'emit') return false;
    final target = node.target;
    return target == null || target is ThisExpression;
  }

  static bool _isCallableEmit(FunctionExpressionInvocation node) {
    final fn = node.function;
    return fn is SimpleIdentifier && fn.name == 'emit';
  }

  static bool _isAsyncOrDeferredCallback(FunctionExpression node) {
    final parent = node.parent;
    final grandParent = parent?.parent;

    AstNode? callNode;
    if (parent is ArgumentList) {
      callNode = grandParent;
    } else if (grandParent is ArgumentList) {
      callNode = grandParent.parent;
    }

    if (callNode is MethodInvocation) {
      final method = callNode.methodName.name;
      if (_asyncCallbackTargets.contains(method) ||
          _asyncCallbackFunctions.contains(method)) {
        return true;
      }
    } else if (callNode is InstanceCreationExpression) {
      final typeName = callNode.constructorName.type.name.lexeme;
      final ctorName = callNode.constructorName.name?.name;
      if (_asyncCallbackFunctions.contains(typeName) ||
          (ctorName != null && _asyncCallbackFunctions.contains(ctorName))) {
        return true;
      }
    }
    return false;
  }

  static bool _containsAwaitWithoutNestedFunctions(AstNode root) {
    var found = false;
    root.visitChildren(_AwaitLookupVisitor(() => found = true));
    return found;
  }

  static bool _isEarlyReturnCloseGuard(IfStatement stmt) {
    return stmt.elseStatement == null &&
        _isPositiveCloseCheck(stmt.expression) &&
        _alwaysExits(stmt.thenStatement);
  }

  static Expression _unwrapParens(Expression expr) {
    var current = expr;
    while (current is ParenthesizedExpression) {
      current = current.expression;
    }
    return current;
  }

  static bool _isPositiveCloseCheck(Expression rawExpr) {
    final expr = _unwrapParens(rawExpr);
    if (expr is SimpleIdentifier && expr.name == 'isClosed') return true;
    if (expr is PropertyAccess &&
        expr.target is ThisExpression &&
        expr.propertyName.name == 'isClosed') {
      return true;
    }
    if (expr is PrefixedIdentifier &&
        expr.prefix.name == 'emit' &&
        expr.identifier.name == 'isDone') {
      return true;
    }
    if (expr is PropertyAccess &&
        expr.target is SimpleIdentifier &&
        (expr.target! as SimpleIdentifier).name == 'emit' &&
        expr.propertyName.name == 'isDone') {
      return true;
    }
    if (expr is BinaryExpression && expr.operator.type == TokenType.BAR_BAR) {
      return _isPositiveCloseCheck(expr.leftOperand) ||
          _isPositiveCloseCheck(expr.rightOperand);
    }
    return false;
  }

  static bool _isNegatedCloseCheck(Expression rawExpr) {
    final expr = _unwrapParens(rawExpr);
    if (expr is PrefixExpression && expr.operator.type == TokenType.BANG) {
      final operand = _unwrapParens(expr.operand);
      if (operand is SimpleIdentifier && operand.name == 'isClosed') return true;
      if (operand is PropertyAccess &&
          operand.target is ThisExpression &&
          operand.propertyName.name == 'isClosed') {
        return true;
      }
      if (operand is PrefixedIdentifier &&
          operand.prefix.name == 'emit' &&
          operand.identifier.name == 'isDone') {
        return true;
      }
      if (operand is PropertyAccess &&
          operand.target is SimpleIdentifier &&
          (operand.target! as SimpleIdentifier).name == 'emit' &&
          operand.propertyName.name == 'isDone') {
        return true;
      }
    }
    if (expr is BinaryExpression &&
        expr.operator.type == TokenType.AMPERSAND_AMPERSAND) {
      return _isNegatedCloseCheck(expr.leftOperand) ||
          _isNegatedCloseCheck(expr.rightOperand);
    }
    return false;
  }

  static bool _alwaysExits(Statement stmt) {
    if (stmt is ReturnStatement) return true;
    if (stmt is ExpressionStatement && stmt.expression is ThrowExpression) {
      return true;
    }
    if (stmt is Block) {
      return _statementsAlwaysExit(stmt.statements);
    }
    return false;
  }

  static bool _statementsAlwaysExit(List<Statement> statements) {
    if (statements.isEmpty) return false;
    return _alwaysExits(statements.last);
  }
}

class _AwaitLookupVisitor extends RecursiveAstVisitor<void> {
  _AwaitLookupVisitor(this.onFound);

  final void Function() onFound;

  @override
  void visitAwaitExpression(AwaitExpression node) {
    onFound();
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (!node.body.isAsynchronous) {
      super.visitFunctionExpression(node);
    }
  }
}
