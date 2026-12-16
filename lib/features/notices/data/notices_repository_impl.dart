import 'package:notice_101/features/notices/data/notices_api.dart';
import 'package:notice_101/features/notices/data/read_flags_store.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';

/// Combines the API with the read flags saved on the phone.
class NoticesRepositoryImpl implements NoticesRepository {
  const new(this._api, this._readFlags);

  final NoticesApi _api;
  final ReadFlagsStore _readFlags;

  @override
  Future<NoticeBoard> getNotices() => _guard(() async {
    final response = await _api.getNotices();
    final savedFlags = await _readFlags.load();
    final notices = [
      for (final notice in response.notices)
        notice.toEntity(savedIsRead: savedFlags[notice.id]),
    ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    return NoticeBoard(serverTime: response.serverTime, notices: notices);
  });

  // The phone is updated only after the server accepts the change, so a
  // failed save leaves nothing to undo here.
  @override
  Future<void> markRead(String id) => _guard(() async {
    await _api.markRead(id);
    await _readFlags.save([id], isRead: true);
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    await _api.markUnread(id);
    await _readFlags.save([id], isRead: false);
  });

  @override
  Future<void> markAllRead(Iterable<String> ids) => _guard(() async {
    await _api.markAllRead();
    await _readFlags.save(ids, isRead: true);
  });

  /// Turns Dio, JSON and storage errors into one type the app understands.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception catch (error, stackTrace) {
      Error.throwWithStackTrace(NoticesException(error), stackTrace);
    }
  }
}
