import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uptimex/core/utils/json_read.dart';

part 'catalogue_dto.freezed.dart';
part 'catalogue_dto.g.dart';

// GET /jobs/{id}/parts/catalogue?q=<search>. Confirmed on hive-test (2026-11-12):
//   { product_line: "Ingersoll Rand", data: [ { id, code, name, price, stock } ] }
// `q` is REQUIRED: an empty q returns 422 { errors: { q: [...] } }. Results are
// limited to the job's product line. price is in KES and may be 0 or null. stock was
// always null in the sample.

@freezed
abstract class CatalogueItemDto with _$CatalogueItemDto {
  const factory CatalogueItemDto({
    @JsonKey(fromJson: asId) @Default('') String id,
    @JsonKey(fromJson: asString) String? code,
    @JsonKey(fromJson: asString) String? name,
    @JsonKey(fromJson: asDouble) double? price,
    @JsonKey(fromJson: asDouble) double? stock,
  }) = _CatalogueItemDto;

  factory CatalogueItemDto.fromJson(Map<String, dynamic> json) => _$CatalogueItemDtoFromJson(json);
}

class CatalogueResult {
  const CatalogueResult({required this.items, this.productLine});

  factory CatalogueResult.fromBody(Object? body) {
    final map = asMap(body);
    final items = <CatalogueItemDto>[];
    for (final m in asMapList(map == null ? body : map['data'])) {
      try {
        final dto = CatalogueItemDto.fromJson(m);
        if (dto.id.isNotEmpty) items.add(dto);
      } on Object {
        // Skip malformed entries.
      }
    }
    return CatalogueResult(
      items: items,
      productLine: asString(map?['product_line']),
    );
  }

  final List<CatalogueItemDto> items;
  final String? productLine;
}
