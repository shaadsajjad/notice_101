import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/network/mock_api_adapter.dart';
import 'package:notice_101/core/network/mock_api_settings.dart';
import 'package:notice_101/features/notices/data/notices_api.dart';
import 'package:notice_101/features/notices/data/notices_repository_impl.dart';
import 'package:notice_101/features/notices/data/read_flags_store.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

extension on NoticeBoard {
  Iterable<String> get unreadIds =>
      notices.where((notice) => !notice.isRead).map((notice) => notice.id);
}

void main() {
  late MockApiSettings settings;

  /// Each call is a fresh app start: the mock server forgets its read flags
  /// and only the phone's storage is kept.
  NoticesRepository startApp({Future<String> Function()? loadJson}) {
    final dio = Dio()
      ..httpClientAdapter = MockApiAdapter(
        settings: settings,
        loadJson:
            loadJson ?? () => File('assets/mock/notices.json').readAsString(),
        isOnline: () async => true,
      );
    return NoticesRepositoryImpl(
      NoticesApi(dio),
      ReadFlagsStore(SharedPreferencesAsync()),
    );
  }

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    settings = MockApiSettings(
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
  });

  test('loads all notices, newest first', () async {
    final board = await startApp().getNotices();

    final dates = board.notices.map((notice) => notice.publishedAt).toList();
    expect(board.notices, hasLength(12));
    expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
    expect(board.serverTime, DateTime(2026, 12, 15, 20));
  });

  test('reads every field of a notice', () async {
    final board = await startApp().getNotices();

    final notice = board.notices.firstWhere((notice) => notice.id == 'n_006');
    expect(notice.category, NoticeCategory.exams);
    expect(notice.titleEn, 'Exam routine published');
    expect(notice.titleBn, 'পরীক্ষার রুটিন প্রকাশিত হয়েছে');
    expect(notice.publishedAt, DateTime(2026, 12, 15, 18));
    expect(notice.isRead, isFalse);
    expect(notice.attachmentUrl, 'https://example.com/exam-routine.pdf');
  });

  test('a read notice stays read after an app restart', () async {
    await startApp().markRead('n_001');

    final board = await startApp().getNotices();

    expect(board.unreadIds, isNot(contains('n_001')));
    expect(board.unreadIds, contains('n_003'));
  });

  test('mark all read stays after an app restart', () async {
    final repository = startApp();
    final board = await repository.getNotices();

    await repository.markAllRead(board.notices.map((notice) => notice.id));

    expect((await startApp().getNotices()).unreadIds, isEmpty);
  });

  test('a notice marked unread stays unread after an app restart', () async {
    // The server starts n_002 as read, so the saved change must win.
    await startApp().markUnread('n_002');
    expect((await startApp().getNotices()).unreadIds, contains('n_002'));

    await startApp().markRead('n_002');
    expect((await startApp().getNotices()).unreadIds, isNot(contains('n_002')));
  });

  test('two saves at the same time are both kept', () async {
    final repository = startApp();

    await Future.wait([
      repository.markRead('n_001'),
      repository.markRead('n_003'),
    ]);

    final unread = (await startApp().getNotices()).unreadIds;
    expect(unread, isNot(contains('n_001')));
    expect(unread, isNot(contains('n_003')));
  });

  test('a failed save changes nothing, and trying again works', () async {
    final repository = startApp();
    settings.failNextSave = true;

    await expectLater(
      repository.markRead('n_001'),
      throwsA(isA<NoticesException>()),
    );
    expect((await repository.getNotices()).unreadIds, contains('n_001'));
    expect((await startApp().getNotices()).unreadIds, contains('n_001'));

    await repository.markRead('n_001');
    expect((await repository.getNotices()).unreadIds, isNot(contains('n_001')));
  });

  test('a failed mark all read changes nothing', () async {
    final repository = startApp();
    final before = await repository.getNotices();
    settings.failNextSave = true;

    await expectLater(
      repository.markAllRead(before.notices.map((notice) => notice.id)),
      throwsA(isA<NoticesException>()),
    );

    expect(await repository.getNotices(), before);
  });

  test('a failed load throws a NoticesException', () async {
    settings.failNextLoad = true;

    await expectLater(
      startApp().getNotices(),
      throwsA(isA<NoticesException>()),
    );
  });

  test('broken JSON from the server throws a NoticesException', () async {
    final repository = startApp(
      loadJson: () async =>
          jsonEncode({'server_time': 'not a date', 'notices': <Object>[]}),
    );

    await expectLater(
      repository.getNotices(),
      throwsA(isA<NoticesException>()),
    );
  });

  test('an unknown category is shown as general', () async {
    final json = jsonDecode(
      File('assets/mock/notices.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final first = (json['notices'] as List<dynamic>).first as Map;
    first['category'] = 'sports';

    final board = await startApp(loadJson: () async => jsonEncode(json))
        .getNotices();

    final notice = board.notices.firstWhere((n) => n.id == first['id']);
    expect(notice.category, NoticeCategory.general);
  });
}
