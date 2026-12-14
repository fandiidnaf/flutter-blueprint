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
