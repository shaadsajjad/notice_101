import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

/// Makes the mock API fail once, to show the error state. Debug builds only.
class DebugMenu extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(noticesControllerProvider).isLoading;

    return PopupMenuButton<void>(
      icon: const Icon(Icons.bug_report_outlined),
      tooltip: context.tr(LocaleKeys.debug_title),
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: !isLoading,
          onTap: () {
            ref.read(mockApiSettingsProvider).failNextLoad = true;
            unawaited(ref.read(noticesControllerProvider.notifier).reload());
          },
          child: Text(context.tr(LocaleKeys.debug_fail_next_load)),
        ),
      ],
    );
  }
}
