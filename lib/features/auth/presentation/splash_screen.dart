import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/status_bar.dart';
import 'package:uptimex/features/auth/presentation/app_wordmark.dart';

/// Shown while the saved session is checked. Plain surface, no photo.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return StatusBarStyle(
      background: surface,
      child: Scaffold(
        backgroundColor: surface,
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppWordmark(showTagline: false),
              SizedBox(height: AppSpacing.xl),
              SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
