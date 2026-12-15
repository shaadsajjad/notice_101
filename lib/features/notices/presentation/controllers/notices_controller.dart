import 'package:notice_101/app/di/notices_providers.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

/// Riverpod retries failed providers by itself. That is turned off here, so
/// the error view stays until the user taps Retry.
Duration? _neverRetry(int retryCount, Object error) => null;

/// Loads the notices and holds them for the screen.
///
/// Marking as read is optimistic: the screen changes at once, then the change
/// is saved. If the save fails, only the notices it changed become unread
/// again.
@Riverpod(retry: _neverRetry)
class NoticesController extends _$NoticesController {
  /// Notices whose save has not finished yet.
  final _saving = <String>{};

  @override
  Future<NoticeBoard> build() =>
      ref.watch(noticesRepositoryProvider).getNotices();

  /// Starts again from the skeletons. Used by Retry on the error view.
  Future<void> reload() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      ref.read(noticesRepositoryProvider).getNotices,
    );
    if (ref.mounted) state = result.whenData(_keepSavingAsRead);
  }

  /// Loads again while the current list stays on screen. Returns false if it
  /// failed, in which case the list is left as it was.
  Future<bool> refresh() async {
    final result = await AsyncValue.guard(
      ref.read(noticesRepositoryProvider).getNotices,
    );
    if (ref.mounted && result.hasValue) {
      state = result.whenData(_keepSavingAsRead);
    }
    return result.hasValue;
  }

  /// Marks one notice as read. Returns false if the save failed.
  ///
  /// Does nothing if it is already read, so a double tap saves only once.
  Future<bool> markRead(String id) => _markRead(
    candidates: {id},
    save: () => ref.read(noticesRepositoryProvider).markRead(id),
  );

  /// Marks every notice as read. Returns false if the save failed.
  Future<bool> markAllRead() {
    final ids = {...?state.value?.notices.map((notice) => notice.id)};
    return _markRead(
      candidates: ids,
      save: () => ref.read(noticesRepositoryProvider).markAllRead(ids),
    );
  }

  Future<bool> _markRead({
    required Set<String> candidates,
    required Future<void> Function() save,
  }) async {
    final changed = {
      ...?state.value?.notices
          .where((notice) => !notice.isRead && candidates.contains(notice.id))
          .map((notice) => notice.id),
    };
    if (changed.isEmpty) return true;

    _saving.addAll(changed);
    _setRead(changed, isRead: true);
    try {
      await save();
      // Set again in case an earlier save failed while this one was running.
      if (ref.mounted) _setRead(candidates, isRead: true);
      return true;
    } on NoticesException {
      if (ref.mounted) _setRead(changed, isRead: false);
      return false;
    } finally {
      _saving.removeAll(changed);
    }
  }

  void _setRead(Set<String> ids, {required bool isRead}) {
    if (state case AsyncData(:final value)) {
      state = AsyncData(value.withRead(ids, isRead: isRead));
    }
  }

  /// A load can finish while a save is still running. Without this, a notice
  /// the user just opened would turn unread for a moment.
  NoticeBoard _keepSavingAsRead(NoticeBoard board) =>
      board.withRead(_saving, isRead: true);
}
