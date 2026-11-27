/// Spacing, radius, size and type-scale tokens.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

abstract final class AppRadius {
  static const double card = 12;
  static const double input = 12;
  static const double chip = 999;
}

abstract final class AppSizes {
  /// Minimum tap target (gloves, outdoor use).
  static const double minTap = 48;
  static const double primaryButtonHeight = 52;

  /// Content max width on wide screens (the full wide layout is Phase 7).
  static const double maxFormWidth = 440;
}

abstract final class AppTypeScale {
  static const double xs = 12;
  static const double sm = 14;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
}

const kFontFamily = 'Inter';
