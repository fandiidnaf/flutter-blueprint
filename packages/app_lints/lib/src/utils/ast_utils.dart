import 'package:analyzer/dart/ast/ast.dart';

/// Returns the [NamedArgument] matching [name] inside [list], if present.
NamedArgument? findNamedArgument(ArgumentList list, String name) {
  for (final arg in list.arguments) {
    if (arg is NamedArgument && arg.name.lexeme == name) {
      return arg;
    }
  }
  return null;
}

/// Returns true if [expr] is a non-zero numeric literal (positive or negative).
bool isNonZeroNumericLiteral(Expression expr) {
  if (expr is IntegerLiteral) {
    return expr.value != 0;
  }
  if (expr is DoubleLiteral) {
    return expr.value != 0.0;
  }
  if (expr is PrefixExpression) {
    final operand = expr.operand;
    if (operand is IntegerLiteral) return operand.value != 0;
    if (operand is DoubleLiteral) return operand.value != 0.0;
  }
  return false;
}

final RegExp _asciiLetterPattern = RegExp(r'[a-zA-Z]');

/// Returns true when [expr] is a string literal (or interpolation) whose static
/// text segments contain at least one ASCII letter.
bool containsUiLetters(Expression expr) {
  if (expr is SimpleStringLiteral) {
    return _asciiLetterPattern.hasMatch(expr.value);
  }
  if (expr is StringInterpolation) {
    final literalText = expr.elements
        .whereType<InterpolationString>()
        .map((e) => e.value)
        .join();
    return _asciiLetterPattern.hasMatch(literalText);
  }
  return false;
}

/// Returns `true` when [list] contains a named argument [name] with a
/// non-`null` expression.
bool hasNonNullNamedArgument(ArgumentList list, String name) {
  final arg = findNamedArgument(list, name);
  return arg != null && arg.argumentExpression is! NullLiteral;
}

/// Returns `true` when [node] constructs `TextFormField(...)` or
/// `AppTextFormField(...)` (excluding constructors in [excludedAppConstructors]).
bool isTargetTextFormField(
  InstanceCreationExpression node, {
  Set<String> excludedAppConstructors = const <String>{},
}) {
  final typeName = node.constructorName.type.name.lexeme;
  final ctorName = node.constructorName.name?.name;
  if (typeName == 'TextFormField') {
    return ctorName == null;
  }
  if (typeName == 'AppTextFormField') {
    return ctorName == null || !excludedAppConstructors.contains(ctorName);
  }
  return false;
}

/// Returns `true` when a text field acts as a non-editable picker trigger
/// (`readOnly: true` or a non-`null` `onTap:` callback).
bool isReadOnlyOrTapTriggerField(ArgumentList list) {
  final readOnlyArg = findNamedArgument(list, 'readOnly');
  if (readOnlyArg != null) {
    final expr = readOnlyArg.argumentExpression;
    if (expr is BooleanLiteral && expr.value) {
      return true;
    }
  }
  return hasNonNullNamedArgument(list, 'onTap');
}
