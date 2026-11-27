import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/report.dart';

/// What each queued mutation carries. Keys starting with `_` are for the app
/// only (labels for the Sync screen) and are never sent to the API.
abstract final class Payload {
  static const jobNumber = '_job_number';
  static const reason = 'reason';
  static const report = 'report';
  static const signature = 'signature';
  static const productId = 'product_id';
  static const quantity = 'quantity';
  static const partId = 'part_id';

  /// The local id given to a part added offline, until the server assigns one.
  static const tempId = '_temp_id';
  static const name = '_name';
  static const code = '_code';
  static const price = '_price';

  static const tempPartPrefix = 'local-';
}

Map<String, Object?> reportDraftToMap(ReportDraft d) => {
  'technician_notes': d.technicianNotes,
  'technician_recommendation': d.technicianRecommendation,
  'customer_comments': d.customerComments,
  'travel_minutes': d.travelMinutes,
  'work_minutes': d.workMinutes,
  'break_minutes': d.breakMinutes,
  'answers': d.answers,
  'sub_job_id': d.subJobId,
  'work_location': d.workLocation,
  'work_latitude': d.workLatitude,
  'work_longitude': d.workLongitude,
};

ReportDraft reportDraftFromMap(Object? raw) {
  final m = asMap(raw) ?? const <String, dynamic>{};
  String text(String key) => m[key] is String ? m[key] as String : '';
  // Drafts saved before Nov 2026 have no sub job / location keys: they read as empty.
  return ReportDraft(
    technicianNotes: text('technician_notes'),
    technicianRecommendation: text('technician_recommendation'),
    customerComments: text('customer_comments'),
    travelMinutes: asInt(m['travel_minutes']),
    workMinutes: asInt(m['work_minutes']),
    breakMinutes: asInt(m['break_minutes']),
    answers: Map<String, Object?>.from(asMap(m['answers']) ?? const {}),
    subJobId: asString(m['sub_job_id']),
    workLocation: text('work_location'),
    workLatitude: asDouble(m['work_latitude']),
    workLongitude: asDouble(m['work_longitude']),
  );
}
