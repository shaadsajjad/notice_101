import 'dart:async';

import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';

Notice buildNotice(
  String id, {
  bool isRead = false,
  DateTime? publishedAt,
  NoticeCategory category = NoticeCategory.exams,
  String? attachmentUrl,
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: publishedAt ?? DateTime(2026, 12, 15, 18),
  isRead: isRead,
  attachmentUrl: attachmentUrl,
);

/// Answers at once, unless [pending] is set to hold a load open.
class FakeNoticesRepository implements NoticesRepository {
  new(this.notices);

  List<Notice> notices;
  bool failLoads = false;
  int loadCount = 0;
  Completer<void>? pending;

  bool failSaves = false;

  /// Saves that fail even when [failSaves] is off, such as "read a".
  final failing = <String>{};

  Completer<void>? pendingSave;

  /// Every save that reached the repository: "read a", "unread a" or "all".
  final saves = <String>[];

  @override
  Future<NoticeBoard> getNotices() async {
    loadCount++;
    await pending?.future;
    if (failLoads) throw const NoticesException('fake');
    return NoticeBoard(
      serverTime: DateTime(2026, 12, 15, 20),
      notices: notices,
    );
  }

  @override
  Future<void> markRead(String id) => _save('read $id');

  @override
  Future<void> markUnread(String id) => _save('unread $id');

  @override
  Future<void> markAllRead(Iterable<String> ids) => _save('all');

  Future<void> _save(String what) async {
    saves.add(what);
    await pendingSave?.future;
    if (failSaves || failing.contains(what)) {
      throw const NoticesException('fake');
    }
  }
}
