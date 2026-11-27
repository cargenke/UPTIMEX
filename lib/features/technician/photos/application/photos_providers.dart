import 'package:app_settings/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily, NotifierProviderFamily;
import 'package:image_picker/image_picker.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/data/sync/image_disk_cache.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';

T _unwrap<T>(Result<T> r) => switch (r) {
  Ok(:final value) => value,
  Err(:final failure) => throw failure,
};

typedef PhotoKey = ({String jobId, String photoId});

/// A protected job photo, downloaded with the auth header, kept in memory for the
/// session and on disk (`ImageDiskCache`) after that.
final FutureProviderFamily<Uint8List, PhotoKey> jobPhotoBytesProvider = FutureProvider.family<Uint8List, PhotoKey>(
  (ref, k) => _cachedImage(
    ref,
    ImageDiskCache.photoKey(k.jobId, k.photoId),
    () => ref.watch(jobsRepositoryProvider).photo(k.jobId, k.photoId),
  ),
);

/// The disk copy if there is one, else the server's (then kept on disk).
Future<Uint8List> _cachedImage(Ref ref, String key, Future<Result<Uint8List>> Function() fetch) async {
  final disk = ref.watch(imageDiskCacheProvider);
  if (disk?.read(key) case final bytes?) return bytes;
  final bytes = _unwrap(await fetch());
  disk?.write(key, bytes);
  return bytes;
}

/// The protected customer signature of a job.
final FutureProviderFamily<Uint8List, String> jobSignatureBytesProvider = FutureProvider.family<Uint8List, String>(
  (ref, jobId) => _cachedImage(
    ref,
    ImageDiskCache.signatureKey(jobId),
    () => ref.watch(jobsRepositoryProvider).signature(jobId),
  ),
);

// ---- Picking ----

enum PhotoSourceKind { camera, gallery }

/// The camera or gallery access was refused (or is restricted).
class PhotoAccessDenied implements Exception {
  const PhotoAccessDenied(this.source);
  final PhotoSourceKind source;
}

/// Picks photos already resized and compressed for upload. Returns an empty list
/// when the technician cancels; throws [PhotoAccessDenied].
typedef PhotoPicker = Future<List<PhotoUpload>> Function(PhotoSourceKind source);

/// image_picker does the resize (long edge 1600 px) and JPEG compression (quality 80),
/// and keeps the photo upright.
class ImagePickerPhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static const maxEdge = 1600.0;
  static const quality = 80;

  /// Most photos per batch. TODO(verify) the server's limit.
  static const maxPerBatch = 10;

  Future<List<PhotoUpload>> pick(PhotoSourceKind source) async {
    try {
      final files = switch (source) {
        PhotoSourceKind.camera => [
          ?await _picker.pickImage(
            source: ImageSource.camera,
            maxWidth: maxEdge,
            maxHeight: maxEdge,
            imageQuality: quality,
          ),
        ],
        PhotoSourceKind.gallery => await _picker.pickMultiImage(
          maxWidth: maxEdge,
          maxHeight: maxEdge,
          imageQuality: quality,
          limit: maxPerBatch,
        ),
      };
      return [
        for (final f in files.take(maxPerBatch))
          PhotoUpload(bytes: await f.readAsBytes(), filename: f.name, mimeType: f.mimeType ?? mimeFromName(f.name)),
      ];
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied') || e.code.contains('permission')) throw PhotoAccessDenied(source);
      rethrow;
    }
  }
}

String mimeFromName(String name) => switch (name.split('.').last.toLowerCase()) {
  'png' => 'image/png',
  'heic' || 'heif' => 'image/heic',
  'webp' => 'image/webp',
  _ => 'image/jpeg',
};

final photoPickerProvider = Provider<PhotoPicker>((ref) => ImagePickerPhotoPicker().pick);

/// Opens this app's page in the phone's settings (to allow the camera or photos).
final openAppSettingsProvider = Provider<Future<void> Function()>((ref) => AppSettings.openAppSettings);

// ---- Uploading ----

/// Puts new photos in the media outbox (copied into app storage first) and
/// starts uploading. The state is true while that's under way.
class PhotoUploadController extends Notifier<bool> {
  PhotoUploadController(this.jobId);

  final String jobId;

  @override
  bool build() => false;

  /// Sent: all uploaded. Queued: saved on the phone, uploading when there's signal.
  Future<WriteOutcome?> upload(List<PhotoUpload> photos, {String? caption}) async {
    if (state || photos.isEmpty) return null;
    state = true;
    final outcome = await ref.read(syncEngineProvider).enqueuePhotos(jobId, photos, caption: caption);
    if (ref.mounted) state = false;
    return outcome;
  }
}

final NotifierProviderFamily<PhotoUploadController, bool, String> photoUploadProvider =
    NotifierProvider.family<PhotoUploadController, bool, String>(PhotoUploadController.new);
