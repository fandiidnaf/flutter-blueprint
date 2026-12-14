import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// One-shot fade + subtle slide entrance with capped list stagger support.
///
/// Uses a single [AnimationController] with an [Interval] instead of `Timer` so
/// widget disposal and `tester.pumpAndSettle()` stay deterministic. Items past
/// [AppMotion.maxStaggerIndex] or with reduced motion enabled settle immediately
/// at full opacity so long lists never lag during fast scrolling.
class AppAnimatedEntrance extends StatefulWidget {
  const AppAnimatedEntrance({
    required this.child,
    this.index = 0,
    this.duration = AppMotion.medium,
    this.offset = AppMotion.entranceOffset,
    super.key,
  });

  final Widget child;
  final int index;
  final Duration duration;
  final Offset offset;

  @override
  State<AppAnimatedEntrance> createState() => _AppAnimatedEntranceState();
}

class _AppAnimatedEntranceState extends State<AppAnimatedEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  CurvedAnimation? _curvedAnimation;
  Animation<double> _opacity = const AlwaysStoppedAnimation<double>(1);
  Animation<Offset> _slide = const AlwaysStoppedAnimation<Offset>(Offset.zero);
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final reducedMotion = AppMotion.isReducedMotion(context);
    final beyondStaggerCap = widget.index > AppMotion.maxStaggerIndex;

    if (reducedMotion || beyondStaggerCap) {
      _controller.value = 1;
      return;
    }

    final delay = AppMotion.staggerDelay(context, widget.index);
    final totalMs = delay.inMilliseconds + widget.duration.inMilliseconds;
    if (totalMs <= 0) {
      _controller.value = 1;
      return;
    }

    _controller.duration = Duration(milliseconds: totalMs);
    final beginFraction = delay.inMilliseconds / totalMs;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        beginFraction,
        1.0,
        curve: AppMotion.emphasizedDecelerate,
      ),
    );
    _curvedAnimation = curved;
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: widget.offset,
      end: Offset.zero,
    ).animate(curved);
    _controller.forward();
  }

  @override
  void dispose() {
    _curvedAnimation?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

@AppPreview(
  group: 'Core Motion',
  name: 'AppAnimatedEntrance',
  size: Size(280, 120),
)
Widget previewAppAnimatedEntrance() {
  return const Center(
    child: AppAnimatedEntrance(
      index: 1,
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.space200),
          child: Text('Summary Card'),
        ),
      ),
    ),
  );
}
