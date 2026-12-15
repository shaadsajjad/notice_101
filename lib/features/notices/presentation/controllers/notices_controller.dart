import 'package:notice_101/app/di/notices_providers.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

/// Riverpod retries failed providers by itself. That is turned off here, so
/// the error view stays until the user taps Retry.
Duration? _neverRetry(int retryCount, Object error) => null;

/// Loads the notices and holds them for the screen.
@Riverpod(retry: _neverRetry)
class NoticesController extends _$NoticesController {
  @override
  Future<NoticeBoard> build() =>
      ref.watch(noticesRepositoryProvider).getNotices();

  /// Starts again from the skeletons. Used by Retry on the error view.
  Future<void> reload() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      ref.read(noticesRepositoryProvider).getNotices,
    );
    if (ref.mounted) state = result;
  }

  /// Loads again while the current list stays on screen. Returns false if it
  /// failed, in which case the list is left as it was.
  Future<bool> refresh() async {
    final result = await AsyncValue.guard(
      ref.read(noticesRepositoryProvider).getNotices,
    );
    if (ref.mounted && result.hasValue) state = result;
    return result.hasValue;
  }
}
