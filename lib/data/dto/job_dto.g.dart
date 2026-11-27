// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobDto _$JobDtoFromJson(Map<String, dynamic> json) => _JobDto(
  id: json['id'] == null ? '' : asId(json['id']),
  jobNumber: asString(json['job_number']),
  status: json['status'] == null ? JobStatus.unknown : JobStatus.fromApi(json['status']),
  statusLabel: asString(json['status_label']),
  priority: json['priority'] == null ? JobPriority.normal : JobPriority.fromApi(json['priority']),
  type: asString(json['type']),
  customer: asString(json['customer']),
  site: asString(json['site']),
  equipment: asString(json['equipment']),
  serialNumber: asString(json['serial_number']),
  scheduledDate: asDateTime(json['scheduled_date']),
  scheduledTime: asString(json['scheduled_time']),
  problem: asString(json['problem']),
  updatedAt: asDateTime(json['updated_at']),
);

Map<String, dynamic> _$JobDtoToJson(_JobDto instance) => <String, dynamic>{
  'id': instance.id,
  'job_number': instance.jobNumber,
  'status': _$JobStatusEnumMap[instance.status]!,
  'status_label': instance.statusLabel,
  'priority': _$JobPriorityEnumMap[instance.priority]!,
  'type': instance.type,
  'customer': instance.customer,
  'site': instance.site,
  'equipment': instance.equipment,
  'serial_number': instance.serialNumber,
  'scheduled_date': instance.scheduledDate?.toIso8601String(),
  'scheduled_time': instance.scheduledTime,
  'problem': instance.problem,
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$JobStatusEnumMap = {
  JobStatus.dispatched: 'dispatched',
  JobStatus.inProgress: 'inProgress',
  JobStatus.paused: 'paused',
  JobStatus.completed: 'completed',
  JobStatus.invoiced: 'invoiced',
  JobStatus.paid: 'paid',
  JobStatus.cancelled: 'cancelled',
  JobStatus.unknown: 'unknown',
};

const _$JobPriorityEnumMap = {
  JobPriority.low: 'low',
  JobPriority.normal: 'normal',
  JobPriority.high: 'high',
  JobPriority.urgent: 'urgent',
};

_SummaryDto _$SummaryDtoFromJson(Map<String, dynamic> json) => _SummaryDto(
  toDo: asInt(json['to_do']),
  inProgress: asInt(json['in_progress']),
  paused: asInt(json['paused']),
  today: asInt(json['today']),
  completedThisMonth: asInt(json['completed_this_month']),
);

Map<String, dynamic> _$SummaryDtoToJson(_SummaryDto instance) => <String, dynamic>{
  'to_do': instance.toDo,
  'in_progress': instance.inProgress,
  'paused': instance.paused,
  'today': instance.today,
  'completed_this_month': instance.completedThisMonth,
};
