import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/notice_text.dart';

/// The number of unread notices, shown next to the title.
class UnreadBadge extends StatelessWidget {
  const new({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final number = context.number(count);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: colors.primaryContainer,
      ),
      child: Text(
        number,
        // A screen reader says "5 unread" instead of only "5".
        semanticsLabel: context.tr(
          LocaleKeys.notices_unread_count,
          namedArgs: {'count': number},
        ),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
