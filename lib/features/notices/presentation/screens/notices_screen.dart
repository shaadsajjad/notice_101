import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/mark_all_read_button.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_menu.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_message.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/unread_badge.dart';

/// The app's only screen. Shows the skeleton, the error view or the list.
class NoticesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesControllerProvider);
    // Riverpod keeps the old value during a reload or after an error, so the
    // count is read only while the list itself is on screen.
    final unreadCount = switch (notices) {
      AsyncData(:final value) => value.unreadCount,
      _ => 0,
    };

    return Scaffold(
      appBar: AppBar(
        // Shrinks to fit when large text leaves little room for the title.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              Text(context.tr(LocaleKeys.notices_title)),
              if (unreadCount > 0) ...[
                const SizedBox(width: AppSpacing.sm),
                UnreadBadge(count: unreadCount),
              ],
            ],
          ),
        ),
        actions: [
          if (notices case AsyncData(:final value)
              when value.notices.isNotEmpty)
            MarkAllReadButton(isEnabled: unreadCount > 0),
          const NoticesMenu(),
        ],
      ),
      body: switch (notices) {
        AsyncData(:final value) => NoticesList(board: value),
        AsyncError() => NoticesMessage.error(
          onRetry: () =>
              unawaited(ref.read(noticesControllerProvider.notifier).reload()),
        ),
        AsyncLoading() => const NoticesSkeleton(),
      },
    );
  }
}
