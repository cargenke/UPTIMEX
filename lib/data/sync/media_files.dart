import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Photo files waiting to upload, kept in app storage (not the temp cache, which
/// the OS may clear). Synchronous IO: the files are small (about 300 KB after
/// compression) and this keeps them safe from the moment they're taken.
class MediaFiles {
  MediaFiles(this.dir);

  final Directory dir;

  /// Writes [bytes] as `<id>.<ext>` and returns the path.
  String save(String id, Uint8List bytes, String filename) {
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final dot = filename.lastIndexOf('.');
    final ext = dot < 0 ? 'jpg' : filename.substring(dot + 1).toLowerCase();
    final path = '${dir.path}${Platform.pathSeparator}$id.$ext';
    File(path).writeAsBytesSync(bytes, flush: true);
    return path;
  }

  /// Null when the file has gone (e.g. cleared by the OS or the user).
  Uint8List? read(String path) {
    final f = File(path);
    return f.existsSync() ? f.readAsBytesSync() : null;
  }

  void delete(String path) {
    try {
      File(path).deleteSync();
    } on FileSystemException {
      // Already gone.
    }
  }
}

/// Set in main() to `<application support>/outbox`; tests use a temp directory.
final mediaFilesProvider = Provider<MediaFiles>(
  (ref) => throw UnimplementedError('mediaFilesProvider must be overridden (see main.dart)'),
);
