import 'package:material_ui/material_ui.dart';

/// Ergonomic helpers on nullable [TextStyle] for role-based M3 styling.
extension TextStyleExt on TextStyle? {
  TextStyle? withColor(Color color) => this?.copyWith(color: color);

  TextStyle? withWeight(FontWeight weight) =>
      this?.copyWith(fontWeight: weight);
}
