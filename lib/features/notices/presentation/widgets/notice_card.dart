import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/notice_text.dart';

/// One notice in the list. Tapping it opens the full text in place.
///
/// Unread notices differ by more than colour: the title is bold and a "New"
/// label is shown. Read ones fade back, using a colour that stays readable.
class NoticeCard extends StatelessWidget {
  const new({
    required this.notice,
    required this.now,
    required this.isOpen,
    required this.onTap,
    super.key,
  });

  final Notice notice;

  /// The server's time, used for "2 h ago".
  final DateTime now;

  final bool isOpen;
  final VoidCallback onTap;

  static const _openDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: isOpen,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AnimatedSize(
                duration: reduceMotion ? Duration.zero : _openDuration,
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(notice: notice, now: now),
                    if (isOpen) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        context.noticeBody(notice),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The icon, title, time and "New" label, shown open or closed.
class _Header extends StatelessWidget {
  const new({required this.notice, required this.now});

  final Notice notice;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final time = context.timeAgo(notice.publishedAt, now: now);
    final category = context.categoryName(notice.category);

    return Row(
      children: [
        _CategoryIcon(category: notice.category, isRead: notice.isRead),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.noticeTitle(notice),
                style: text.titleMedium?.copyWith(
                  fontWeight: notice.isRead ? FontWeight.w400 : FontWeight.w700,
                  color: notice.isRead
                      ? colors.onSurfaceVariant
                      : colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$time · $category',
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        if (!notice.isRead) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            context.tr(LocaleKeys.notices_new_badge),
            style: text.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const new({required this.category, required this.isRead});

  final NoticeCategory category;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: AppSizes.iconTile,
      height: AppSizes.iconTile,
      decoration: BoxDecoration(
        color: isRead ? null : colors.primaryContainer,
        border: isRead ? Border.all(color: colors.outlineVariant) : null,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Icon(switch (category) {
        NoticeCategory.classes => Icons.videocam_outlined,
        NoticeCategory.exams => Icons.campaign_outlined,
        NoticeCategory.general => Icons.description_outlined,
      }, color: isRead ? colors.onSurfaceVariant : colors.onPrimaryContainer),
    );
  }
}
