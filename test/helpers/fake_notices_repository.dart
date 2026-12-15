import 'dart:async';

import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';

Notice buildNotice(
  String id, {
  bool isRead = false,
  DateTime? publishedAt,
  NoticeCategory category = NoticeCategory.exams,
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: publishedAt ?? DateTime(2026, 12, 15, 18),
  isRead: isRead,
);

/// Answers at once, unless [pending] is set to hold a load open.
class FakeNoticesRepository implements NoticesRepository {
  new(this.notices);

  List<Notice> notices;
  bool failLoads = false;
  int loadCount = 0;
  Completer<void>? pending;

  bool failSaves = false;
  Completer<void>? pendingSave;

  /// Every save asked for: a notice ID, or "all".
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
  Future<void> markRead(String id) => _save(id);

  @override
  Future<void> markAllRead(Iterable<String> ids) => _save('all');

  Future<void> _save(String what) async {
    saves.add(what);
    // Read now, so a test can change the outcome for the next save.
    final shouldFail = failSaves;
    await pendingSave?.future;
    if (shouldFail) throw const NoticesException('fake');
  }
}
