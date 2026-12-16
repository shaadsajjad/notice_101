import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/unread_badge.dart';

import '../../../helpers/fake_notices_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeNoticesRepository repository;

  setUp(() {
    repository = FakeNoticesRepository([
      buildNotice('a'),
      buildNotice('b', isRead: true),
      buildNotice('c', category: NoticeCategory.classes),
    ]);
  });

  Finder badge(String count) =>
      find.descendant(of: find.byType(UnreadBadge), matching: find.text(count));

  Future<void> swipe(WidgetTester tester, String title) async {
    await tester.drag(find.text(title), const Offset(500, 0));
    await tester.pumpAndSettle();
  }

  Future<void> pullToRefresh(WidgetTester tester) async {
    await tester.fling(find.text('Title a'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the skeleton until the notices arrive', (tester) async {
    repository.pending = Completer<void>();
    await pumpApp(tester, repository);
    expect(find.byType(NoticesSkeleton), findsOneWidget);

    repository.pending!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(NoticesSkeleton), findsNothing);
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('2 h ago · Classes'), findsOneWidget);
  });

  testWidgets('unread notices have a label, a bold title and a count', (
    tester,
  ) async {
    await pumpApp(tester, repository);

    FontWeight? weightOf(String title) =>
        tester.widget<Text>(find.text(title)).style?.fontWeight;

    expect(find.text('New'), findsNWidgets(2));
    expect(badge('2'), findsOneWidget);
    expect(weightOf('Title a'), FontWeight.w700);
    expect(weightOf('Title b'), FontWeight.w400);
  });

  testWidgets('the Unread chip hides read notices', (tester) async {
    await pumpApp(tester, repository);

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Title b'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Title b'), findsOneWidget);
  });

  testWidgets('the Unread chip says so when everything is read', (
    tester,
  ) async {
    repository.notices = [buildNotice('a', isRead: true)];
    await pumpApp(tester, repository);
    expect(find.byType(UnreadBadge), findsNothing);

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
  });

  testWidgets('shows the empty view when there are no notices', (tester) async {
    repository.notices = [];
    await pumpApp(tester, repository);

    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.text('Unread'), findsNothing);
  });

  testWidgets('Retry on the error view shows the skeleton, then the list', (
    tester,
  ) async {
    repository.failLoads = true;
    await pumpApp(tester, repository);
    expect(find.text("Couldn't load notices"), findsOneWidget);

    // The error stays until the user acts.
    await tester.pump(const Duration(minutes: 1));
    expect(repository.loadCount, 1);

    repository
      ..failLoads = false
      ..pending = Completer<void>();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(NoticesSkeleton), findsOneWidget);

    repository.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('pull to refresh shows new notices', (tester) async {
    await pumpApp(tester, repository);

    repository.notices = [buildNotice('d'), ...repository.notices];
    await pullToRefresh(tester);

    expect(find.text('Title d'), findsOneWidget);
    expect(badge('3'), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the list and offers Retry', (
    tester,
  ) async {
    await pumpApp(tester, repository);

    repository.failLoads = true;
    await pullToRefresh(tester);
    expect(find.text("Couldn't refresh notices"), findsOneWidget);
    expect(find.text('Title a'), findsOneWidget);

    repository
      ..failLoads = false
      ..notices = [buildNotice('d')];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Title d'), findsOneWidget);
  });

  testWidgets('the debug menu reloads from the skeleton', (tester) async {
    await pumpApp(tester, repository);

    repository
      ..failLoads = true
      ..pending = Completer<void>();
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reload and fail once'));
    await tester.pump();
    expect(find.byType(NoticesSkeleton), findsOneWidget);
    expect(find.byType(UnreadBadge), findsNothing);

    repository.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.byType(UnreadBadge), findsNothing);
  });

  testWidgets('shows how long ago each notice was published', (tester) async {
    repository.notices = [
      buildNotice('a', publishedAt: DateTime(2026, 12, 15, 19, 59, 30)),
      buildNotice('b', publishedAt: DateTime(2026, 12, 15, 19, 15)),
      buildNotice('c', publishedAt: DateTime(2026, 12, 14, 23)),
      buildNotice('d', publishedAt: DateTime(2026, 12, 12, 14)),
      buildNotice('e', publishedAt: DateTime(2026, 12, 7, 9)),
    ];
    await pumpApp(tester, repository);

    for (final time in [
      'Just now',
      '45 min ago',
      'Yesterday',
      'Sat',
      '7 Dec',
    ]) {
      expect(find.text('$time · Exams'), findsOneWidget);
    }
  });

  testWidgets('uses Bangla text and digits', (tester) async {
    await pumpApp(tester, repository, locale: AppLocalization.bangla);

    expect(find.text('শিরোনাম a'), findsOneWidget);
    expect(find.text('২ ঘণ্টা আগে · ক্লাস'), findsOneWidget);
    expect(badge('২'), findsOneWidget);
  });

  testWidgets('tapping opens a notice in place and marks it read', (
    tester,
  ) async {
    repository.pendingSave = Completer<void>();
    await pumpApp(tester, repository);
    expect(find.text('Body a'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pump();

    // The save is still running, but the screen has already changed.
    expect(find.text('Body a'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(badge('1'), findsOneWidget);

    repository.pendingSave!.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('Body a'), findsNothing);
    expect(repository.saves, ['read a']);
  });

  testWidgets('a failed save turns the notice unread and Retry fixes it', (
    tester,
  ) async {
    repository.failSaves = true;
    await pumpApp(tester, repository);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(badge('2'), findsOneWidget);
    // The user can keep reading.
    expect(find.text('Body a'), findsOneWidget);

    repository.failSaves = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(badge('1'), findsOneWidget);
    expect(find.text("Couldn't mark as read"), findsNothing);
  });

  testWidgets('the snackbar goes away by itself', (tester) async {
    repository.failSaves = true;
    await pumpApp(tester, repository);
    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsNothing);
  });

  testWidgets('Mark all read rolls back on failure, then Retry works', (
    tester,
  ) async {
    repository.failSaves = true;
    await pumpApp(tester, repository);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark all as read"), findsOneWidget);
    expect(badge('2'), findsOneWidget);

    repository.failSaves = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byType(UnreadBadge), findsNothing);
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Mark all read'),
    );
    expect(button.enabled, isFalse);
  });

  testWidgets('with the Unread chip, an opened notice stays until closed', (
    tester,
  ) async {
    await pumpApp(tester, repository);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('Body a'), findsOneWidget);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsNothing);
    expect(find.text('Title c'), findsOneWidget);
  });

  testWidgets('a category chip shows only its notices', (tester) async {
    await pumpApp(tester, repository);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Classes'));
    await tester.pumpAndSettle();
    expect(find.text('Title c'), findsOneWidget);
    expect(find.text('Title a'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Exams'));
    await tester.pumpAndSettle();
    expect(find.text('Title c'), findsNothing);
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Title b'), findsOneWidget);
  });

  testWidgets('a category without notices says so', (tester) async {
    await pumpApp(tester, repository);

    await tester.tap(find.widgetWithText(ChoiceChip, 'General'));
    await tester.pumpAndSettle();

    expect(find.text('No notices here yet'), findsOneWidget);
    expect(find.text("You're all caught up"), findsNothing);
  });

  testWidgets('swiping marks a notice read, and Undo puts it back', (
    tester,
  ) async {
    await pumpApp(tester, repository);

    await swipe(tester, 'Title a');
    expect(find.text('Marked as read'), findsOneWidget);
    expect(badge('1'), findsOneWidget);
    // The card slides back and stays closed.
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Body a'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(badge('2'), findsOneWidget);
    expect(repository.saves, ['read a', 'unread a']);
  });

  testWidgets('swiping a read notice marks it unread', (tester) async {
    await pumpApp(tester, repository);

    await swipe(tester, 'Title b');

    expect(find.text('Marked as unread'), findsOneWidget);
    expect(badge('3'), findsOneWidget);
  });

  testWidgets('a short drag changes nothing', (tester) async {
    await pumpApp(tester, repository);

    await tester.drag(find.text('Title a'), const Offset(100, 0));
    await tester.pumpAndSettle();

    expect(repository.saves, isEmpty);
    expect(badge('2'), findsOneWidget);
  });

  testWidgets('a failed swipe rolls back and offers Retry', (tester) async {
    repository.failSaves = true;
    await pumpApp(tester, repository);

    await swipe(tester, 'Title b');
    expect(find.text("Couldn't mark as unread"), findsOneWidget);
    expect(badge('2'), findsOneWidget);

    repository.failSaves = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(badge('3'), findsOneWidget);
  });

  testWidgets('with the Unread chip, a swiped notice leaves and Undo '
      'brings it back', (tester) async {
    await pumpApp(tester, repository);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    await swipe(tester, 'Title a');
    expect(find.text('Title a'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('a screen reader can mark a notice without swiping', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, repository);

    tester.semantics.customAction(
      find.semantics.byLabel(RegExp('Title a')),
      const CustomSemanticsAction(label: 'Mark as read'),
    );
    await tester.pumpAndSettle();

    expect(repository.saves, ['read a']);
    semantics.dispose();
  });

  testWidgets('the attachment chip opens the link, not the notice', (
    tester,
  ) async {
    const url = 'https://example.com/routine.pdf';
    repository.notices = [
      buildNotice('a', attachmentUrl: url),
      buildNotice('b'),
    ];
    final opened = <String>[];
    var canOpen = false;
    await pumpApp(
      tester,
      repository,
      openLink: (url) async {
        opened.add(url);
        return canOpen;
      },
    );
    expect(find.text('Attachment'), findsOneWidget);

    await tester.tap(find.text('Attachment'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't open the attachment"), findsOneWidget);

    canOpen = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(opened, [url, url]);
    expect(find.text("Couldn't open the attachment"), findsNothing);
    expect(find.text('Body a'), findsNothing);
    expect(repository.saves, isEmpty);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    repository.notices.add(buildNotice('d', attachmentUrl: 'https://x.com'));

    for (final locale in AppLocalization.supportedLocales) {
      await pumpApp(tester, repository, locale: locale);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
