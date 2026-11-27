import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';

/// A pulsing placeholder block for loading states. Respects "reduce motion".
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({this.height = 16, this.width, this.radius = 8, super.key});

  final double height;
  final double? width;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 0.7;
    } else if (!_c.isAnimating) {
      unawaited(_c.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.brandColors.border;
    return FadeTransition(
      opacity: _c,
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// A card-shaped skeleton matching a job row.
class SkeletonJobCard extends StatelessWidget {
  const SkeletonJobCard({this.tall = false, super.key});

  final bool tall;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                SkeletonBox(width: 96, height: 22, radius: AppRadius.chip),
                SizedBox(width: AppSpacing.sm),
                SkeletonBox(width: 72, height: 22, radius: AppRadius.chip),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const SkeletonBox(width: 180, height: 18),
            const SizedBox(height: AppSpacing.sm),
            const SkeletonBox(width: 240),
            if (tall) ...[
              const SizedBox(height: AppSpacing.lg),
              const SkeletonBox(
                height: AppSizes.primaryButtonHeight,
                radius: AppRadius.card,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
