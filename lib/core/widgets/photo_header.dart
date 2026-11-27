import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_colors.dart';
import 'package:uptimex/core/theme/app_images.dart';
import 'package:uptimex/core/theme/status_bar.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';

/// How a [PhotoHeader]'s photo is faded so the text on it stays readable.
enum PhotoHeaderTone {
  /// Brand red from the left (white text), as on Today.
  brand,

  /// The page background colour from the left and the bottom (dark text in light
  /// mode, light text in dark mode), as on Jobs and Profile.
  light,
}

/// A screen header over a photo: the photo fills the header on the right and
/// fades into a solid colour on the left, where the text sits. The header is as
/// tall as [child]. [curvedBottom] cuts the bottom edge into a gentle curve.
class PhotoHeader extends StatelessWidget {
  const PhotoHeader({
    required this.image,
    required this.tone,
    required this.child,
    this.curvedBottom = false,
    super.key,
  });

  final String image;
  final PhotoHeaderTone tone;
  final Widget child;
  final bool curvedBottom;

  @override
  Widget build(BuildContext context) {
    final fade = switch (tone) {
      PhotoHeaderTone.brand => context.brandColors.header,
      PhotoHeaderTone.light => Theme.of(context).scaffoldBackgroundColor,
    };
    final header = Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            image,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            excludeFromSemantics: true,
            // If an image is missing the header is still a solid colour.
            errorBuilder: (_, _, _) => ColoredBox(color: fade),
          ),
        ),
        // Solid on the left (under the text), clear on the right (the photo).
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [fade, fade.withValues(alpha: 0.88), fade.withValues(alpha: 0)],
                // The right quarter shows the photo in its own colours.
                stops: const [0, 0.42, 0.78],
              ),
            ),
          ),
        ),
        // Light headers melt into the page below.
        if (tone == PhotoHeaderTone.light)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [fade.withValues(alpha: 0), fade.withValues(alpha: 0), fade],
                  stops: const [0, 0.55, 1],
                ),
              ),
            ),
          ),
        child,
      ],
    );
    // The status bar sits on the faded (text) side, so its icons follow that colour.
    return StatusBarStyle(
      background: fade,
      child: curvedBottom ? ClipPath(clipper: _CurvedBottom(), child: header) : header,
    );
  }
}

/// Bottom edge rising from right to left, like a swoosh.
class _CurvedBottom extends CustomClipper<Path> {
  static const _rise = 28.0;

  @override
  Path getClip(Size size) => Path()
    ..lineTo(0, size.height - _rise)
    ..quadraticBezierTo(size.width * 0.55, size.height - _rise * 0.2, size.width, size.height)
    ..lineTo(size.width, 0)
    ..close();

  @override
  bool shouldReclip(_CurvedBottom oldClipper) => false;
}

/// An icon button on a photo: a dark translucent circle keeps the white icon
/// visible on any part of the image.
class PhotoIconButton extends StatelessWidget {
  const PhotoIconButton({required this.icon, required this.tooltip, required this.onPressed, super.key});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.photoIconScrim,
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: tooltip,
      color: AppColors.white,
      icon: Icon(icon),
      onPressed: onPressed,
    ),
  );
}

/// A page background texture behind the content: [light] in light mode, the
/// charcoal texture in dark mode. It spans the screen width along the bottom (a
/// corner accent, as in the design) and fades into the plain background above.
/// A transparent Material on top keeps list-tile ripples visible.
class PageBackground extends StatelessWidget {
  const PageBackground({required this.child, this.light = AppImages.stripeTexture, super.key});

  final String light;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          // The texture along the bottom, its top edge faded into the page colour.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.fadeOut, AppColors.fadeIn],
                stops: [0, 0.45],
              ).createShader(rect),
              child: Image.asset(
                dark ? AppImages.darkTexture : light,
                fit: BoxFit.fitWidth,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          Positioned.fill(
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ],
      ),
    );
  }
}

/// A photo behind an `AppBar` (use as its `flexibleSpace`, with a transparent
/// background). Faded more than the big headers, across the whole width,
/// because action buttons sit on the right where the photo is.
class AppBarPhoto extends StatelessWidget {
  const AppBarPhoto(this.image, {super.key});

  final String image;

  @override
  Widget build(BuildContext context) => PhotoHeader(
    image: image,
    tone: PhotoHeaderTone.light,
    child: SizedBox.expand(
      child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.55)),
    ),
  );
}
