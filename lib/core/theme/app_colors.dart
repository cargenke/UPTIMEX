import 'package:flutter/painting.dart';

/// Raw colour tokens. This is the ONLY file allowed to contain colour literals.
/// Widgets read colours from `Theme.of(context).colorScheme` or the
/// `StatusColors` / `BrandColors` theme extensions, never from here directly.
///
/// Brand values were sampled from the C&G logo and are approximate until
/// marketing confirms them.
abstract final class AppColors {
  // Brand
  static const brandRed = Color(0xFFEC1C24); // logos, headers, large accents
  static const primaryRed = Color(0xFFD01920); // buttons: white text 5.5:1
  static const charcoal = Color(0xFF242020);
  static const white = Color(0xFFFFFFFF);

  // Signature pad: always dark ink on white paper, also in dark mode, to match the exported PNG.
  static const Color signaturePaper = white;

  // The white panel behind the (red, charcoal) logo on the red header and dark surfaces.
  static const Color logoPlate = white;

  // Behind white icons placed on photos (30% black), so they read on any image.
  static const Color photoIconScrim = Color(0x4D000000);

  // Bottom navigation: a soft red tint with a stronger red pill on the current tab.
  static const Color navTintLight = Color(0xFFFDEEEE);
  static const Color navIndicatorLight = Color(0xFFF9D2D3);
  static const Color navIndicatorDark = Color(0xFF3B1513);

  // Mask stops for fading an image edge (only the alpha matters).
  static const Color fadeOut = Color(0x00000000);
  static const Color fadeIn = Color(0xFF000000);
  static const Color signatureInk = charcoal;

  // Error / danger: crimson, distinct from brand red. Always paired with icon + text.
  static const crimson = Color(0xFFB3261E);
  static const crimsonContainerLight = Color(0xFFFCE8E6);
  // Derived: #B3261E is too dark on dark surfaces (about 2.6:1), so dark mode
  // uses a lighter crimson for text and icons. Assumption, see README.
  static const crimsonOnDark = Color(0xFFF2B8B5);
  static const crimsonContainerDark = Color(0xFF3B1513);

  // Light surfaces
  static const lightBackground = Color(0xFFF7F7F8);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE4E4E7);
  static const lightText = Color(0xFF18181B);
  static const lightMuted = Color(0xFF71717A);

  // Dark surfaces
  static const darkBackground = Color(0xFF0F0F11);
  static const darkSurface = Color(0xFF18181B);
  static const darkBorder = Color(0xFF27272A);
  static const darkText = Color(0xFFFAFAFA);
  static const darkMuted = Color(0xFFA1A1AA);
  static const darkAccent = Color(0xFFFF6B70); // red text and icons on dark

  // Job status (light). Always shown with a label or icon.
  static const statusDispatched = Color(0xFF2563EB);
  static const statusInProgress = Color(0xFF0F766E);
  static const statusPaused = Color(0xFFB45309);
  static const statusCompleted = Color(0xFF15803D);
  static const statusCancelled = Color(0xFF6B7280);
  static const statusUnknown = Color(0xFF71717A);

  // Job status (dark). Derived lighter tints for contrast on #18181B. Assumption.
  static const statusDispatchedDark = Color(0xFF60A5FA);
  static const statusInProgressDark = Color(0xFF2DD4BF);
  static const statusPausedDark = Color(0xFFFBBF24);
  static const statusCompletedDark = Color(0xFF4ADE80);
  static const statusCancelledDark = Color(0xFF9CA3AF);
  static const statusUnknownDark = Color(0xFFA1A1AA);
}
