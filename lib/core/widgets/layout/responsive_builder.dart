import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:material_ui/material_ui.dart';

/// Signature for layout builders receiving resolved [AppWindowSize] and constraints.
typedef ResponsiveWidgetBuilder =
    Widget Function(
      BuildContext context,
      AppWindowSize windowSize,
      BoxConstraints constraints,
    );

/// Builds adaptive layouts from parent [BoxConstraints] using Material 3
/// [AppWindowSize] breakpoints (`compact`, `medium`, `expanded`).
///
/// Falls back cleanly from `expanded` -> `medium` -> `compact`.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    required this.compact,
    this.medium,
    this.expanded,
    super.key,
  });

  final ResponsiveWidgetBuilder compact;
  final ResponsiveWidgetBuilder? medium;
  final ResponsiveWidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final windowSize = AppWindowSize.fromDimensions(
          constraints.maxWidth,
          screenHeight,
        );
        return switch (windowSize) {
          AppWindowSize.expanded => (expanded ?? medium ?? compact)(
            context,
            windowSize,
            constraints,
          ),
          AppWindowSize.medium => (medium ?? compact)(
            context,
            windowSize,
            constraints,
          ),
          AppWindowSize.compact => compact(context, windowSize, constraints),
        };
      },
    );
  }
}
