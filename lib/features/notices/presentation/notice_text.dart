import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

/// Text helpers that depend on the current language.
extension NoticeText on BuildContext {
  String noticeTitle(Notice notice) =>
      locale == AppLocalization.bangla ? notice.titleBn : notice.titleEn;

  String noticeBody(Notice notice) =>
      locale == AppLocalization.bangla ? notice.bodyBn : notice.bodyEn;

  String categoryName(NoticeCategory category) => tr(switch (category) {
    NoticeCategory.classes => LocaleKeys.notices_category_classes,
    NoticeCategory.exams => LocaleKeys.notices_category_exams,
    NoticeCategory.general => LocaleKeys.notices_category_general,
  });

  /// A number in the digits of the current language, such as ৫ in Bangla.
  String number(int value) =>
      NumberFormat.decimalPattern(locale.languageCode).format(value);

  /// How long before [now] something happened: "2 h ago", "Yesterday", "Sat"
  /// or "7 Dec".
  String timeAgo(DateTime time, {required DateTime now}) {
    final elapsed = now.difference(time);
    // Counted in UTC, where every day is exactly 24 hours long.
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(time.year, time.month, time.day)).inDays;

    if (elapsed.inMinutes < 1) return tr(LocaleKeys.time_just_now);
    if (elapsed.inHours < 1) {
      return tr(
        LocaleKeys.time_minutes_ago,
        namedArgs: {'count': number(elapsed.inMinutes)},
      );
    }
    if (days == 0) {
      return tr(
        LocaleKeys.time_hours_ago,
        namedArgs: {'count': number(elapsed.inHours)},
      );
    }
    if (days == 1) return tr(LocaleKeys.time_yesterday);
    if (days < 7) return DateFormat.E(locale.languageCode).format(time);
    return DateFormat('d MMM', locale.languageCode).format(time);
  }
}
