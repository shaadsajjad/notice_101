import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/router/app_router.dart';
import 'package:notice_101/app/theme/app_theme.dart';

/// The app root: connects the router, themes and translations.
class NoticeApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.tr(LocaleKeys.app_title),
      debugShowCheckedModeBanner: false,
      // Light or dark follows the phone's setting (ThemeMode.system).
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: ref.watch(appRouterProvider),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: AppLocalization.delegates(context),
    );
  }
}
