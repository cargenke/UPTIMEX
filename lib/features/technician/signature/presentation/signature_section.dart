import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_colors.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/photos/application/photos_providers.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// The customer signature: the server's (after completion), else the draft
/// saved on this phone, else a prompt to capture one when the job needs it.
class SignatureSection extends ConsumerWidget {
  const SignatureSection({required this.detail, this.alwaysShow = false, super.key});

  final JobDetail detail;

  /// Show even when the job doesn't need a signature (the completion wizard offers an optional one).
  final bool alwaysShow;

  /// Whether the section has anything to show.
  static bool isRelevant(JobDetail d, SignatureDraft? draft) => d.requiresSignature || d.hasSignature || draft != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final jobId = detail.job.id;
    final draft = ref.watch(signatureDraftProvider(jobId));
    if (!alwaysShow && !isRelevant(detail, draft)) return const SizedBox.shrink();
    final editable = !detail.job.status.isReadOnly;
    void capture() => unawaited(context.push(AppRoutes.jobSignature(jobId)));
    final muted = theme.textTheme.bodySmall?.copyWith(color: context.brandColors.mutedText);

    final List<Widget> children;
    if (detail.signature case final sig?) {
      final image = ref.watch(jobSignatureBytesProvider(jobId));
      children = [
        _Paper(
          child: image.when(
            data: _image,
            loading: () => const SkeletonBox(height: 120),
            error: (_, _) => Center(child: Text(l10n.signatureLoadFailed)),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          [
            if (sig.signedBy case final by?) l10n.signedBy(by) else l10n.signatureCaptured,
            if (sig.signedAt case final at?) formatDateTime(at),
          ].join(' · '),
          style: muted,
        ),
      ];
    } else if (draft != null) {
      children = [
        _Paper(key: const Key('signature.draft'), child: _image(draft.png)),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Icon(LucideIcons.smartphone, size: 16, color: context.brandColors.mutedText),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: Text(l10n.signatureSavedLocal, style: muted)),
          ],
        ),
        if (editable) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              TextButton.icon(onPressed: capture, icon: const Icon(LucideIcons.penLine), label: Text(l10n.signAgain)),
              TextButton.icon(
                key: const Key('signature.delete'),
                onPressed: () => unawaited(_confirmDelete(context, ref)),
                icon: const Icon(LucideIcons.trash2),
                label: Text(l10n.deleteSignature),
              ),
            ],
          ),
        ],
      ];
    } else {
      children = [
        Text(
          detail.requiresSignature ? l10n.signatureRequiredNote : l10n.signatureOptionalNote,
          style: theme.textTheme.bodyMedium,
        ),
        if (editable) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const Key('signature.capture'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
            onPressed: capture,
            icon: const Icon(LucideIcons.penLine, size: 20),
            label: Text(l10n.captureSignature),
          ),
        ],
      ];
    }

    // Carries its own top gap, so nothing is left behind when the section is hidden.
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: SectionCard(title: l10n.sectionSignature, icon: LucideIcons.signature, children: children),
    );
  }

  /// The customer has usually left by now, so a stray tap must not erase their signature.
  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.deleteSignatureConfirmTitle),
        content: Text(l10n.deleteSignatureConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l10n.cancel)),
          TextButton(
            key: const Key('signature.delete.confirm'),
            style: TextButton.styleFrom(foregroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l10n.deleteSignature),
          ),
        ],
      ),
    );
    if (ok ?? false) ref.read(signatureDraftProvider(detail.job.id).notifier).discard();
  }

  static Widget _image(Uint8List png) => Image.memory(png, height: 120, fit: BoxFit.contain, gaplessPlayback: true);
}

/// White "paper" behind a signature, also in dark mode, so the dark ink stays visible.
class _Paper extends StatelessWidget {
  const _Paper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    height: 136,
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.sm),
    decoration: BoxDecoration(
      color: AppColors.signaturePaper,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(color: context.brandColors.border),
    ),
    child: child,
  );
}
