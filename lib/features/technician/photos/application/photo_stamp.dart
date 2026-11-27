import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/domain/entities/job_media.dart';

// Pixel colours burnt into the photo (image data, not app theme colours):
// white text on a translucent black band, readable on any photo.
final img.Color _band = img.ColorRgba8(0, 0, 0, 150);
final img.Color _text = img.ColorRgb8(255, 255, 255);

/// "FSJ-202611-0002 · 12 Nov 2026 09:30".
String stampText({required String? jobNumber, required DateTime at}) =>
    [?jobNumber, DateFormat('d MMM yyyy HH:mm').format(at)].join(' · ');

/// Draws [text] on a band along the bottom of the photo and re-encodes it as
/// JPEG. Returns the input unchanged if it can't be decoded.
Uint8List stampPhoto(Uint8List bytes, String text) {
  final image = img.decodeImage(bytes);
  if (image == null) return bytes;
  final font = image.width >= 1200 ? img.arial48 : img.arial24;
  final band = font.lineHeight + 16;
  img.fillRect(image, x1: 0, y1: image.height - band, x2: image.width, y2: image.height, color: _band);
  img.drawString(image, text, font: font, x: 12, y: image.height - band + 8, color: _text);
  return img.encodeJpg(image, quality: 85);
}

/// Stamps the photo off the UI thread.
Future<PhotoUpload> stampUpload(PhotoUpload p, String text) async {
  final bytes = p.bytes;
  final stamped = await Isolate.run(() => stampPhoto(bytes, text));
  if (identical(stamped, bytes)) return p;
  final dot = p.filename.lastIndexOf('.');
  final base = dot < 0 ? p.filename : p.filename.substring(0, dot);
  return PhotoUpload(bytes: stamped, filename: '$base.jpg');
}

/// Profile setting: stamp new photos with the job number and time (off by default).
class PhotoStampController extends Notifier<bool> {
  static const _key = 'photo_stamp';

  @override
  bool build() {
    unawaited(Future.microtask(_load));
    return false;
  }

  Future<void> _load() async {
    try {
      final v = await ref.read(localStoreProvider).readSetting(_key);
      if (ref.mounted && v != null) state = v == 'true';
    } on Object {
      // Stay off.
    }
  }

  void set({required bool enabled}) {
    state = enabled;
    unawaited(ref.read(localStoreProvider).writeSetting(_key, '$enabled').catchError((Object _) {}));
  }
}

final photoStampProvider = NotifierProvider<PhotoStampController, bool>(PhotoStampController.new);
