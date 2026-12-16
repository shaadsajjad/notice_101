import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/action_snack_bar.dart';

/// Marks every notice as read. Disabled when there is nothing unread.
class MarkAllReadButton extends ConsumerWidget {
  const new({required this.isEnabled, super.key});

  final bool isEnabled;

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final succeeded = await ref
        .read(noticesControllerProvider.notifier)
        .markAllRead();
    if (succeeded || !context.mounted) return;

    showRetrySnackBar(
      context,
      message: context.tr(LocaleKeys.notices_save_failed_all),
      onRetry: () {
        if (context.mounted) unawaited(_markAllRead(context, ref));
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The app bar limits how much its title grows with large text. The button
    // follows the same limit, so both still fit.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: TextButton(
        onPressed: isEnabled ? () => _markAllRead(context, ref) : null,
        child: Text(context.tr(LocaleKeys.notices_mark_all_read)),
      ),
    );
  }
}
