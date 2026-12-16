import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/network/mock_api_adapter.dart';
import 'package:notice_101/core/network/mock_api_settings.dart';

void main() {
  late MockApiSettings settings;
  late bool isOnline;
  late Dio dio;

  setUp(() {
    settings = MockApiSettings(
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
    isOnline = true;
    dio = Dio()
      ..httpClientAdapter = MockApiAdapter(
        settings: settings,
        loadJson: () => File('assets/mock/notices.json').readAsString(),
        isOnline: () async => isOnline,
      );
  });

  Future<List<Map<String, dynamic>>> getNotices({String? filter}) async {
    final response = await dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: {'filter': ?filter},
    );
    return (response.data!['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
  }

  Matcher failsWithStatus(int status) => throwsA(
    isA<DioException>().having(
      (error) => error.response?.statusCode,
      'status',
      status,
    ),
  );

  test('returns 12 complete notices and the server time', () async {
    final response = await dio.get<Map<String, dynamic>>('/notices');
    final notices = await getNotices();

    final serverTime = DateTime.parse(response.data!['server_time'] as String);
    expect(notices, hasLength(12));
    expect(notices.map((notice) => notice['id']).toSet(), hasLength(12));
    for (final notice in notices) {
      for (final key in ['title_en', 'title_bn', 'body_en', 'body_bn']) {
        expect(notice[key], isNotEmpty, reason: '${notice['id']} $key');
      }
      expect(notice['category'], isIn(['classes', 'exams', 'general']));
      final publishedAt = DateTime.parse(notice['published_at'] as String);
      expect(publishedAt.isBefore(serverTime), isTrue);
    }
  });

  test('filter=unread returns only unread notices', () async {
    final unread = await getNotices(filter: 'unread');

    expect(unread, isNotEmpty);
    expect(unread.every((notice) => notice['is_read'] == false), isTrue);
  });

  test('marking one notice read changes the next load', () async {
    final response = await dio.post<Map<String, dynamic>>(
      '/notices/n_001/read',
    );

    expect(response.data, {'id': 'n_001', 'is_read': true});
    final unread = await getNotices(filter: 'unread');
    expect(unread.map((notice) => notice['id']), isNot(contains('n_001')));
  });

  test('marking one notice unread changes the next load', () async {
    final response = await dio.post<Map<String, dynamic>>(
      '/notices/n_002/unread',
    );

    expect(response.data, {'id': 'n_002', 'is_read': false});
    final unread = await getNotices(filter: 'unread');
    expect(unread.map((notice) => notice['id']), contains('n_002'));
  });

  test('read-all returns how many notices changed', () async {
    final unread = await getNotices(filter: 'unread');

    final first = await dio.post<Map<String, dynamic>>('/notices/read-all');
    final second = await dio.post<Map<String, dynamic>>('/notices/read-all');

    expect(first.data, {'updated': unread.length});
    expect(second.data, {'updated': 0});
    expect(await getNotices(filter: 'unread'), isEmpty);
  });

  test('an unknown notice returns 404', () async {
    await expectLater(
      dio.post<void>('/notices/missing/read'),
      failsWithStatus(404),
    );
  });

  test('failNextLoad fails one load, then loading works again', () async {
    settings.failNextLoad = true;

    await expectLater(getNotices(), failsWithStatus(500));
    expect(await getNotices(), hasLength(12));
  });

  test('failNextSave fails one save and leaves the notice unread', () async {
    settings.failNextSave = true;

    // Loads are not affected by the save switch.
    final before = await getNotices(filter: 'unread');
    await expectLater(
      dio.post<void>('/notices/n_001/read'),
      failsWithStatus(500),
    );
    expect(await getNotices(filter: 'unread'), hasLength(before.length));

    await dio.post<void>('/notices/n_001/read');
    expect(await getNotices(filter: 'unread'), hasLength(before.length - 1));
  });

  test('fails while offline and works after reconnecting', () async {
    isOnline = false;
    await expectLater(
      getNotices(),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );

    isOnline = true;
    expect(await getNotices(), hasLength(12));
  });
}
