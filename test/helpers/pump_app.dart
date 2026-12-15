import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/di/notices_providers.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the whole app with a fake [repository].
Future<void> pumpApp(
  WidgetTester tester,
  NoticesRepository repository, {
  Locale locale = AppLocalization.english,
}) async {
  // Translations are read from real asset files, which needs real async.
  await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(
      EasyLocalization(
        path: AppLocalization.path,
        supportedLocales: AppLocalization.supportedLocales,
        fallbackLocale: AppLocalization.english,
        startLocale: locale,
        child: ProviderScope(
          overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
          child: const NoticeApp(),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  // Not pumpAndSettle: the skeleton never stops pulsing.
  await tester.pump();
  await tester.pump();
}
