import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_colors.dart';
import 'package:uptimex/domain/entities/job_status.dart';

/// A foreground colour plus its tinted background, used by banners and chips.
@immutable
class Tone {
  const Tone(this.foreground, this.container);
  final Color foreground;
  final Color container;

  static Tone lerp(Tone a, Tone b, double t) => Tone(
    Color.lerp(a.foreground, b.foreground, t)!,
    Color.lerp(a.container, b.container, t)!,
  );
}

Tone _tint(Color fg, Color surface, {double alpha = 0.12}) =>
    Tone(fg, Color.alphaBlend(fg.withValues(alpha: alpha), surface));

/// Brand colours that do not fit ColorScheme roles.
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({
    required this.header,
    required this.onHeader,
    required this.accent,
    required this.mutedText,
    required this.border,
  });

  /// Header background. Uses the button red (#D01920), not the brand red
  /// (#EC1C24), because the header carries small white text (the date), and
  /// the spec forbids brand red under small white text.
  final Color header;
  final Color onHeader;

  /// Red for text and icons on the current surface (lighter in dark mode).
  final Color accent;
  final Color mutedText;
  final Color border;

  static const light = BrandColors(
    header: AppColors.primaryRed,
    onHeader: AppColors.white,
    accent: AppColors.primaryRed,
    mutedText: AppColors.lightMuted,
    border: AppColors.lightBorder,
  );

  static const dark = BrandColors(
    header: AppColors.primaryRed,
    onHeader: AppColors.white,
    accent: AppColors.darkAccent,
    mutedText: AppColors.darkMuted,
    border: AppColors.darkBorder,
  );

  @override
  BrandColors copyWith({
    Color? header,
    Color? onHeader,
    Color? accent,
    Color? mutedText,
    Color? border,
  }) => BrandColors(
    header: header ?? this.header,
    onHeader: onHeader ?? this.onHeader,
    accent: accent ?? this.accent,
    mutedText: mutedText ?? this.mutedText,
    border: border ?? this.border,
  );

  @override
  BrandColors lerp(BrandColors? other, double t) {
    if (other == null) return this;
    return BrandColors(
      header: Color.lerp(header, other.header, t)!,
      onHeader: Color.lerp(onHeader, other.onHeader, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

/// Semantic tones for status banners. Never rely on colour alone: every use
/// pairs these with an icon and a text label.
enum BannerTone { neutral, info, warning, danger, success }

/// Job status and banner colours.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.dispatched,
    required this.inProgress,
    required this.paused,
    required this.completed,
    required this.cancelled,
    required this.unknown,
    required this.neutral,
    required this.info,
    required this.warning,
    required this.danger,
    required this.success,
  });

  factory StatusColors.light() {
    const s = AppColors.lightSurface;
    return StatusColors(
      dispatched: _tint(AppColors.statusDispatched, s),
      inProgress: _tint(AppColors.statusInProgress, s),
      paused: _tint(AppColors.statusPaused, s),
      completed: _tint(AppColors.statusCompleted, s),
      cancelled: _tint(AppColors.statusCancelled, s),
      unknown: _tint(AppColors.statusUnknown, s),
      neutral: const Tone(AppColors.lightText, AppColors.lightBorder),
      info: _tint(AppColors.statusDispatched, s),
      warning: _tint(AppColors.statusPaused, s),
      danger: const Tone(AppColors.crimson, AppColors.crimsonContainerLight),
      success: _tint(AppColors.statusCompleted, s),
    );
  }

  factory StatusColors.dark() {
    const s = AppColors.darkSurface;
    return StatusColors(
      dispatched: _tint(AppColors.statusDispatchedDark, s, alpha: 0.16),
      inProgress: _tint(AppColors.statusInProgressDark, s, alpha: 0.16),
      paused: _tint(AppColors.statusPausedDark, s, alpha: 0.16),
      completed: _tint(AppColors.statusCompletedDark, s, alpha: 0.16),
      cancelled: _tint(AppColors.statusCancelledDark, s, alpha: 0.16),
      unknown: _tint(AppColors.statusUnknownDark, s, alpha: 0.16),
      neutral: const Tone(AppColors.darkText, AppColors.darkBorder),
      info: _tint(AppColors.statusDispatchedDark, s, alpha: 0.16),
      warning: _tint(AppColors.statusPausedDark, s, alpha: 0.16),
      danger: const Tone(
        AppColors.crimsonOnDark,
        AppColors.crimsonContainerDark,
      ),
      success: _tint(AppColors.statusCompletedDark, s, alpha: 0.16),
    );
  }

  final Tone dispatched;
  final Tone inProgress;
  final Tone paused;
  final Tone completed;
  final Tone cancelled;
  final Tone unknown;

  final Tone neutral;
  final Tone info;
  final Tone warning;
  final Tone danger;
  final Tone success;

  Tone forStatus(JobStatus status) => switch (status) {
    JobStatus.dispatched => dispatched,
    JobStatus.inProgress => inProgress,
    JobStatus.paused => paused,
    JobStatus.completed || JobStatus.invoiced || JobStatus.paid => completed,
    JobStatus.cancelled => cancelled,
    JobStatus.unknown => unknown,
  };

  Tone forBanner(BannerTone tone) => switch (tone) {
    BannerTone.neutral => neutral,
    BannerTone.info => info,
    BannerTone.warning => warning,
    BannerTone.danger => danger,
    BannerTone.success => success,
  };

  @override
  StatusColors copyWith() => this;

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      dispatched: Tone.lerp(dispatched, other.dispatched, t),
      inProgress: Tone.lerp(inProgress, other.inProgress, t),
      paused: Tone.lerp(paused, other.paused, t),
      completed: Tone.lerp(completed, other.completed, t),
      cancelled: Tone.lerp(cancelled, other.cancelled, t),
      unknown: Tone.lerp(unknown, other.unknown, t),
      neutral: Tone.lerp(neutral, other.neutral, t),
      info: Tone.lerp(info, other.info, t),
      warning: Tone.lerp(warning, other.warning, t),
      danger: Tone.lerp(danger, other.danger, t),
      success: Tone.lerp(success, other.success, t),
    );
  }
}

extension AppThemeX on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
  BrandColors get brandColors => Theme.of(this).extension<BrandColors>()!;
}
