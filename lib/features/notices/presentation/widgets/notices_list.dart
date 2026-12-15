import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/notice_board.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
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

  Future<void> _refresh() async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final succeeded = await ref
        .read(noticesControllerProvider.notifier)
        .refresh();
    if (succeeded || !mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(context.tr(LocaleKeys.notices_refresh_failed)),
        action: SnackBarAction(
          label: context.tr(LocaleKeys.notices_error_retry),
          onPressed: () => unawaited(_refreshKey.currentState?.show()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final board = widget.board;
    final filter = ref.watch(selectedFilterProvider);
    final notices = board.notices.where(filter.matches).toList();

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
              const SliverFillRemaining(
                hasScrollBody: false,
                child: NoticesMessage.caughtUp(),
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
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
