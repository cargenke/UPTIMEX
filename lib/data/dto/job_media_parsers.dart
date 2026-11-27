import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/dto/catalogue_dto.dart';
import 'package:uptimex/domain/entities/job_media.dart';

// Parsers for the job's parts, photos and signature.
// Confirmed on hive-test (2026-11-12, test/fixtures/real/job_detail_completed.json):
//   parts[]:   { id, name, code, quantity, unit_cost, total, added_at }
//   photos[]:  { id, caption, by, added_at, url }
//   signature: { signed_at, url }  (null until signed)
// The other names tried below are kept as fallbacks in case the API changes.

/// Reads a field from the item or from a nested `product` object.
Object? _fromItemOrProduct(Map<String, dynamic> m, List<String> keys, List<String> productKeys) =>
    readFirst(m, keys) ??
    switch (asMap(m['product'])) {
      final p? => readFirst(p, productKeys),
      null => null,
    };

JobPart? parseJobPart(Map<String, dynamic> m) {
  final id = asString(m['id']);
  if (id == null) return null; // can't be removed without an id
  return JobPart(
    id: id,
    productId: asString(readFirst(m, ['product_id', 'part_id']) ?? asMap(m['product'])?['id']),
    code: asString(_fromItemOrProduct(m, ['code', 'product_code', 'part_code', 'sku'], ['code', 'sku'])),
    name: asString(_fromItemOrProduct(m, ['name', 'product_name', 'part_name', 'description'], ['name'])),
    quantity: asDouble(readFirst(m, ['quantity', 'qty'])) ?? 1,
    unitPrice: asDouble(_fromItemOrProduct(m, ['unit_cost', 'unit_price', 'price'], ['price'])),
    lineTotal: asDouble(readFirst(m, ['total', 'line_total', 'subtotal', 'amount'])),
  );
}

JobPhoto? parseJobPhoto(Map<String, dynamic> m) {
  final id = asString(m['id']);
  if (id == null) return null; // can't be fetched without an id
  return JobPhoto(
    id: id,
    caption: asString(readFirst(m, ['caption', 'description', 'title'])),
    takenBy: asString(readFirst(m, ['by', 'taken_by', 'uploaded_by'])),
    takenAt: asDateTime(readFirst(m, ['added_at', 'taken_at', 'created_at', 'uploaded_at'])),
  );
}

/// `signature` may be null, a URL / data URI string, `true`, or an object.
SignatureInfo? parseSignature(Object? v) {
  if (v == null || v == false) return null;
  if (v is String) return v.trim().isEmpty ? null : const SignatureInfo();
  final m = asMap(v);
  if (m != null) {
    return SignatureInfo(
      signedBy: asString(readFirst(m, ['signed_by', 'name', 'signer_name', 'signatory'])),
      signedAt: asDateTime(readFirst(m, ['signed_at', 'created_at'])),
    );
  }
  return const SignatureInfo();
}

extension CatalogueResultToEntity on CatalogueResult {
  PartsCatalogue toEntity() => PartsCatalogue(
    productLine: productLine,
    items: [
      for (final i in items) CatalogueItem(id: i.id, code: i.code, name: i.name, price: i.price, stock: i.stock),
    ],
  );
}
