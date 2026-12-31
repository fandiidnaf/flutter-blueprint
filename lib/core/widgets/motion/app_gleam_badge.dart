import 'dart:async';

import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Animated pill badge featuring a subtle periodic scale pulse and diagonal
/// light-gleam sweep.
///
/// Respects `MediaQuery.disableAnimationsOf(context)` via
/// [AppMotion.isReducedMotion] (renders as a calm static pill when disabled).
class AppGleamBadge extends StatefulWidget {
  const AppGleamBadge({
    required this.label,
    this.interval = const Duration(milliseconds: 3500),
    this.duration = const Duration(milliseconds: 1200),
    this.autoAnimate = true,
    super.key,
  });

  /// Localized text shown inside the pill.
  final String label;

  /// Idle duration between gleam sweeps.
  final Duration interval;

  /// Duration of a single scale pulse + gleam sweep cycle.
  final Duration duration;

  /// Whether to schedule periodic gleam animations automatically.
  final bool autoAnimate;

  @override
  State<AppGleamBadge> createState() => AppGleamBadgeState();
}

class AppGleamBadgeState extends State<AppGleamBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _scaleAnimation = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.06,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.06,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 60,
      ),
    ],
  ).animate(_controller);
  late final Animation<double> _gleamAnimation = Tween<double>(
    begin: -1.0,
    end: 2.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  Timer? _loopTimer;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reset();
        _scheduleNextRun();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = AppMotion.isReducedMotion(context);
    if (_reducedMotion || !widget.autoAnimate) {
      _loopTimer?.cancel();
      _loopTimer = null;
      if (_controller.isAnimating) {
        _controller.stop();
        _controller.reset();
      }
      return;
    }
    _scheduleNextRun();
  }

  @override
  void didUpdateWidget(AppGleamBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.autoAnimate != widget.autoAnimate ||
        oldWidget.interval != widget.interval) {
      _loopTimer?.cancel();
      _loopTimer = null;
      _scheduleNextRun();
    }
  }

  /// Manually plays a single pulse + gleam sweep cycle.
  void triggerGleam() {
    if (!mounted || _reducedMotion) return;
    _controller.forward(from: 0);
  }

  void _scheduleNextRun() {
    if (!widget.autoAnimate || _reducedMotion) return;
    _loopTimer?.cancel();
    _loopTimer = Timer(widget.interval, () {
      if (mounted && !_reducedMotion && widget.autoAnimate) {
        _controller.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extendedColors = context.extendedColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gleamColor = Colors.white;
    final gleamAlpha = isDark ? 0.28 : 0.55;

    final badge = ClipRRect(
      borderRadius: AppRadius.fullBorder,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: extendedColors.successContainer.withValues(alpha: 0.72),
              borderRadius: AppRadius.fullBorder,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space100,
                vertical: AppSpacing.space25,
              ),
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall
                    ?.withColor(extendedColors.onSuccessContainer)
                    ?.withWeight(FontWeight.w600),
              ),
            ),
          ),
          if (!_reducedMotion)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _gleamAnimation,
                  builder: (context, _) {
                    return FractionalTranslation(
                      translation: Offset(_gleamAnimation.value, 0),
                      child: Transform.rotate(
                        angle: 0.35,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[
                                gleamColor.withValues(alpha: 0.0),
                                gleamColor.withValues(alpha: gleamAlpha),
                                gleamColor.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                          child: const SizedBox(width: 32),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );

    if (_reducedMotion) {
      return badge;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          alignment: Alignment.centerLeft,
          child: child,
        );
      },
      child: badge,
    );
  }
}
