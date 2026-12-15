import 'package:material_ui/material_ui.dart';

/// The light and dark colour schemes.
///
/// Widgets read these roles through `Theme.of(context).colorScheme`:
/// - `primary`: selected chips and filled buttons
/// - `primaryContainer` / `onPrimaryContainer`: icon tiles / accent text
/// - `onSurfaceVariant`: secondary text
/// - `outlineVariant`: card borders
/// - `surfaceContainerHighest`: skeleton blocks
/// - `inverseSurface` / `inversePrimary`: snackbar / snackbar action
abstract final class AppColors {
  // The palette suggested in the brief.
  static const Color _teal = Color(0xFF0891B2);
  static const Color _mist = Color(0xFFE6F6FA);
  static const Color _ink = Color(0xFF0F2530);
  static const Color _red = Color(0xFFE5484D);

  /// Brand teal on white is only 3.7:1, too faint for small text, so accent
  /// text uses this darker teal (5.4:1).
  static const Color _tealText = Color(0xFF0E7490);

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: _teal,
    onPrimary: Colors.white,
    primaryContainer: _mist,
    onPrimaryContainer: _tealText,
    secondary: _tealText,
    onSecondary: Colors.white,
    error: _red,
    onError: Colors.white,
    errorContainer: Color(0xFFFCE8E6),
    onErrorContainer: Color(0xFFB4232A),
    surface: Colors.white,
    onSurface: _ink,
    onSurfaceVariant: Color(0xFF5B7079),
    surfaceContainerHighest: Color(0xFFDFE7EB),
    outline: Color(0xFF7C919A),
    outlineVariant: Color(0xFFD5E0E5),
    inverseSurface: _ink,
    onInverseSurface: Colors.white,
    inversePrimary: Color(0xFFFFB454),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF22B8D9),
    onPrimary: Color(0xFF06222B),
    primaryContainer: Color(0xFF123A47),
    onPrimaryContainer: Color(0xFF8FE0F2),
    secondary: Color(0xFF8FE0F2),
    onSecondary: Color(0xFF06222B),
    error: Color(0xFFFF7A7E),
    onError: Color(0xFF3B0A0D),
    errorContainer: Color(0xFF4A2226),
    onErrorContainer: Color(0xFFFFB3B5),
    surface: Color(0xFF0B1A21),
    onSurface: _mist,
    onSurfaceVariant: Color(0xFF9DB4BE),
    surfaceContainerHighest: Color(0xFF1C3540),
    outline: Color(0xFF6B858F),
    outlineVariant: Color(0xFF24404C),
    inverseSurface: _mist,
    onInverseSurface: _ink,
    inversePrimary: Color(0xFF8A4600),
  );
}
