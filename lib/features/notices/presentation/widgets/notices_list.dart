import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/action_snack_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_message.dart';

/// The loaded notices with their filter chips and pull to refresh.
class NoticesList extends ConsumerStatefulWidget {
  const new({required this.board, super.key});

  final NoticeBoard board;

  @override
  ConsumerState<NoticesList> createState() => _NoticesListState();
}

class _NoticesListState extends ConsumerState<NoticesList> {
  /// Lets Retry on the snackbar show the same spinner as a pull.
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  /// The notices the user has opened. More than one can be open, so opening
  /// one never moves another under the user's finger.
  final _openIds = <String>{};

  void _toggle(Notice notice) {
    final isOpening = !_openIds.contains(notice.id);
    setState(() {
      isOpening ? _openIds.add(notice.id) : _openIds.remove(notice.id);
    });
    if (isOpening) unawaited(_mark(notice.id, isRead: true));
  }

  /// Called by a swipe. The save starts at once, and Undo is a second save
  /// that puts the notice back.
  void _toggleRead(Notice notice) {
    final isRead = !notice.isRead;
    unawaited(_mark(notice.id, isRead: isRead));
    showUndoSnackBar(
      context,
      message: context.tr(
        isRead
            ? LocaleKeys.notices_marked_read
            : LocaleKeys.notices_marked_unread,
      ),
      onUndo: () {
        if (mounted) unawaited(_mark(notice.id, isRead: !isRead));
      },
    );
  }

  Future<void> _mark(String id, {required bool isRead}) async {
    final controller = ref.read(noticesControllerProvider.notifier);
    final succeeded = isRead
        ? await controller.markRead(id)
        : await controller.markUnread(id);
    if (succeeded || !mounted) return;

    showRetrySnackBar(
      context,
      message: context.tr(
        isRead
            ? LocaleKeys.notices_save_failed_single
            : LocaleKeys.notices_save_failed_unread,
      ),
      onRetry: () {
        if (mounted) unawaited(_mark(id, isRead: isRead));
      },
    );
  }

  Future<void> _refresh() async {
    final succeeded = await ref
        .read(noticesControllerProvider.notifier)
        .refresh();
    if (succeeded || !mounted) return;

    showRetrySnackBar(
      context,
      message: context.tr(LocaleKeys.notices_refresh_failed),
      onRetry: () => unawaited(_refreshKey.currentState?.show()),
    );
  }

  bool _isOpen(Notice notice) => _openIds.contains(notice.id);

  @override
  Widget build(BuildContext context) {
    final board = widget.board;
    final filter = ref.watch(selectedFilterProvider);
    // With the Unread filter, an opened notice is read at once. It stays in
    // the list until it is closed, or it would vanish while being read.
    final notices = board.notices
        .where((notice) => filter.matches(notice) || _isOpen(notice))
        .toList();
    // Changing the filter starts again with every notice closed.
    ref.listen(selectedFilterProvider, (_, _) => setState(_openIds.clear));

    return RefreshIndicator(
      key: _refreshKey,
      onRefresh: _refresh,
      child: CustomScrollView(
        // Allows pulling even when the content does not fill the screen.
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (board.notices.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: NoticesMessage.empty(),
            )
          else ...[
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: SliverToBoxAdapter(child: NoticeFilterChips()),
            ),
            if (notices.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: filter == NoticeFilter.unread
                    ? const NoticesMessage.caughtUp()
                    : const NoticesMessage.categoryEmpty(),
              )
            else
              SliverSafeArea(
                top: false,
                minimum: const EdgeInsets.all(AppSpacing.lg),
                sliver: SliverList.separated(
                  itemCount: notices.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, index) => NoticeCard(
                    key: ValueKey(notices[index].id),
                    notice: notices[index],
                    now: board.serverTime,
                    isOpen: _isOpen(notices[index]),
                    onTap: () => _toggle(notices[index]),
                    onToggleRead: () => _toggleRead(notices[index]),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
