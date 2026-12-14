import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps a standard [Text] widget and displays a floating card overlay with the
/// full text on mouse hover or touch long-press **only when the text actually
/// overflows** its layout constraints.
///
/// The overlay stays strictly within the screen's `SafeArea`, caps both width
/// and height, and becomes scrollable with a visible [Scrollbar] when an
/// extremely long string exceeds the maximum card height.
class AppOverflowTooltip extends StatefulWidget {
  const AppOverflowTooltip({
    required this.child,
    this.message,
    this.preferBelow = false,
    this.maxWidth = 320,
    this.maxHeight,
    super.key,
  });

  final Text child;
  final String? message;
  final bool preferBelow;
  final double maxWidth;
  final double? maxHeight;

  @override
  State<AppOverflowTooltip> createState() => _AppOverflowTooltipState();
}

class _AppOverflowTooltipState extends State<AppOverflowTooltip>
    with SingleTickerProviderStateMixin {
  static const double _accentBarWidth = 3;
  static const double _cardBorderWidth = 1;
  static const double _scrollbarThickness = 4;
  static const double _minAdaptiveMaxHeight = 140;
  static const double _maxAdaptiveMaxHeight = 260;
  static const double _adaptiveHeightRatio = 0.35;
  static const Duration _idleDismissDuration = Duration(seconds: 3);
  static const Duration _hoverDismissDelay = Duration(milliseconds: 100);

  static final List<_AppOverflowTooltipState> _openedTooltips =
      <_AppOverflowTooltipState>[];

  final OverlayPortalController _overlayController = OverlayPortalController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _cardKey = GlobalKey();
  final Set<int> _activeHoveringPointerDevices = <int>{};

  AnimationController? _backingController;
  CurvedAnimation? _backingOverlayAnimation;
  LongPressGestureRecognizer? _longPressRecognizer;
  Timer? _timer;
  AnimationStatus _animationStatus = AnimationStatus.dismissed;
  bool _isOverflowing = false;
  bool _isTouchingCard = false;

  AnimationController get _controller {
    return _backingController ??= AnimationController(
      duration: AppMotion.resolveDuration(context, AppMotion.fast),
      reverseDuration: AppMotion.resolveDuration(context, AppMotion.fast),
      vsync: this,
    )..addStatusListener(_handleStatusChanged);
  }

  CurvedAnimation get _overlayAnimation {
    return _backingOverlayAnimation ??= CurvedAnimation(
      parent: _controller,
      curve: AppMotion.standard,
      reverseCurve: AppMotion.standard,
    );
  }

  static bool _dismissAllTooltips() {
    if (_openedTooltips.isEmpty) return false;
    final opened = _openedTooltips.toList();
    for (final state in opened) {
      if (state.mounted) {
        state._scheduleDismissTooltip();
      }
    }
    return true;
  }

  static KeyEventResult _handleEarlyKeyEvent(KeyEvent event) {
    if ((event is KeyDownEvent || event is KeyRepeatEvent) &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _openedTooltips.isNotEmpty) {
      return _dismissAllTooltips()
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    return KeyEventResult.ignored;
  }

  static bool _handleHardwareKeyEvent(KeyEvent event) {
    if (FocusManager.instance.primaryFocus != null) {
      return false;
    }
    if ((event is KeyDownEvent || event is KeyRepeatEvent) &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _openedTooltips.isNotEmpty) {
      return _dismissAllTooltips();
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(
      _handleGlobalPointerEvent,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = AppMotion.resolveDuration(context, AppMotion.fast);
    _backingController
      ?..duration = duration
      ..reverseDuration = duration;
  }

  @override
  void didUpdateWidget(AppOverflowTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.message != oldWidget.message || widget.child != oldWidget.child) {
      final resolved = _resolveMessage();
      if (resolved.isEmpty &&
          (_backingController?.isForwardOrCompleted ?? false)) {
        _scheduleDismissTooltip();
      }
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(
      _handleGlobalPointerEvent,
    );
    if (_openedTooltips.remove(this) && _openedTooltips.isEmpty) {
      FocusManager.instance.removeEarlyKeyEventHandler(_handleEarlyKeyEvent);
      HardwareKeyboard.instance.removeHandler(_handleHardwareKeyEvent);
    }
    _longPressRecognizer?.onLongPressCancel = null;
    _longPressRecognizer?.dispose();
    _timer?.cancel();
    _scrollController.dispose();
    _backingOverlayAnimation?.dispose();
    _backingController?.dispose();
    super.dispose();
  }

  String _resolveMessage() {
    return (widget.message ??
            widget.child.data ??
            widget.child.textSpan?.toPlainText() ??
            '')
        .trim();
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (!mounted) return;
    switch ((_animationStatus.isDismissed, status.isDismissed)) {
      case (false, true):
        if (_openedTooltips.remove(this) && _openedTooltips.isEmpty) {
          FocusManager.instance.removeEarlyKeyEventHandler(
            _handleEarlyKeyEvent,
          );
          HardwareKeyboard.instance.removeHandler(_handleHardwareKeyEvent);
        }
        _isTouchingCard = false;
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
        _overlayController.hide();
      case (true, false):
        _overlayController.show();
        if (_openedTooltips.isEmpty) {
          FocusManager.instance.addEarlyKeyEventHandler(_handleEarlyKeyEvent);
          HardwareKeyboard.instance.addHandler(_handleHardwareKeyEvent);
        }
        _openedTooltips.add(this);
      case (true, true) || (false, false):
        break;
    }
    _animationStatus = status;
  }

  void _dismissOtherTooltips() {
    final others = _openedTooltips
        .where(
          (tooltip) =>
              tooltip != this && tooltip._activeHoveringPointerDevices.isEmpty,
        )
        .toList();
    for (final tooltip in others) {
      if (tooltip.mounted) {
        tooltip._scheduleDismissTooltip();
      }
    }
  }

  void _scheduleShowTooltip({
    required Duration withDelay,
    Duration? touchDelay,
  }) {
    if (!mounted) return;
    void show() {
      if (!mounted) return;
      _dismissOtherTooltips();
      final duration = AppMotion.resolveDuration(context, AppMotion.fast);
      _controller
        ..duration = duration
        ..reverseDuration = duration
        ..forward();
      _timer?.cancel();
      _timer = touchDelay == null || _isTouchingCard
          ? null
          : Timer(touchDelay, () {
              if (mounted) _controller.reverse();
            });
    }

    if (_controller.isDismissed && withDelay.inMicroseconds > 0) {
      _timer?.cancel();
      _timer = Timer(withDelay, show);
    } else {
      show();
    }
  }

  void _scheduleDismissTooltip({Duration withDelay = Duration.zero}) {
    if (!mounted) return;
    _timer?.cancel();
    _timer = null;
    if (_backingController?.isForwardOrCompleted ?? false) {
      if (withDelay.inMicroseconds > 0) {
        _timer = Timer(withDelay, () {
          if (mounted) _controller.reverse();
        });
      } else {
        _controller.reverse();
      }
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    const touchDeviceKinds = <PointerDeviceKind>{
      PointerDeviceKind.invertedStylus,
      PointerDeviceKind.stylus,
      PointerDeviceKind.touch,
      PointerDeviceKind.unknown,
      PointerDeviceKind.trackpad,
    };
    if (!touchDeviceKinds.contains(event.kind)) return;

    final recognizer = _longPressRecognizer ??= LongPressGestureRecognizer(
      debugOwner: this,
      supportedDevices: touchDeviceKinds,
    );
    recognizer
      ..onLongPressCancel = _handleLongPressCancel
      ..onLongPress = _handleLongPress
      ..onLongPressUp = _handleLongPressUp
      ..addPointer(event);
  }

  void _handleLongPressCancel() {
    if (!(_backingController?.isForwardOrCompleted ?? false)) return;
    _scheduleDismissTooltip();
  }

  void _handleLongPress() {
    if (!_isOverflowing) return;
    final tooltipCreated = _controller.isDismissed;
    if (tooltipCreated) {
      Feedback.forLongPress(context);
    }
    _isTouchingCard = false;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    _scheduleShowTooltip(withDelay: Duration.zero);
  }

  void _handleLongPressUp() {
    _restartIdleTimerIfNeeded();
  }

  void _handleMouseEnter(PointerEnterEvent event) {
    if (!_isOverflowing) return;
    _activeHoveringPointerDevices.add(event.device);
    _dismissOtherTooltips();
    _scheduleShowTooltip(withDelay: Duration.zero);
  }

  void _handleMouseExit(PointerExitEvent event) {
    if (_activeHoveringPointerDevices.isEmpty) return;
    _activeHoveringPointerDevices.remove(event.device);
    if (_activeHoveringPointerDevices.isEmpty) {
      _scheduleDismissTooltip(withDelay: _hoverDismissDelay);
    }
  }

  bool _isPointInsideCard(Offset globalPosition) {
    final cardContext = _cardKey.currentContext;
    if (cardContext == null) return false;
    final renderObject = cardContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return false;
    final origin = renderObject.localToGlobal(Offset.zero);
    return (origin & renderObject.size).contains(globalPosition);
  }

  void _handleGlobalPointerEvent(PointerEvent event) {
    if (!mounted) return;
    if (_longPressRecognizer?.primaryPointer == event.pointer) {
      return;
    }
    if ((_backingController?.isDismissed ?? true) ||
        event is! PointerDownEvent) {
      return;
    }
    if (_isPointInsideCard(event.position)) {
      _pauseIdleTimerForInteraction();
      return;
    }
    _activeHoveringPointerDevices.clear();
    _scheduleDismissTooltip();
  }

  void _pauseIdleTimerForInteraction() {
    _isTouchingCard = true;
    _timer?.cancel();
    _timer = null;
  }

  void _resumeIdleTimerAfterInteraction() {
    _isTouchingCard = false;
    _restartIdleTimerIfNeeded();
  }

  void _restartIdleTimerIfNeeded() {
    if (!mounted) return;
    if (_activeHoveringPointerDevices.isNotEmpty || _isTouchingCard) {
      return;
    }
    if (!(_backingController?.isForwardOrCompleted ?? false)) return;
    _scheduleDismissTooltip(withDelay: _idleDismissDuration);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification ||
        notification is ScrollUpdateNotification) {
      _timer?.cancel();
      _timer = null;
    } else if (notification is ScrollEndNotification) {
      _restartIdleTimerIfNeeded();
    }
    return false;
  }

  EdgeInsets _resolveSafeInsets(BuildContext context) {
    final localViewPadding = MediaQuery.viewPaddingOf(context);
    final localPadding = MediaQuery.paddingOf(context);
    final overlayContext = Overlay.maybeOf(context)?.context;
    final overlayPadding = overlayContext != null
        ? MediaQuery.maybePaddingOf(overlayContext) ?? EdgeInsets.zero
        : EdgeInsets.zero;
    final overlayViewPadding = overlayContext != null
        ? MediaQuery.maybeViewPaddingOf(overlayContext) ?? EdgeInsets.zero
        : EdgeInsets.zero;

    return EdgeInsets.only(
      left: _max4(
        localViewPadding.left,
        localPadding.left,
        overlayPadding.left,
        overlayViewPadding.left,
      ),
      top: _max4(
        localViewPadding.top,
        localPadding.top,
        overlayPadding.top,
        overlayViewPadding.top,
      ),
      right: _max4(
        localViewPadding.right,
        localPadding.right,
        overlayPadding.right,
        overlayViewPadding.right,
      ),
      bottom: _max4(
        localViewPadding.bottom,
        localPadding.bottom,
        overlayPadding.bottom,
        overlayViewPadding.bottom,
      ),
    );
  }

  double _resolveBottomViewInset(BuildContext context) {
    final localBottom = MediaQuery.viewInsetsOf(context).bottom;
    final overlayContext = Overlay.maybeOf(context)?.context;
    final overlayBottom = overlayContext != null
        ? MediaQuery.maybeViewInsetsOf(overlayContext)?.bottom ?? 0.0
        : 0.0;
    return math.max(localBottom, overlayBottom);
  }

  static double _max4(double a, double b, double c, double d) {
    return math.max(math.max(a, b), math.max(c, d));
  }

  Rect _computeSafeRect(BuildContext context, Size overlaySize) {
    final insets = _resolveSafeInsets(context);
    final viewInsetBottom = _resolveBottomViewInset(context);
    const margin = AppSpacing.space200;

    final left = insets.left + margin;
    final top = insets.top + margin;
    final right = insets.right + margin;
    final bottom = math.max(insets.bottom, viewInsetBottom) + margin;

    final width = math.max(0.0, overlaySize.width - left - right);
    final height = math.max(0.0, overlaySize.height - top - bottom);
    return Rect.fromLTWH(left, top, width, height);
  }

  double _resolveCardMaxHeight(double safeHeight) {
    if (safeHeight <= 0) return 0;
    final requested = widget.maxHeight;
    if (requested != null) {
      return math.min(requested, safeHeight);
    }
    final adaptive = (safeHeight * _adaptiveHeightRatio).clamp(
      _minAdaptiveMaxHeight,
      _maxAdaptiveMaxHeight,
    );
    return math.min(adaptive, safeHeight);
  }

  bool _needsVerticalScroll({
    required BuildContext context,
    required String message,
    required TextStyle? style,
    required double maxTextWidth,
    required double maxTextHeight,
  }) {
    if (maxTextWidth <= 0 || maxTextHeight <= 0) return true;
    final painter = TextPainter(
      text: TextSpan(text: message, style: style),
      textAlign: TextAlign.start,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    try {
      painter.layout(maxWidth: maxTextWidth);
      return painter.height > maxTextHeight + 0.5;
    } finally {
      painter.dispose();
    }
  }

  Widget _buildTooltipOverlay(
    BuildContext context,
    OverlayChildLayoutInfo layoutInfo,
  ) {
    if (layoutInfo.childPaintTransform.determinant() == 0.0) {
      return const SizedBox.shrink();
    }

    final resolvedMessage = _resolveMessage();
    if (resolvedMessage.isEmpty) {
      return const SizedBox.shrink();
    }

    final target = MatrixUtils.transformPoint(
      layoutInfo.childPaintTransform,
      layoutInfo.childSize.center(Offset.zero),
    );

    final safeRect = _computeSafeRect(context, layoutInfo.overlaySize);
    final effectiveMaxWidth = math.min(widget.maxWidth, safeRect.width);
    final effectiveMaxHeight = _resolveCardMaxHeight(safeRect.height);

    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final isDark = colorScheme.brightness == Brightness.dark;
    final cardColor = isDark
        ? colorScheme.surfaceContainerHigh
        : colorScheme.surface;
    final tooltipTextStyle = context.textTheme.bodySmall
        ?.withWeight(FontWeight.w600)
        .withColor(extendedColors.textPrimary);

    const horizontalChrome =
        (AppSpacing.space200 * 2) +
        (_cardBorderWidth * 2) +
        _accentBarWidth +
        AppSpacing.space100;
    const verticalChrome = (AppSpacing.space150 * 2) + (_cardBorderWidth * 2);

    final maxTextWidth = math.max(0.0, effectiveMaxWidth - horizontalChrome);
    final maxTextHeight = math.max(0.0, effectiveMaxHeight - verticalChrome);

    final isScrollable = _needsVerticalScroll(
      context: context,
      message: resolvedMessage,
      style: tooltipTextStyle,
      maxTextWidth: maxTextWidth,
      maxTextHeight: maxTextHeight,
    );

    final textWidget = Text(
      resolvedMessage,
      style: tooltipTextStyle,
      textAlign: TextAlign.start,
    );

    final Widget textContent = isScrollable
        ? NotificationListener<ScrollNotification>(
            onNotification: _handleScrollNotification,
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: true,
              removeTop: true,
              removeRight: true,
              removeBottom: true,
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                thickness: _scrollbarThickness,
                radius: const Radius.circular(AppRadius.full),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(right: AppSpacing.space150),
                  child: textWidget,
                ),
              ),
            ),
          )
        : textWidget;

    final Widget card = Listener(
      onPointerDown: (_) => _pauseIdleTimerForInteraction(),
      onPointerUp: (_) => _resumeIdleTimerAfterInteraction(),
      onPointerCancel: (_) => _resumeIdleTimerAfterInteraction(),
      child: MouseRegion(
        onEnter: _handleMouseEnter,
        onExit: _handleMouseExit,
        child: FadeTransition(
          opacity: _overlayAnimation,
          child: DecoratedBox(
            key: _cardKey,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: AppRadius.mediumBorder,
              border: Border.all(
                color: colorScheme.outline,
                width: _cardBorderWidth,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colorScheme.shadow.withValues(
                    alpha: isDark ? 0.35 : 0.16,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: colorScheme.shadow.withValues(
                    alpha: isDark ? 0.2 : 0.06,
                  ),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: AppRadius.mediumBorder,
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space200,
                  vertical: AppSpacing.space150,
                ),
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.fullBorder,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              extendedColors.gradientSecondary,
                              colorScheme.secondary,
                            ],
                          ),
                        ),
                        child: const SizedBox(width: _accentBarWidth),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: _accentBarWidth + AppSpacing.space100,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxTextHeight),
                        child: textContent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final Widget positioned = Positioned.fill(
      child: ExcludeSemantics(
        child: CustomSingleChildLayout(
          delegate: _SafeAreaTooltipPositionDelegate(
            target: target,
            safeRect: safeRect,
            maxWidth: effectiveMaxWidth,
            maxHeight: effectiveMaxHeight,
            verticalOffset: AppSpacing.space100,
            preferBelow: widget.preferBelow,
          ),
          child: card,
        ),
      ),
    );

    return SelectionContainer.maybeOf(context) == null
        ? positioned
        : SelectionContainer.disabled(child: positioned);
  }

  @override
  Widget build(BuildContext context) {
    final resolvedMessage = _resolveMessage();
    final tooltipVisible = TooltipVisibility.of(context);
    if (resolvedMessage.isEmpty || !tooltipVisible) {
      _isOverflowing = false;
      return widget.child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth) {
          _isOverflowing = false;
          return widget.child;
        }

        final overflows = _didTextOverflow(context, constraints.maxWidth);
        _isOverflowing = overflows;

        if (!overflows) {
          if (_backingController?.isForwardOrCompleted ?? false) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && !_isOverflowing) {
                _scheduleDismissTooltip();
              }
            });
          }
          return widget.child;
        }

        return OverlayPortal.overlayChildLayoutBuilder(
          controller: _overlayController,
          overlayChildBuilder: _buildTooltipOverlay,
          child: MouseRegion(
            onEnter: _handleMouseEnter,
            onExit: _handleMouseExit,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: _handlePointerDown,
              child: widget.child,
            ),
          ),
        );
      },
    );
  }

  bool _didTextOverflow(BuildContext context, double maxLayoutWidth) {
    final defaultTextStyle = DefaultTextStyle.of(context);
    var effectiveStyle = widget.child.style;
    if (effectiveStyle == null || effectiveStyle.inherit) {
      effectiveStyle = defaultTextStyle.style.merge(widget.child.style);
    }

    final effectiveMaxLines =
        widget.child.maxLines ?? defaultTextStyle.maxLines;
    final effectiveSoftWrap =
        widget.child.softWrap ?? defaultTextStyle.softWrap;
    if (effectiveMaxLines == null && effectiveSoftWrap) {
      return false;
    }

    final effectiveOverflow =
        widget.child.overflow ??
        effectiveStyle.overflow ??
        defaultTextStyle.overflow;
    final plainText = widget.child.data ?? widget.child.textSpan?.toPlainText();
    if (plainText == null || plainText.isEmpty) {
      return false;
    }

    final painter = TextPainter(
      text: TextSpan(text: plainText, style: effectiveStyle),
      textAlign:
          widget.child.textAlign ??
          defaultTextStyle.textAlign ??
          TextAlign.start,
      textDirection: widget.child.textDirection ?? Directionality.of(context),
      textScaler: widget.child.textScaler ?? MediaQuery.textScalerOf(context),
      maxLines: effectiveMaxLines ?? 1,
      ellipsis: effectiveOverflow == TextOverflow.ellipsis ? '\u2026' : null,
      locale: widget.child.locale ?? Localizations.maybeLocaleOf(context),
      strutStyle: widget.child.strutStyle,
      textWidthBasis:
          widget.child.textWidthBasis ?? defaultTextStyle.textWidthBasis,
      textHeightBehavior:
          widget.child.textHeightBehavior ??
          defaultTextStyle.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
    );

    try {
      if (!effectiveSoftWrap && effectiveMaxLines == null) {
        painter.layout();
        return painter.width > maxLayoutWidth;
      }
      painter.layout(maxWidth: maxLayoutWidth);
      return painter.didExceedMaxLines;
    } finally {
      painter.dispose();
    }
  }
}

class _SafeAreaTooltipPositionDelegate extends SingleChildLayoutDelegate {
  _SafeAreaTooltipPositionDelegate({
    required this.target,
    required this.safeRect,
    required this.maxWidth,
    required this.maxHeight,
    required this.verticalOffset,
    required this.preferBelow,
  });

  final Offset target;
  final Rect safeRect;
  final double maxWidth;
  final double maxHeight;
  final double verticalOffset;
  final bool preferBelow;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final boundedWidth = math.min(maxWidth, constraints.maxWidth);
    final boundedHeight = math.min(maxHeight, constraints.maxHeight);
    final minHeight = math.min(AppSpacing.space400, boundedHeight);
    return BoxConstraints(
      minHeight: minHeight,
      maxWidth: boundedWidth,
      maxHeight: boundedHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final localOffset = positionDependentBox(
      size: safeRect.size,
      childSize: childSize,
      target: target - safeRect.topLeft,
      verticalOffset: verticalOffset,
      preferBelow: preferBelow,
      margin: 0,
    );
    return safeRect.topLeft + localOffset;
  }

  @override
  bool shouldRelayout(_SafeAreaTooltipPositionDelegate oldDelegate) {
    return target != oldDelegate.target ||
        safeRect != oldDelegate.safeRect ||
        maxWidth != oldDelegate.maxWidth ||
        maxHeight != oldDelegate.maxHeight ||
        verticalOffset != oldDelegate.verticalOffset ||
        preferBelow != oldDelegate.preferBelow;
  }
}

@AppPreview(
  group: 'Core Widgets',
  name: 'AppOverflowTooltip',
  size: Size(260, 140),
)
Widget previewAppOverflowTooltip() {
  return const Padding(
    padding: EdgeInsets.all(AppSpacing.space200),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppOverflowTooltip(
          child: Text(
            'Short Label',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(height: AppSpacing.space150),
        AppOverflowTooltip(
          child: Text(
            'Extremely long descriptive label demonstrating overflow detection and floating tooltip overlay',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}
