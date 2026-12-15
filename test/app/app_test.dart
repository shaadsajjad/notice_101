import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_notices_repository.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets('switches the screen from English to Bangla', (tester) async {
    await pumpApp(tester, FakeNoticesRepository([]));
    expect(find.text('Notices'), findsOneWidget);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Switch to Bangla'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the title at title size', (tester) async {
    await pumpApp(tester, FakeNoticesRepository([]));

    final title = tester.renderObject<RenderParagraph>(find.text('Notices'));
    expect(title.text.style?.fontSize, 22);
  });

  testWidgets('follows the phone dark mode setting', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpApp(tester, FakeNoticesRepository([]));

    final context = tester.element(find.text('Notices'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
