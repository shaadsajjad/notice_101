import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/app_localization.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';

/// The app's only screen. The notice list is added in `feature/notices-list`.
class NoticesScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(LocaleKeys.notices_title)),
        actions: const [_LanguageButton()],
      ),
    );
  }
}

/// Switches between English and Bangla. easy_localization saves the choice.
class _LanguageButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final isEnglish = context.locale == AppLocalization.english;

    return IconButton(
      icon: const Icon(Icons.translate),
      tooltip: context.tr(LocaleKeys.app_switch_language),
      onPressed: () => context.setLocale(
        isEnglish ? AppLocalization.bangla : AppLocalization.english,
      ),
    );
  }
}
