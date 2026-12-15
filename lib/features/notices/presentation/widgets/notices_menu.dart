import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

/// The ⋮ menu: the language switch and, in debug builds only, the switches
/// that make the mock API fail once.
class NoticesMenu extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<void>(
      tooltip: context.tr(LocaleKeys.app_more),
      itemBuilder: (_) => [
        PopupMenuItem(
          // easy_localization saves the choice.
          onTap: () => context.setLocale(
            context.locale == AppLocalization.english
                ? AppLocalization.bangla
                : AppLocalization.english,
          ),
          child: Text(context.tr(LocaleKeys.app_switch_language)),
        ),
        if (kDebugMode) ..._debugItems(context, ref),
      ],
    );
  }

  List<PopupMenuEntry<void>> _debugItems(BuildContext context, WidgetRef ref) {
    final settings = ref.read(mockApiSettingsProvider);

    return [
      const PopupMenuDivider(),
      PopupMenuItem(
        enabled: !ref.read(noticesControllerProvider).isLoading,
        onTap: () {
          settings.failNextLoad = true;
          unawaited(ref.read(noticesControllerProvider.notifier).reload());
        },
        child: Text(context.tr(LocaleKeys.debug_fail_next_load)),
      ),
      // Ticked until a save has failed. Tap again to cancel.
      CheckedPopupMenuItem(
        checked: settings.failNextSave,
        onTap: () => settings.failNextSave = !settings.failNextSave,
        child: Text(context.tr(LocaleKeys.debug_fail_next_save)),
      ),
    ];
  }
}
