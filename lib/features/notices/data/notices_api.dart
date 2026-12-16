import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/notices_response.dart';

/// The notice endpoints. Nothing here knows that the server is a mock.
class NoticesApi {
  const new(this._dio);

  final Dio _dio;

  Future<NoticesResponse> getNotices() async {
    final response = await _dio.get<Map<String, dynamic>>('/notices');
    return NoticesResponse.fromJson(response.data ?? const {});
  }

  Future<void> markRead(String id) => _dio.post<void>('/notices/$id/read');

  Future<void> markUnread(String id) => _dio.post<void>('/notices/$id/unread');

  Future<void> markAllRead() => _dio.post<void>('/notices/read-all');
}
