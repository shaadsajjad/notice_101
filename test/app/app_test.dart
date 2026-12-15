import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  // Translations are read from real asset files, which needs real async.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        path: AppLocalization.path,
        supportedLocales: AppLocalization.supportedLocales,
        fallbackLocale: AppLocalization.english,
        startLocale: AppLocalization.english,
        child: const ProviderScope(child: NoticeApp()),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('switches the screen from English to Bangla', (tester) async {
    await _pumpApp(tester);
    expect(find.text('Notices'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byIcon(Icons.translate));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the title at title size', (tester) async {
    await _pumpApp(tester);

    final title = tester.renderObject<RenderParagraph>(find.text('Notices'));
    expect(title.text.style?.fontSize, 22);
  });

  testWidgets('follows the phone dark mode setting', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await _pumpApp(tester);

    final context = tester.element(find.text('Notices'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
