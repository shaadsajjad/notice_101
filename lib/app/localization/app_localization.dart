import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// The languages the app supports and where their text lives.
abstract final class AppLocalization {
  static const String path = 'assets/translations';
  static const Locale english = Locale('en');
  static const Locale bangla = Locale('bn');
  static const List<Locale> supportedLocales = [english, bangla];

  /// easy_localization's own list registers the Material delegates from the
  /// Flutter SDK. This app uses `material_ui`, which has its own, so they are
  /// listed here instead.
  static List<LocalizationsDelegate<dynamic>> delegates(BuildContext context) =>
      [
        EasyLocalization.of(context)!.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];
}
