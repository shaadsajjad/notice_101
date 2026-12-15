import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';

/// Tells the user something failed, in plain words, and offers Retry.
void showRetrySnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onRetry,
}) {
  ScaffoldMessenger.of(context)
    // Only the latest problem is shown, not a queue of old ones.
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        // A snackbar with an action otherwise stays until it is dismissed.
        persist: false,
        action: SnackBarAction(
          label: context.tr(LocaleKeys.notices_save_failed_retry),
          onPressed: onRetry,
        ),
      ),
    );
}
