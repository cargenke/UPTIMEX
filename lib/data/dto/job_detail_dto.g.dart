// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_detail_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobDetailDto _$JobDetailDtoFromJson(Map<String, dynamic> json) => _JobDetailDto(
  job: _jobFromJson(_self(json, 'job')),
  problemDescription: asString(json['problem_description']),
  requestedDate: asDateTime(json['requested_date']),
  expectedDurationMinutes: asInt(json['expected_duration_minutes']),
  dispatchedAt: asDateTime(json['dispatched_at']),
  arrivedAt: asDateTime(json['arrived_at']),
  startedAt: asDateTime(json['started_at']),
  pausedAt: asDateTime(json['paused_at']),
  pauseReason: asString(json['pause_reason']),
  completedAt: asDateTime(json['completed_at']),
  jobType: _jobTypeFromJson(json['job_type']),
  customerDetails: _customerFromJson(json['customer_details']),
  siteDetails: _siteFromJson(json['site_details']),
  equipmentDetails: _equipmentFromJson(json['equipment_details']),
  report: _reportFromJson(json['report']),
  parts: json['parts'] == null ? const [] : _rawList(json['parts']),
  partsTotal: asDouble(json['parts_total']),
  partsProductLine: asString(json['parts_product_line']),
  photos: json['photos'] == null ? const [] : _rawList(json['photos']),
  signature: json['signature'],
  technicianSignature: json['technician_signature'],
  billing: json['billing'],
  conversation: json['conversation'] == null ? const [] : _rawList(json['conversation']),
  timeline: json['timeline'] == null ? const [] : _timelineFromJson(json['timeline']),
  actions: json['actions'] == null ? const JobActionsDto() : _actionsFromJson(json['actions']),
);

Map<String, dynamic> _$JobDetailDtoToJson(_JobDetailDto instance) => <String, dynamic>{
  'problem_description': instance.problemDescription,
  'requested_date': instance.requestedDate?.toIso8601String(),
  'expected_duration_minutes': instance.expectedDurationMinutes,
  'dispatched_at': instance.dispatchedAt?.toIso8601String(),
  'arrived_at': instance.arrivedAt?.toIso8601String(),
  'started_at': instance.startedAt?.toIso8601String(),
  'paused_at': instance.pausedAt?.toIso8601String(),
  'pause_reason': instance.pauseReason,
  'completed_at': instance.completedAt?.toIso8601String(),
  'parts': instance.parts,
  'parts_total': instance.partsTotal,
  'parts_product_line': instance.partsProductLine,
  'photos': instance.photos,
  'conversation': instance.conversation,
};

_JobTypeDto _$JobTypeDtoFromJson(Map<String, dynamic> json) => _JobTypeDto(
  id: json['id'] == null ? '' : asId(json['id']),
  name: asString(json['name']),
  requiresSignature: json['requires_signature'] == null ? false : _boolFalse(json['requires_signature']),
);

Map<String, dynamic> _$JobTypeDtoToJson(_JobTypeDto instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'requires_signature': instance.requiresSignature,
};

_CustomerDetailsDto _$CustomerDetailsDtoFromJson(Map<String, dynamic> json) => _CustomerDetailsDto(
  company: asString(json['company']),
  name: asString(json['name']),
  phone: asString(json['phone']),
  contact: asString(json['contact']),
);

Map<String, dynamic> _$CustomerDetailsDtoToJson(_CustomerDetailsDto instance) => <String, dynamic>{
  'company': instance.company,
  'name': instance.name,
  'phone': instance.phone,
  'contact': instance.contact,
};

_SiteDetailsDto _$SiteDetailsDtoFromJson(Map<String, dynamic> json) => _SiteDetailsDto(
  name: asString(json['name']),
  address: asString(json['address']),
  town: asString(json['town']),
  latitude: asDouble(json['latitude']),
  longitude: asDouble(json['longitude']),
  notes: asString(json['notes']),
  mapsUrl: asString(json['maps_url']),
);

Map<String, dynamic> _$SiteDetailsDtoToJson(_SiteDetailsDto instance) => <String, dynamic>{
  'name': instance.name,
  'address': instance.address,
  'town': instance.town,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'notes': instance.notes,
  'maps_url': instance.mapsUrl,
};

_EquipmentDetailsDto _$EquipmentDetailsDtoFromJson(Map<String, dynamic> json) => _EquipmentDetailsDto(
  id: json['id'] == null ? '' : asId(json['id']),
  name: asString(json['name']),
  serialNumber: asString(json['serial_number']),
  model: asString(json['model']),
  manufacturer: asString(json['manufacturer']),
  productLine: asString(json['product_line']),
);

Map<String, dynamic> _$EquipmentDetailsDtoToJson(
  _EquipmentDetailsDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'serial_number': instance.serialNumber,
  'model': instance.model,
  'manufacturer': instance.manufacturer,
  'product_line': instance.productLine,
};

_ReportDto _$ReportDtoFromJson(Map<String, dynamic> json) => _ReportDto(
  technicianNotes: asString(json['technician_notes']),
  technicianRecommendation: asString(json['technician_recommendation']),
  customerComments: asString(json['customer_comments']),
  travelMinutes: asInt(json['travel_minutes']),
  workMinutes: asInt(json['work_minutes']),
  breakMinutes: asInt(json['break_minutes']),
  subJobId: _optionalId(json['sub_job_id']),
  subJobOptions: json['sub_job_options'],
  subJobRequired: json['sub_job_required'] == null ? false : _boolFalse(json['sub_job_required']),
  workLocation: asString(json['work_location']),
  workLocationSuggestion: asString(json['work_location_suggestion']),
  workLatitude: asDouble(json['work_latitude']),
  workLongitude: asDouble(json['work_longitude']),
  fields: json['fields'] == null ? const [] : _rawList(json['fields']),
);

Map<String, dynamic> _$ReportDtoToJson(_ReportDto instance) => <String, dynamic>{
  'technician_notes': instance.technicianNotes,
  'technician_recommendation': instance.technicianRecommendation,
  'customer_comments': instance.customerComments,
  'travel_minutes': instance.travelMinutes,
  'work_minutes': instance.workMinutes,
  'break_minutes': instance.breakMinutes,
  'sub_job_id': instance.subJobId,
  'sub_job_required': instance.subJobRequired,
  'work_location': instance.workLocation,
  'work_location_suggestion': instance.workLocationSuggestion,
  'work_latitude': instance.workLatitude,
  'work_longitude': instance.workLongitude,
  'fields': instance.fields,
};

_TimelineEntryDto _$TimelineEntryDtoFromJson(Map<String, dynamic> json) => _TimelineEntryDto(
  status: asString(json['status']),
  label: asString(json['label']),
  at: asDateTime(json['at']),
  by: asString(json['by']),
  note: asString(json['note']),
);

Map<String, dynamic> _$TimelineEntryDtoToJson(_TimelineEntryDto instance) => <String, dynamic>{
  'status': instance.status,
  'label': instance.label,
  'at': instance.at?.toIso8601String(),
  'by': instance.by,
  'note': instance.note,
};

_JobActionsDto _$JobActionsDtoFromJson(
  Map<String, dynamic> json,
) => _JobActionsDto(
  canStart: json['can_start'] == null ? false : _boolFalse(json['can_start']),
  canPause: json['can_pause'] == null ? false : _boolFalse(json['can_pause']),
  canResume: json['can_resume'] == null ? false : _boolFalse(json['can_resume']),
  canSaveReport: json['can_save_report'] == null ? false : _boolFalse(json['can_save_report']),
  canAddParts: json['can_add_parts'] == null ? false : _boolFalse(json['can_add_parts']),
  canAddPhotos: json['can_add_photos'] == null ? false : _boolFalse(json['can_add_photos']),
  canComplete: json['can_complete'] == null ? false : _boolFalse(json['can_complete']),
  signatureRequired: json['signature_required'] == null ? false : _boolFalse(json['signature_required']),
  missingToComplete: json['missing_to_complete'],
);

Map<String, dynamic> _$JobActionsDtoToJson(_JobActionsDto instance) => <String, dynamic>{
  'can_start': instance.canStart,
  'can_pause': instance.canPause,
  'can_resume': instance.canResume,
  'can_save_report': instance.canSaveReport,
  'can_add_parts': instance.canAddParts,
  'can_add_photos': instance.canAddPhotos,
  'can_complete': instance.canComplete,
  'signature_required': instance.signatureRequired,
};
