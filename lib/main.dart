import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/localization/app_localization.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      path: AppLocalization.path,
      supportedLocales: AppLocalization.supportedLocales,
      fallbackLocale: AppLocalization.english,
      child: const ProviderScope(child: NoticeApp()),
    ),
  );
}
