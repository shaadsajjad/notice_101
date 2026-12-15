import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';

/// The All and Unread chips. They wrap onto a new line if space runs out.
class NoticeFilterChips extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedFilterProvider);

    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final filter in NoticeFilter.values)
          ChoiceChip(
            label: Text(
              context.tr(switch (filter) {
                NoticeFilter.all => LocaleKeys.notices_filter_all,
                NoticeFilter.unread => LocaleKeys.notices_filter_unread,
              }),
            ),
            selected: filter == selected,
            onSelected: (_) =>
                ref.read(selectedFilterProvider.notifier).select(filter),
          ),
      ],
    );
  }
}
