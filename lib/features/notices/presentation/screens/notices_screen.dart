import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/debug_menu.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_list.dart';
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
        title: Row(
          children: [
            Flexible(child: Text(context.tr(LocaleKeys.notices_title))),
            if (unreadCount > 0) ...[
              const SizedBox(width: AppSpacing.sm),
              UnreadBadge(count: unreadCount),
            ],
          ],
        ),
        actions: const [if (kDebugMode) DebugMenu(), _LanguageButton()],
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

/// Switches between English and Bangla. easy_localization saves the choice.
class _LanguageButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final isEnglish = context.locale == AppLocalization.english;

    return IconButton(
      icon: const Icon(Icons.translate),
      tooltip: context.tr(LocaleKeys.app_switch_language),
      onPressed: () => context.setLocale(
        isEnglish ? AppLocalization.bangla : AppLocalization.english,
      ),
    );
  }
}
