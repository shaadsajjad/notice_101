import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

part 'notice_board.freezed.dart';

/// The result of one load: the notices, newest first, and the server's time.
///
/// Labels such as "2 h ago" are measured from [serverTime], not the phone's
/// clock.
@freezed
abstract class NoticeBoard with _$NoticeBoard {
  const factory({required DateTime serverTime, required List<Notice> notices}) =
      _NoticeBoard;

  const new _();

  int get unreadCount => notices.where((notice) => !notice.isRead).length;
}
