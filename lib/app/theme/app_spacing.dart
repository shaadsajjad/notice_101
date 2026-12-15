/// Gaps and padding, on a 4-point grid.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
}

/// Fixed sizes shared by more than one widget.
abstract final class AppSizes {
  /// The square icon on a notice card, and its skeleton.
  static const double iconTile = 40;

  /// The round icon on the empty and error views.
  static const double messageIcon = 88;
}
