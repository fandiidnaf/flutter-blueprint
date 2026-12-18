/// Material Design 3 Window Size Class breakpoints and adaptive layout tokens.
abstract final class AppBreakpoints {
  /// Compact upper bound (`width < 600dp`): phones in portrait mode.
  static const double compactMaxWidth = 600;

  /// Medium upper bound (`600 <= width < 840dp`): tablets portrait / large phones landscape.
  static const double mediumMaxWidth = 840;

  /// Short-height threshold (`height < 480dp`), typical of phones in landscape mode.
  static const double compactMaxHeight = 480;

  /// Maximum comfortable width for centered single-column forms, cards, and dialogs.
  static const double readableMaxWidth = 600;

  /// Computes symmetric horizontal padding so scrollable `ListView` content
  /// stays centered within [maxWidth] (defaulting to [readableMaxWidth]) on
  /// wide screens while keeping at least [minPadding] on compact screens and
  /// full-width scroll hit-testing.
  static double readableHorizontalPadding(
    double availableWidth, {
    double minPadding = 16,
    double maxWidth = readableMaxWidth,
  }) {
    if (!availableWidth.isFinite) return minPadding;
    final centered = (availableWidth - maxWidth) / 2;
    return centered > minPadding ? centered : minPadding;
  }
}

/// Material 3 Window Size Classes derived from layout width and height.
enum AppWindowSize {
  compact,
  medium,
  expanded;

  /// Resolves [AppWindowSize] strictly from a width in logical pixels.
  static AppWindowSize fromWidth(double width) {
    if (width < AppBreakpoints.compactMaxWidth) {
      return AppWindowSize.compact;
    }
    if (width < AppBreakpoints.mediumMaxWidth) {
      return AppWindowSize.medium;
    }
    return AppWindowSize.expanded;
  }

  /// Resolves [AppWindowSize] using both [width] and viewport [height] so
  /// short phone-landscape screens (`height < 480dp`, even when `width >= 840dp`)
  /// stay in [AppWindowSize.medium] rather than entering tablet [expanded].
  static AppWindowSize fromDimensions(double width, double height) {
    if (width < AppBreakpoints.compactMaxWidth) {
      return AppWindowSize.compact;
    }
    if (width < AppBreakpoints.mediumMaxWidth ||
        height < AppBreakpoints.compactMaxHeight) {
      return AppWindowSize.medium;
    }
    return AppWindowSize.expanded;
  }
}
