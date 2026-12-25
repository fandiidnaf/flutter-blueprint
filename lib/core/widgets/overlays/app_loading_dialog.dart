import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_staggered_dots_wave.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Handle representing a single active [AppLoadingDialog] route.
///
/// Uses [NavigatorState.removeRoute] on its exact [RawDialogRoute] instance
/// instead of `Navigator.pop()` so closing never pops an unrelated route pushed
/// during a redirect (e.g., login or logout navigation).
final class AppLoadingDialogHandle {
  AppLoadingDialogHandle._({
    required this._navigator,
    required this._route,
  });

  final NavigatorState _navigator;
  final RawDialogRoute<void> _route;
  bool _closed = false;

  bool get isClosed => _closed;

  /// Idempotently removes this dialog route if it is still active.
  void close() {
    if (_closed) return;
    _closed = true;
    try {
      if (_route.isActive) {
        _navigator.removeRoute(_route);
      }
    } catch (_) {
      // Navigator may already have been disposed during app teardown.
    }
  }
}

/// Pushes a non-dismissible Material 3 blocking loading dialog and returns an
/// [AppLoadingDialogHandle] to close that exact route safely.
///
/// Prefer [runWithAppLoadingDialog] for imperative async actions and
/// [AppLoadingDialogListener] for Bloc/Cubit `isSubmitting`-style states.
AppLoadingDialogHandle showAppLoadingDialog(
  BuildContext context, {
  String? message,
  String routeName = 'AppLoadingDialog',
  bool useRootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final resolvedMessage = message ?? context.l10n.commonLoadingMessage;
  final duration = AppMotion.resolveDuration(context, AppMotion.fast);
  final barrierColor = context.colorScheme.scrim;
  final barrierLabel = MaterialLocalizations.of(context).modalBarrierDismissLabel;

  final route = RawDialogRoute<void>(
    barrierDismissible: false,
    barrierLabel: barrierLabel,
    barrierColor: barrierColor,
    transitionDuration: duration,
    settings: RouteSettings(name: routeName),
    pageBuilder: (dialogContext, _, _) => AppLoadingDialog(
      message: resolvedMessage,
    ),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.emphasizedDecelerate,
        reverseCurve: AppMotion.emphasizedAccelerate,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );

  navigator.push(route);
  return AppLoadingDialogHandle._(navigator: navigator, route: route);
}

/// Runs [action] while displaying a non-dismissible [AppLoadingDialog],
/// guaranteeing the exact dialog route is closed even if [action] throws.
Future<T> runWithAppLoadingDialog<T>(
  BuildContext context, {
  required Future<T> Function() action,
  String? message,
  String routeName = 'AppLoadingDialog',
  bool useRootNavigator = true,
}) async {
  final handle = showAppLoadingDialog(
    context,
    message: message,
    routeName: routeName,
    useRootNavigator: useRootNavigator,
  );
  try {
    return await action();
  } finally {
    handle.close();
  }
}

/// Declarative widget that shows a non-dismissible [AppLoadingDialog] while
/// [isLoading] is `true` and cleans up its exact route automatically on state
/// change or widget disposal (safe during immediate route redirects).
class AppLoadingDialogListener extends StatefulWidget {
  const AppLoadingDialogListener({
    required this.isLoading,
    required this.child,
    this.message,
    this.routeName = 'AppLoadingDialog',
    this.useRootNavigator = true,
    super.key,
  });

  final bool isLoading;
  final Widget child;
  final String? message;
  final String routeName;
  final bool useRootNavigator;

  @override
  State<AppLoadingDialogListener> createState() =>
      _AppLoadingDialogListenerState();
}

class _AppLoadingDialogListenerState extends State<AppLoadingDialogListener> {
  AppLoadingDialogHandle? _handle;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    if (widget.isLoading) {
      _scheduleSync();
    }
  }

  @override
  void didUpdateWidget(covariant AppLoadingDialogListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading) {
      _scheduleSync();
    }
  }

  void _scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      _syncDialog();
    });
  }

  void _syncDialog() {
    if (widget.isLoading) {
      if (_handle != null) return;
      _handle = showAppLoadingDialog(
        context,
        message: widget.message,
        routeName: widget.routeName,
        useRootNavigator: widget.useRootNavigator,
      );
      return;
    }

    final active = _handle;
    _handle = null;
    active?.close();
  }

  @override
  void dispose() {
    final active = _handle;
    _handle = null;
    active?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Non-dismissible Material 3 loading dialog blocking taps and system Back.
class AppLoadingDialog extends StatelessWidget {
  const AppLoadingDialog({this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final resolvedMessage = message ?? context.l10n.commonLoadingMessage;

    return PopScope(
      canPop: false,
      child: Center(
        child: Material(
          color: colorScheme.surface,
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.largeBorder,
          ),
          child: Semantics(
            liveRegion: true,
            container: true,
            label: resolvedMessage,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 160, maxWidth: 280),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space300,
                  vertical: AppSpacing.space250,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AppStaggeredDotsWave(
                      size: AppSpacing.space500,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: AppSpacing.space200),
                    Text(
                      resolvedMessage,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyMedium?.withColor(
                        extendedColors.textPrimary,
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
  }
}

@AppPreview(
  group: 'Core Overlays',
  name: 'AppLoadingDialog (Light)',
  size: Size(360, 220),
)
Widget previewAppLoadingDialog() {
  return const Center(
    child: AppLoadingDialog(message: 'Please wait...'),
  );
}
