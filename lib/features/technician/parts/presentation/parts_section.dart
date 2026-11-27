import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/parts/application/parts_providers.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// "2" for 2.0, "1.5" for 1.5.
String formatQuantity(double q) => q == q.roundToDouble() ? q.toInt().toString() : q.toString();

/// Parts on the job, with remove and Add part when the server allows (`can_add_parts`).
class PartsSection extends ConsumerWidget {
  const PartsSection({required this.detail, super.key});

  final JobDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final jobId = detail.job.id;
    final editable = detail.actions.canAddParts && !detail.job.status.isReadOnly;
    final busy = ref.watch(partsControllerProvider(jobId));
    final total = detail.partsTotalOrSum;

    return SectionCard(
      title: l10n.sectionParts,
      icon: LucideIcons.package,
      children: [
        if (detail.parts.isEmpty) Text(l10n.partsNone, style: theme.textTheme.bodyMedium),
        for (final p in detail.parts)
          _PartRow(
            key: ValueKey('parts.row.${p.id}'),
            part: p,
            removing: busy.contains(PartsController.removeKey(p.id)),
            onRemove: editable ? () => unawaited(_remove(context, ref, p)) : null,
          ),
        if (detail.parts.isNotEmpty && (total ?? 0) > 0) ...[
          const Divider(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerRight,
            child: Text(l10n.partsTotal(formatKes(total!)), style: theme.textTheme.titleSmall),
          ),
        ],
        if (editable) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const Key('parts.add'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
            onPressed: () => unawaited(context.push(AppRoutes.jobParts(jobId), extra: detail.job.number)),
            icon: const Icon(LucideIcons.plus, size: 20),
            label: Text(l10n.addPart),
          ),
        ],
      ],
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, JobPart part) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = part.name ?? part.code ?? l10n.unnamedPart;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.removePartConfirmTitle),
        content: Text(l10n.removePartConfirmBody(name)),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l10n.removeAction)),
        ],
      ),
    );
    if (ok != true) return;
    final outcome = await ref
        .read(partsControllerProvider(detail.job.id).notifier)
        .remove(part, jobNumber: detail.job.number);
    final text = switch (outcome) {
      null => null,
      Sent() => l10n.partRemoved,
      Queued() => l10n.savedOnPhone,
      Rejected(:final failure) => failure.message(l10n),
    };
    if (text == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _PartRow extends StatelessWidget {
  const _PartRow({required this.part, required this.removing, required this.onRemove, super.key});

  final JobPart part;
  final bool removing;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = part.name ?? part.code ?? l10n.unnamedPart;
    final total = part.total;
    final meta = [
      if (part.code != null && part.code != name) part.code!,
      l10n.quantityValue(formatQuantity(part.quantity)),
      if ((part.unitPrice ?? 0) > 0) formatKes(part.unitPrice!),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleSmall),
                  Text(meta, style: theme.textTheme.bodySmall?.copyWith(color: context.brandColors.mutedText)),
                ],
              ),
            ),
          ),
          if (total != null && total > 0) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(formatKes(total), style: theme.textTheme.bodyMedium),
          ],
          if (onRemove != null)
            removing
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.4)),
                  )
                : IconButton(
                    key: ValueKey('parts.remove.${part.id}'),
                    tooltip: l10n.removePart(name),
                    onPressed: onRemove,
                    icon: const Icon(LucideIcons.trash2),
                  ),
        ],
      ),
    );
  }
}
