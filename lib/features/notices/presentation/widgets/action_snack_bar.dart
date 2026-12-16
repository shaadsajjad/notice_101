import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';

/// Tells the user something failed, in plain words, and offers Retry.
void showRetrySnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onRetry,
}) => _show(
  context,
  message: message,
  actionLabel: context.tr(LocaleKeys.notices_save_failed_retry),
  onAction: onRetry,
);

/// Confirms what a swipe did and offers Undo.
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) => _show(
  context,
  message: message,
  actionLabel: context.tr(LocaleKeys.notices_marked_undo),
  onAction: onUndo,
);

void _show(
  BuildContext context, {
  required String message,
  required String actionLabel,
  required VoidCallback onAction,
}) {
  ScaffoldMessenger.of(context)
    // Only the latest message is shown, not a queue of old ones.
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        // A snackbar with an action otherwise stays until it is dismissed.
        persist: false,
        action: SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}
