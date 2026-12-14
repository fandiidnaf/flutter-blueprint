import 'package:material_ui/material_ui.dart';

/// Official Material Design 3–aligned motion tokens and reduced-motion helpers.
///
/// Durations are tuned for snappy, non-blocking workflows (`100–300ms`),
/// with automatic zero-duration fallback when the OS enables reduced motion
/// (`MediaQuery.disableAnimationsOf(context)`).
abstract final class AppMotion {
  /// Collapsed zero duration used when reduced motion is active.
  static const Duration zero = Duration.zero;

  /// `100ms` — tactile press feedback, nav indicator shifts, micro-icon swaps.
  static const Duration fast = Duration(milliseconds: 100);

  /// `200ms` — state switchers (`AnimatedSwitcher`), segmented pills, expand/collapse.
  static const Duration medium = Duration(milliseconds: 200);

  /// `300ms` — route transitions, modal sheets, numeric counter tweens.
  static const Duration slow = Duration(milliseconds: 300);

  /// `400ms` — confirmation emphasis animations.
  static const Duration emphasis = Duration(milliseconds: 400);

  /// Delay increment per initial item for capped list entrance staggers.
  static const Duration staggerStep = Duration(milliseconds: 35);

  /// Maximum list index that receives stagger delay (`4 * 35ms = 140ms` cap).
  static const int maxStaggerIndex = 4;

  /// Material 3 standard easing curve for symmetrical state/property changes.
  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Material 3 emphasized decelerate curve for entering elements.
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1.0);

  /// Material 3 emphasized accelerate curve for exiting elements.
  static const Curve emphasizedAccelerate = Cubic(0.3, 0.0, 0.8, 0.15);

  /// Snappy deceleration curve for subtle micro-entrances and numeric counters.
  static const Curve decelerate = Curves.easeOutCubic;

  /// Snappy acceleration curve for subtle micro-exits.
  static const Curve accelerate = Curves.easeInCubic;

  /// Subtle overshoot curve reserved for confirmation badges/checkmarks.
  static const Curve pop = Curves.easeOutBack;

  /// Subtle press scale factor for `AppAnimatedPress`.
  static const double pressScale = 0.97;

  /// Starting scale for subtle pop/switcher entrances.
  static const double popStartScale = 0.92;

  /// Subtle vertical fractional offset for entrance slides.
  static const Offset entranceOffset = Offset(0, 0.04);

  /// Subtle horizontal fractional offset for push/pop page transitions.
  static const Offset routeSlideOffset = Offset(0.06, 0);

  /// True when the platform/user prefers reduced or disabled animations.
  static bool isReducedMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Returns [Duration.zero] when reduced motion is active, otherwise [duration].
  static Duration resolveDuration(BuildContext context, Duration duration) =>
      isReducedMotion(context) ? Duration.zero : duration;

  /// Computes a capped stagger delay for initial list item entrances.
  ///
  /// Items past [maxStaggerIndex] return [Duration.zero] so fast-scrolling
  /// long lists never incur artificial delay.
  static Duration staggerDelay(BuildContext context, int index) {
    if (isReducedMotion(context) || index <= 0 || index > maxStaggerIndex) {
      return Duration.zero;
    }
    return staggerStep * index;
  }
}
