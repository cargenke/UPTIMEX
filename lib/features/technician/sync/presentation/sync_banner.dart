import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_labels.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// The one connectivity banner for a main screen (Today, Jobs, Job detail),
/// chosen by [pickBanner]: failed sync > conflict > offline > pending uploads >
/// syncing; "All changes synced" shows for 3 seconds after the queue empties.
/// It sits in the layout (pushes content down) and adds its own bottom gap.
class SyncBanner extends ConsumerStatefulWidget {
  const SyncBanner({super.key});

  static const syncedFor = Duration(seconds: 3);

  @override
  ConsumerState<SyncBanner> createState() => _SyncBannerState();
}

class _SyncBannerState extends ConsumerState<SyncBanner> {
  bool _justSynced = false;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    ref.listenManual(syncStatusProvider.select((s) => s.lastSyncedAt), (prev, next) {
      if (next == null || next == prev) return;
      _hide?.cancel();
      setState(() => _justSynced = true);
      _hide = Timer(SyncBanner.syncedFor, () {
        if (mounted) setState(() => _justSynced = false);
      });
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _openSync() => unawaited(context.push(AppRoutes.sync));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(syncStatusProvider);
    final kind = pickBanner(s, justSynced: _justSynced && s.unsent == 0);
    if (kind == null) return const SizedBox.shrink();

    final Widget banner = switch (kind) {
      SyncBannerKind.failed => () {
        final first = s.failedChanges.firstOrNull;
        final what = first != null
            ? '${jobLabel(ref, first.jobId, payload: first.payload)}: ${describeChange(l10n, first)}'
            : '${jobLabel(ref, s.failedPhotos.first.jobId)}: ${l10n.mutPhoto}';
        return StatusBanner(
          key: const Key('sync.banner.failed'),
          tone: BannerTone.danger,
          icon: LucideIcons.circleAlert,
          title: l10n.bannerFailedTitle(s.failedChanges.length + s.failedPhotos.length),
          detail: l10n.bannerFailedDetail(what),
          actionLabel: l10n.reviewAction,
          onAction: _openSync,
        );
      }(),
      SyncBannerKind.conflict => () {
        final c = s.conflicts.first;
        final unsent =
            s.changes.where((x) => x.jobId == c.jobId).length + s.photos.where((p) => p.jobId == c.jobId).length;
        final engine = ref.read(syncEngineProvider);
        final messenger = ScaffoldMessenger.of(context);
        Future<void> resolve({required bool keepMine}) async {
          await engine.resolveConflict(c.jobId, keepMine: keepMine);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(keepMine ? l10n.conflictKeptMine : l10n.conflictUsedOffice)));
        }

        return StatusBanner(
          key: const Key('sync.banner.conflict'),
          tone: BannerTone.danger,
          icon: LucideIcons.gitMerge,
          title: l10n.bannerConflictTitle(jobLabel(ref, c.jobId, payload: c.payload)),
          detail: [
            ?rejectionText(l10n, error: c.error, httpStatus: c.httpStatus),
            l10n.bannerConflictDetail(unsent),
          ].join(' '),
          footer: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              OutlinedButton(
                key: const Key('sync.keepMine'),
                onPressed: () => unawaited(resolve(keepMine: true)),
                child: Text(l10n.keepMyWork),
              ),
              OutlinedButton(
                key: const Key('sync.useOffice'),
                onPressed: () => unawaited(resolve(keepMine: false)),
                child: Text(l10n.useOfficeVersion),
              ),
            ],
          ),
        );
      }(),
      SyncBannerKind.offline => StatusBanner(
        key: const Key('sync.banner.offline'),
        tone: BannerTone.neutral,
        icon: LucideIcons.wifiOff,
        title: l10n.bannerOfflineTitle,
        detail: l10n.bannerOfflineDetail,
      ),
      SyncBannerKind.pendingUploads => StatusBanner(
        key: const Key('sync.banner.pendingUploads'),
        tone: BannerTone.warning,
        icon: LucideIcons.cloudUpload,
        title: l10n.bannerPendingUploadsTitle(s.pendingPhotos),
        detail: l10n.bannerPendingUploadsDetail,
        onTap: _openSync,
      ),
      SyncBannerKind.syncing => StatusBanner(
        key: const Key('sync.banner.syncing'),
        tone: BannerTone.info,
        icon: LucideIcons.refreshCw,
        title: l10n.bannerSyncingTitle(s.pendingChanges),
        onTap: _openSync,
      ),
      SyncBannerKind.synced => StatusBanner(
        key: const Key('sync.banner.synced'),
        tone: BannerTone.success,
        icon: LucideIcons.circleCheck,
        title: l10n.bannerSyncedTitle,
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: banner,
    );
  }
}
