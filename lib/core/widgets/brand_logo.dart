import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_colors.dart';
import 'package:uptimex/core/theme/app_tokens.dart';

/// The Car & General logo (`assets/branding/logo1.png`: the C&G badge,
/// "CAR and GENERAL" and the tagline). Never redraw or recolour it.
///
/// The logo is red with a charcoal tagline, so on the red header ([onColour])
/// and on dark surfaces it sits on a small white panel rather than being
/// recoloured (there is no official white version).
class BrandLogo extends StatelessWidget {
  const BrandLogo({this.height = 56, this.onColour = false, super.key});

  static const asset = 'assets/branding/logo1.png';

  /// Height of the logo itself (the panel, when shown, adds a little padding).
  final double height;

  /// Shown on a coloured background (the red header): always on the white panel.
  final bool onColour;

  @override
  Widget build(BuildContext context) {
    final plate = onColour || Theme.of(context).brightness == Brightness.dark;
    final image = Image.asset(
      asset,
      height: height,
      excludeFromSemantics: true,
    );
    return Semantics(
      label: 'Car & General',
      image: true,
      child: plate
          ? DecoratedBox(
              key: const Key('brandLogo.plate'),
              decoration: BoxDecoration(
                color: AppColors.logoPlate,
                borderRadius: BorderRadius.circular(AppRadius.card / 2),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: height * 0.2, vertical: height * 0.12),
                child: image,
              ),
            )
          : image,
    );
  }
}
