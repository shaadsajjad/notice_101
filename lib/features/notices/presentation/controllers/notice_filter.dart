import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_filter.g.dart';

enum NoticeFilter {
  all,
  unread;

  bool matches(Notice notice) => switch (this) {
    all => true,
    unread => !notice.isRead,
  };
}

/// The selected filter chip.
@riverpod
class SelectedFilter extends _$SelectedFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  // A method reads better than a setter at the call site.
  // ignore: use_setters_to_change_properties
  void select(NoticeFilter filter) => state = filter;
}
