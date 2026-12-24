import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/widgets/overlays/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Displays an exit confirmation [AppDialog] using [AppDialogTone.primary]
/// (neutral/non-destructive exit).
///
/// When confirmed, invokes [onConfirmExit] if provided, otherwise calls
/// [SystemNavigator.pop].
Future<bool> showAppExitConfirmationDialog(
  BuildContext context, {
  VoidCallback? onConfirmExit,
  String routeName = 'AppExitConfirmationDialog',
}) async {
  final l10n = context.l10n;
  final confirmed = await showAppConfirmDialog(
    context,
    routeName: routeName,
    barrierDismissible: true,
    tone: AppDialogTone.primary,
    icon: Icons.exit_to_app_rounded,
    title: l10n.exitAppTitle,
    message: l10n.exitAppMessage(appName: l10n.appTitle),
    cancelLabel: l10n.exitAppCancel,
    confirmLabel: l10n.exitAppConfirm,
  );

  if (!confirmed) return false;

  if (onConfirmExit != null) {
    onConfirmExit();
  } else {
    unawaited(SystemNavigator.pop());
  }
  return true;
}
