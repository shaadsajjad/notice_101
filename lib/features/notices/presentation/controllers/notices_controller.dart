import 'package:notice_101/app/di/notices_providers.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

/// Riverpod retries failed providers by itself. That is turned off here, so
/// the error view stays until the user taps Retry.
Duration? _neverRetry(int retryCount, Object error) => null;

/// A read or unread change that is on screen but not saved yet.
typedef _Change = ({Set<String> ids, bool isRead});

/// Loads the notices and holds them for the screen.
///
/// Marking is optimistic. The screen shows the last saved notices ([_saved])
/// with the waiting changes ([_waiting]) on top. A new change is therefore
/// visible at once, and rolling back a failed one only means removing it.
@Riverpod(retry: _neverRetry)
class NoticesController extends _$NoticesController {
  late NoticeBoard _saved;
  final _waiting = <_Change>[];

  /// Finishes when the newest save does. Saves run one at a time, so a swipe
  /// and its undo always reach the server in that order.
  Future<void> _lastSave = Future.value();

  @override
  Future<NoticeBoard> build() async =>
      _saved = await ref.watch(noticesRepositoryProvider).getNotices();

  /// Starts again from the skeletons. Used by Retry on the error view.
  Future<void> reload() async {
    state = const AsyncLoading();
    final result = await _load();
    if (ref.mounted) state = result;
  }

  /// Loads again while the current list stays on screen. Returns false if it
  /// failed, in which case the list is left as it was.
  Future<bool> refresh() async {
    final result = await _load();
    if (ref.mounted && result.hasValue) state = result;
    return result.hasValue;
  }

  /// Marks one notice as read. Returns false if the save failed.
  ///
  /// Does nothing if it is already read, so a double tap saves only once.
  Future<bool> markRead(String id) => _mark((
    ids: {id},
    isRead: true,
  ), save: () => ref.read(noticesRepositoryProvider).markRead(id));

  /// Marks one notice as unread. Returns false if the save failed.
  Future<bool> markUnread(String id) => _mark((
    ids: {id},
    isRead: false,
  ), save: () => ref.read(noticesRepositoryProvider).markUnread(id));

  /// Marks every notice as read. Returns false if the save failed.
  Future<bool> markAllRead() {
    final ids = {...?state.value?.notices.map((notice) => notice.id)};
    return _mark((
      ids: ids,
      isRead: true,
    ), save: () => ref.read(noticesRepositoryProvider).markAllRead(ids));
  }

  /// A load can finish while a save is still running, so the waiting changes
  /// are added to the new notices too.
  Future<AsyncValue<NoticeBoard>> _load() async {
    final result = await AsyncValue.guard(
      ref.read(noticesRepositoryProvider).getNotices,
    );
    return result.whenData((board) {
      _saved = board;
      return _withWaiting;
    });
  }

  Future<bool> _mark(
    _Change change, {
    required Future<void> Function() save,
  }) async {
    final changesSomething =
        state.value?.notices.any(
          (notice) =>
              change.ids.contains(notice.id) && notice.isRead != change.isRead,
        ) ??
        false;
    if (!changesSomething) return true;

    _waiting.add(change);
    _showChanges();

    final result = _lastSave.then((_) => _save(change, save));
    _lastSave = result;
    return await result;
  }

  Future<bool> _save(_Change change, Future<void> Function() save) async {
    try {
      await save();
      _saved = _apply(_saved, change);
      _waiting.remove(change);
      return true;
    } on NoticesException {
      _waiting.remove(change);
      // If the user has already undone this change, its failure no longer
      // matters and there is nothing to report.
      return _waiting.any((later) => later.ids.containsAll(change.ids));
    } finally {
      if (ref.mounted) _showChanges();
    }
  }

  NoticeBoard get _withWaiting => _waiting.fold(_saved, _apply);

  NoticeBoard _apply(NoticeBoard board, _Change change) =>
      board.withRead(change.ids, isRead: change.isRead);

  /// Does nothing while the skeletons or the error view are on screen.
  void _showChanges() {
    if (state is AsyncData) state = AsyncData(_withWaiting);
  }
}
