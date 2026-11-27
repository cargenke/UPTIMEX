import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Downloaded job photos and signatures, kept in the OS cache directory so they
/// open offline and aren't downloaded again. A photo never changes once uploaded,
/// so a cached copy can't go stale. The OS may clear this folder; that only costs
/// a re-download. Cleared on explicit sign-out (customer images on a shared phone).
class ImageDiskCache {
  ImageDiskCache(this.dir);

  final Directory dir;

  File _file(String key) =>
      File('${dir.path}${Platform.pathSeparator}${key.replaceAll(RegExp('[^A-Za-z0-9_.-]'), '_')}');

  Uint8List? read(String key) {
    try {
      final f = _file(key);
      return f.existsSync() ? f.readAsBytesSync() : null;
    } on FileSystemException {
      return null;
    }
  }

  void write(String key, Uint8List bytes) {
    try {
      if (!dir.existsSync()) dir.createSync(recursive: true);
      _file(key).writeAsBytesSync(bytes, flush: true);
    } on FileSystemException {
      // Best effort: the image still shows from memory.
    }
  }

  void clear() {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Best effort.
    }
  }

  static String photoKey(String jobId, String photoId) => 'photo_${jobId}_$photoId';
  static String signatureKey(String jobId) => 'signature_$jobId';
}

/// Set in main() to `<cache>/images`. Null (no disk cache) unless overridden.
final imageDiskCacheProvider = Provider<ImageDiskCache?>((ref) => null);
