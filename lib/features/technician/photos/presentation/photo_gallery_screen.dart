import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/photos/application/photos_providers.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Full-screen photos: swipe between them, pinch or double-tap to zoom.
class PhotoGalleryScreen extends StatefulWidget {
  const PhotoGalleryScreen({required this.jobId, required this.photos, this.initialIndex = 0, super.key});

  final String jobId;
  final List<JobPhoto> photos;
  final int initialIndex;

  @override
  State<PhotoGalleryScreen> createState() => _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState extends State<PhotoGalleryScreen> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final photo = widget.photos[_index];
    final meta = [
      ?photo.caption,
      if (photo.takenBy case final by?) l10n.byPerson(by),
      if (photo.takenAt != null) formatDateTime(photo.takenAt!),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoOf(_index + 1, widget.photos.length))),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: widget.photos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => _ZoomablePhoto(jobId: widget.jobId, photo: widget.photos[i]),
            ),
          ),
          if (meta.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(meta.join(' · '), style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
              ),
            ),
        ],
      ),
    );
  }
}

class _ZoomablePhoto extends ConsumerStatefulWidget {
  const _ZoomablePhoto({required this.jobId, required this.photo});

  final String jobId;
  final JobPhoto photo;

  @override
  ConsumerState<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends ConsumerState<_ZoomablePhoto> {
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _toggleZoom(TapDownDetails d) {
    if (_transform.value.getMaxScaleOnAxis() > 1) {
      _transform.value = Matrix4.identity();
    } else {
      const s = 2.5;
      final p = d.localPosition;
      _transform.value = Matrix4.identity()
        ..translateByDouble(-p.dx * (s - 1), -p.dy * (s - 1), 0, 1)
        ..scaleByDouble(s, s, 1, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final key = (jobId: widget.jobId, photoId: widget.photo.id);
    return ref
        .watch(jobPhotoBytesProvider(key))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ErrorView(error: e, onRetry: () => ref.invalidate(jobPhotoBytesProvider(key))),
            ),
          ),
          data: (bytes) => GestureDetector(
            onDoubleTapDown: _toggleZoom,
            onDoubleTap: () {},
            child: InteractiveViewer(
              transformationController: _transform,
              maxScale: 5,
              child: Center(
                child: Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  semanticLabel: widget.photo.caption ?? l10n.sectionPhotos,
                  errorBuilder: (_, _, _) => Center(child: Text(l10n.photoLoadFailed)),
                ),
              ),
            ),
          ),
        );
  }
}
