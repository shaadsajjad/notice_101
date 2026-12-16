import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/core/links/open_link.dart';
import 'package:notice_101/features/notices/presentation/widgets/action_snack_bar.dart';

/// Opens a notice's link in the browser.
class AttachmentChip extends ConsumerWidget {
  const new({required this.url, super.key});

  final String url;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final succeeded = await ref.read(openLinkProvider)(url);
    if (succeeded || !context.mounted) return;

    showRetrySnackBar(
      context,
      message: context.tr(LocaleKeys.notices_attachment_failed),
      onRetry: () {
        if (context.mounted) unawaited(_open(context, ref));
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ActionChip(
      avatar: Icon(
        Icons.attach_file,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
      label: Text(context.tr(LocaleKeys.notices_attachment_label)),
      onPressed: () => _open(context, ref),
    );
  }
}
