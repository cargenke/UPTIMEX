import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show NotifierProviderFamily;
import 'package:uptimex/core/theme/app_colors.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';

/// The strokes drawn on the signature pad, in pad coordinates.
@immutable
class SignatureStrokes {
  const SignatureStrokes([this.strokes = const []]);

  final List<List<Offset>> strokes;

  /// Least ink, in logical pixels, that counts as a real signature (not a tap or a dot).
  static const minInkLength = 120.0;

  bool get isEmpty => strokes.isEmpty;

  double get inkLength {
    var total = 0.0;
    for (final s in strokes) {
      for (var i = 1; i < s.length; i++) {
        total += (s[i] - s[i - 1]).distance;
      }
    }
    return total;
  }

  /// The spec needs a REAL drawn signature before Complete.
  bool get isMeaningful => inkLength >= minInkLength;

  SignatureStrokes startStroke(Offset p) => SignatureStrokes([
    ...strokes,
    [p],
  ]);

  SignatureStrokes extend(Offset p) {
    if (strokes.isEmpty) return startStroke(p);
    return SignatureStrokes([
      ...strokes.sublist(0, strokes.length - 1),
      [...strokes.last, p],
    ]);
  }

  SignatureStrokes undo() => strokes.isEmpty ? this : SignatureStrokes(strokes.sublist(0, strokes.length - 1));
}

/// Paints [strokes]; shared by the live pad and the PNG export.
void paintSignature(Canvas canvas, SignatureStrokes strokes, {double strokeWidth = 3, double scale = 1}) {
  final paint = Paint()
    ..color = AppColors.signatureInk
    ..strokeWidth = strokeWidth * scale
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  for (final s in strokes.strokes) {
    if (s.length == 1) {
      canvas.drawCircle(s.first * scale, strokeWidth * scale / 2, paint..style = PaintingStyle.fill);
      paint.style = PaintingStyle.stroke;
      continue;
    }
    final path = Path()..moveTo(s.first.dx * scale, s.first.dy * scale);
    for (final p in s.skip(1)) {
      path.lineTo(p.dx * scale, p.dy * scale);
    }
    canvas.drawPath(path, paint);
  }
}

/// Renders the signature as a PNG: dark ink on white, [exportWidth] px wide.
Future<Uint8List> exportSignaturePng(SignatureStrokes strokes, Size padSize, {double exportWidth = 900}) async {
  final scale = exportWidth / padSize.width;
  final w = exportWidth.round();
  final h = (padSize.height * scale).round();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = AppColors.signaturePaper);
  paintSignature(canvas, strokes, scale: scale);
  final image = await recorder.endRecording().toImage(w, h);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('PNG export failed');
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// A signature captured on this phone, waiting to be sent with POST /complete (Phase 5).
@immutable
class SignatureDraft {
  const SignatureDraft({required this.png, required this.capturedAt});

  final Uint8List png;
  final DateTime capturedAt;

  /// The format /complete expects: `data:image/png;base64,...`.
  String get dataUri => 'data:image/png;base64,${base64Encode(png)}';
}

/// The signature draft per job, kept on the phone until /complete is sent.
class SignatureDraftController extends Notifier<SignatureDraft?> {
  SignatureDraftController(this.jobId);

  final String jobId;

  String? get _user => ref.read(currentUserKeyProvider);

  @override
  SignatureDraft? build() {
    unawaited(Future.microtask(_load));
    return null;
  }

  Future<void> _load() async {
    final user = _user;
    if (user == null) return;
    final row = await ref.read(localStoreProvider).readDraft(user, DraftEntry.signatureKey(jobId));
    if (row == null || !ref.mounted || state != null) return;
    try {
      final m = jsonDecode(row.json) as Map<String, dynamic>;
      state = SignatureDraft(
        png: base64Decode(m['png'] as String),
        capturedAt: DateTime.parse(m['captured_at'] as String),
      );
    } on Object {
      // An unreadable draft is ignored; the customer signs again.
    }
  }

  void save(SignatureDraft draft) {
    state = draft;
    final user = _user;
    if (user == null) return;
    unawaited(
      ref
          .read(localStoreProvider)
          .writeDraft(
            DraftEntry(
              userId: user,
              key: DraftEntry.signatureKey(jobId),
              jobId: jobId,
              updatedAt: draft.capturedAt,
              json: jsonEncode({'png': base64Encode(draft.png), 'captured_at': draft.capturedAt.toIso8601String()}),
            ),
          ),
    );
  }

  void discard() {
    state = null;
    final user = _user;
    if (user != null) unawaited(ref.read(localStoreProvider).removeDraft(user, DraftEntry.signatureKey(jobId)));
  }
}

final NotifierProviderFamily<SignatureDraftController, SignatureDraft?, String> signatureDraftProvider =
    NotifierProvider.family<SignatureDraftController, SignatureDraft?, String>(SignatureDraftController.new);
