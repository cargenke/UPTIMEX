import 'package:flutter/foundation.dart';

/// A part used on a job (`parts[]` in GET /jobs/{id}). Confirmed:
/// `{ id, name, code, quantity, unit_cost, total, added_at }`.
@immutable
class JobPart {
  const JobPart({
    required this.id,
    this.productId,
    this.code,
    this.name,
    this.quantity = 1,
    this.unitPrice,
    this.lineTotal,
  });

  /// The job-part id, used by DELETE /jobs/{id}/parts/{part_id}.
  final String id;
  final String? productId;
  final String? code;
  final String? name;
  final double quantity;

  /// KES. May be 0 or null (price on request).
  final double? unitPrice;
  final double? lineTotal;

  /// The server's line total, else quantity × unit price.
  double? get total => lineTotal ?? (unitPrice == null ? null : unitPrice! * quantity);
}

/// A photo on a job (`photos[]` in GET /jobs/{id}). The image itself is protected:
/// load it with GET /jobs/{id}/photos/{photo_id}, never with a plain network image.
/// Confirmed: `{ id, caption, by, added_at, url }`.
@immutable
class JobPhoto {
  const JobPhoto({required this.id, this.caption, this.takenBy, this.takenAt});

  final String id;
  final String? caption;

  /// Who added it (`by`).
  final String? takenBy;
  final DateTime? takenAt;
}

/// The customer's signature on a completed job. The image is protected:
/// GET /jobs/{id}/signature.
/// Confirmed: `{ signed_at, url }` once signed (no signer name), else null.
@immutable
class SignatureInfo {
  const SignatureInfo({this.signedBy, this.signedAt});

  final String? signedBy;
  final DateTime? signedAt;
}

/// GET /jobs/{id}/parts/catalogue?q= (confirmed). Results are limited to the
/// job's product line.
@immutable
class CatalogueItem {
  const CatalogueItem({required this.id, this.code, this.name, this.price, this.stock});

  final String id;
  final String? code;
  final String? name;

  /// KES. 0 or null means price on request.
  final double? price;

  /// Null when the server doesn't track stock (null in every sample).
  final double? stock;

  bool get hasPrice => (price ?? 0) > 0;
}

@immutable
class PartsCatalogue {
  const PartsCatalogue({required this.items, this.productLine});

  final List<CatalogueItem> items;
  final String? productLine;
}

/// A photo ready to upload: already resized (long edge 1600 px) and compressed (JPEG ~80).
@immutable
class PhotoUpload {
  const PhotoUpload({required this.bytes, required this.filename, this.mimeType = 'image/jpeg'});

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}
