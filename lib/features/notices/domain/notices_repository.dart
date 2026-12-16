import 'package:notice_101/features/notices/domain/notice_board.dart';

/// What the app can do with notices. Screens depend on this, not on the API.
///
/// Every method throws a [NoticesException] when it fails.
abstract interface class NoticesRepository {
  Future<NoticeBoard> getNotices();

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  /// Marks every notice as read. [ids] are the notices on screen, whose read
  /// state is also saved on the phone.
  Future<void> markAllRead(Iterable<String> ids);
}

/// A load or save failed. The cause is for debugging only: screens show their
/// own friendly text.
class NoticesException implements Exception {
  const new(this.cause);

  final Object cause;

  @override
  String toString() => 'NoticesException: $cause';
}
