import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/photos/application/photo_stamp.dart';
import 'package:uptimex/features/technician/photos/application/photos_providers.dart';
import 'package:uptimex/features/technician/photos/presentation/photo_gallery_screen.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Longest photo caption the app sends. TODO(verify) the server's limit (255 assumed).
const kPhotoCaptionMaxLength = 255;

/// The job's photos as a grid (tap to open the gallery), the photos still on
/// the phone waiting to upload (with their state), and Take photo / Choose from
/// gallery when the server allows (`can_add_photos`).
class PhotosSection extends ConsumerWidget {
  const PhotosSection({required this.detail, super.key});

  final JobDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final jobId = detail.job.id;
    final photos = detail.photos;
    final editable = detail.actions.canAddPhotos && !detail.job.status.isReadOnly;
    final busy = ref.watch(photoUploadProvider(jobId));
    final queued = [
      for (final m in ref.watch(mediaOutboxProvider).value ?? const <MediaItem>[])
        if (m.jobId == jobId) m,
    ];

    return SectionCard(
      title: l10n.sectionPhotos,
      icon: LucideIcons.camera,
      children: [
        if (photos.isEmpty && queued.isEmpty) Text(l10n.photosNone, style: theme.textTheme.bodyMedium),
        if (photos.isNotEmpty)
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            children: [
              for (final (i, p) in photos.indexed)
                _PhotoThumb(
                  key: ValueKey('photos.thumb.${p.id}'),
                  jobId: jobId,
                  photo: p,
                  index: i,
                  onOpen: () => unawaited(
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        fullscreenDialog: true,
                        builder: (_) => PhotoGalleryScreen(jobId: jobId, photos: photos, initialIndex: i),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        if (queued.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.photosWaiting(queued.length), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            key: const Key('photos.queued'),
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            children: [for (final m in queued) _QueuedThumb(key: ValueKey('photos.queued.${m.id}'), item: m)],
          ),
        ],
        if (busy) ...[const SizedBox(height: AppSpacing.md), const LinearProgressIndicator()],
        if (editable) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('photos.camera'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
                  onPressed: busy
                      ? null
                      : () => unawaited(
                          addPhotos(context, ref, jobId, PhotoSourceKind.camera, jobNumber: detail.job.number),
                        ),
                  icon: const Icon(LucideIcons.camera, size: 20),
                  label: Text(l10n.takePhoto),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('photos.gallery'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
                  onPressed: busy
                      ? null
                      : () => unawaited(
                          addPhotos(context, ref, jobId, PhotoSourceKind.gallery, jobNumber: detail.job.number),
                        ),
                  icon: const Icon(LucideIcons.images, size: 20),
                  label: Text(l10n.chooseFromGallery),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Pick → review and caption → into the media outbox → upload. Offline, the photos stay
/// on the phone and upload later; a rejected upload points to the Sync screen.
Future<void> addPhotos(
  BuildContext context,
  WidgetRef ref,
  String jobId,
  PhotoSourceKind source, {
  String? jobNumber,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void say(String text, {SnackBarAction? action}) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), action: action));

  List<PhotoUpload> picked;
  try {
    picked = await ref.read(photoPickerProvider)(source);
  } on PhotoAccessDenied catch (e) {
    // Banner 9 (permission needed), as a snackbar with the way out.
    final openSettings = ref.read(openAppSettingsProvider);
    say(
      e.source == PhotoSourceKind.camera ? l10n.cameraDenied : l10n.galleryDenied,
      action: SnackBarAction(label: l10n.openSettings, onPressed: () => unawaited(openSettings())),
    );
    return;
  }
  if (picked.isEmpty || !context.mounted) return;
  if (ref.read(photoStampProvider)) {
    // Optional watermark (Profile): job number and time, burnt in before review.
    final text = stampText(jobNumber: jobNumber, at: ref.read(clockProvider)());
    picked = [for (final p in picked) await stampUpload(p, text)];
    if (!context.mounted) return;
  }

  final batch = await showModalBottomSheet<({List<PhotoUpload> photos, String caption})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => AddPhotosSheet(photos: picked),
  );
  if (batch == null || batch.photos.isEmpty) return;

  final outcome = await ref.read(photoUploadProvider(jobId).notifier).upload(batch.photos, caption: batch.caption);
  switch (outcome) {
    case null:
      return;
    case Sent():
      say(l10n.photosUploaded);
    case Queued():
      say(l10n.photosQueued);
    case Rejected(:final failure):
      say(
        failure.message(l10n),
        action: context.mounted
            ? SnackBarAction(label: l10n.reviewAction, onPressed: () => unawaited(context.push(AppRoutes.sync)))
            : null,
      );
  }
}

/// Review the picked photos (remove any), add one caption, then upload.
class AddPhotosSheet extends StatefulWidget {
  const AddPhotosSheet({required this.photos, super.key});

  final List<PhotoUpload> photos;

  @override
  State<AddPhotosSheet> createState() => _AddPhotosSheetState();
}

class _AddPhotosSheetState extends State<AddPhotosSheet> {
  late final List<PhotoUpload> _photos = [...widget.photos];
  final _caption = TextEditingController();

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.addPhotos, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 104,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, i) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        child: Image.memory(
                          _photos[i].bytes,
                          width: 104,
                          height: 104,
                          fit: BoxFit.cover,
                          cacheWidth: 312,
                          errorBuilder: (_, _, _) => const SkeletonBox(width: 104, height: 104),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton.filledTonal(
                          key: ValueKey('photos.unpick.$i'),
                          tooltip: l10n.removeFromSelection,
                          onPressed: () => setState(() => _photos.removeAt(i)),
                          icon: const Icon(LucideIcons.x, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const Key('photos.caption'),
                controller: _caption,
                maxLength: kPhotoCaptionMaxLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.photoCaptionLabel, hintText: l10n.photoCaptionHint),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                key: const Key('photos.upload'),
                label: l10n.uploadPhotos(_photos.length),
                icon: LucideIcons.upload,
                onPressed: _photos.isEmpty
                    ? null
                    : () => Navigator.of(context).pop((photos: _photos, caption: _caption.text.trim())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoThumb extends ConsumerWidget {
  const _PhotoThumb({required this.jobId, required this.photo, required this.index, required this.onOpen, super.key});

  final String jobId;
  final JobPhoto photo;
  final int index;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final key = (jobId: jobId, photoId: photo.id);
    final bytes = ref.watch(jobPhotoBytesProvider(key));
    final label = [l10n.openPhoto(index + 1), ?photo.caption].join('. ');

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: InkWell(
            // A failed thumbnail retries on tap; a loaded one opens the gallery.
            onTap: bytes.hasError ? () => ref.invalidate(jobPhotoBytesProvider(key)) : onOpen,
            child: bytes.when(
              data: (b) => Image.memory(b, fit: BoxFit.cover, cacheWidth: 360, gaplessPlayback: true),
              loading: () => const SkeletonBox(),
              error: (_, _) => Center(child: Icon(LucideIcons.imageOff, color: context.brandColors.mutedText)),
            ),
          ),
        ),
      ),
    );
  }
}

/// A photo still on the phone: its local file, with a badge for its upload state.
class _QueuedThumb extends StatelessWidget {
  const _QueuedThumb({required this.item, super.key});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.statusColors;
    final (IconData icon, Color color, String label) = switch (item.status) {
      MediaStatus.pending => (LucideIcons.cloudUpload, colors.paused.foreground, l10n.photoStateWaiting),
      MediaStatus.uploading => (LucideIcons.refreshCw, colors.dispatched.foreground, l10n.photoStateUploading),
      MediaStatus.failed => (LucideIcons.circleAlert, colors.danger.foreground, l10n.photoStateFailed),
      MediaStatus.missing => (LucideIcons.fileX, colors.danger.foreground, l10n.photoStateMissing),
    };
    return Semantics(
      label: [label, ?item.caption].join('. '),
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.status == MediaStatus.missing)
              ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest)
            else
              Image.file(
                File(item.filePath),
                fit: BoxFit.cover,
                cacheWidth: 360,
                errorBuilder: (_, _, _) => ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest),
              ),
            Positioned(
              right: AppSpacing.xs,
              bottom: AppSpacing.xs,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Icon(icon, size: 16, color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
