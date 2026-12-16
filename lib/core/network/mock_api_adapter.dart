import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice_101/core/network/mock_api_settings.dart';

/// A fake server that plugs in underneath Dio.
///
/// The rest of the app makes normal Dio calls. To use a real server, remove
/// this adapter and set a base URL in `dio_provider.dart`.
///
/// Read flags are kept in memory, so a GET after a successful POST returns the
/// new state.
class MockApiAdapter implements HttpClientAdapter {
  new({
    required this._settings,
    required this._loadJson,
    required this._isOnline,
  });

  final MockApiSettings _settings;
  final Future<String> Function() _loadJson;
  final Future<bool> Function() _isOnline;

  static final _setReadPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  /// Read from the JSON file on the first request, then reused.
  late final Future<Map<String, dynamic>> _database = _loadJson().then(
    (json) => jsonDecode(json) as Map<String, dynamic>,
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // The data is a local file, so without this check it would load offline.
    if (!await _isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    final isLoad = options.method == 'GET';
    final shouldFail = _settings.takeFailure(isLoad: isLoad);
    await Future<void>.delayed(
      isLoad ? _settings.loadDelay : _settings.saveDelay,
    );
    if (shouldFail) {
      return _respond(HttpStatus.internalServerError, {'error': 'mock'});
    }

    final database = await _database;
    final notices = (database['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    return switch ((options.method, options.uri.path)) {
      ('GET', '/notices') => _getNotices(options, database, notices),
      ('POST', '/notices/read-all') => _markAllRead(notices),
      ('POST', final path) => _setRead(path, notices),
      _ => _notFound(),
    };
  }

  ResponseBody _getNotices(
    RequestOptions options,
    Map<String, dynamic> database,
    List<Map<String, dynamic>> notices,
  ) {
    bool isVisible(Map<String, dynamic> notice) =>
        options.uri.queryParameters['filter'] != 'unread' ||
        notice['is_read'] == false;

    return _respond(HttpStatus.ok, {
      'server_time': database['server_time'],
      'notices': [
        // To see the empty state, comment out the next line.
        ...notices.where(isVisible),
      ],
    });
  }

  /// `/unread` is not in the brief's API table. It was added for the swipe.
  ResponseBody _setRead(String path, List<Map<String, dynamic>> notices) {
    final match = _setReadPath.firstMatch(path);
    final id = match?.group(1);
    final isRead = match?.group(2) == 'read';
    for (final notice in notices) {
      if (notice['id'] == id) {
        notice['is_read'] = isRead;
        return _respond(HttpStatus.ok, {'id': id, 'is_read': isRead});
      }
    }
    return _notFound();
  }

  ResponseBody _markAllRead(List<Map<String, dynamic>> notices) {
    final unread = notices.where((notice) => notice['is_read'] == false);
    final updated = unread.length;
    for (final notice in notices) {
      notice['is_read'] = true;
    }
    return _respond(HttpStatus.ok, {'updated': updated});
  }

  ResponseBody _notFound() =>
      _respond(HttpStatus.notFound, {'error': 'not_found'});

  ResponseBody _respond(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
