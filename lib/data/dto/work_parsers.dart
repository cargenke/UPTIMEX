import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/job_detail.dart';

// Parsers for the November 2026 additions to GET /jobs/{id} (TECHNICIAN_API.md):
// report.sub_job_options, billing and actions.missing_to_complete.
// Documented but not yet captured from hive-test. TODO(verify) against a real job
// whose type has sub jobs and whose unit is on an AMC.

/// `[{id, name}]`. Entries without an id are skipped.
List<SubJobOption> parseSubJobOptions(Object? raw) => [
  for (final m in asMapList(raw))
    if (asId(m['id']) case final id when id.isNotEmpty) SubJobOption(id: id, name: asString(m['name']) ?? id),
];

/// `{field: message}`. A list of strings (`["sub_job_id"]`) or `{field: [messages]}`
/// is tolerated too, so a slightly different server shape still blocks Complete.
Map<String, String> parseMissingToComplete(Object? raw) {
  if (raw is List) {
    return {for (final k in raw.map(asString).nonNulls) k: k};
  }
  final m = asMap(raw);
  if (m == null) return const {};
  return {
    for (final e in m.entries) e.key: ?(e.value is List ? asString((e.value as List).firstOrNull) : asString(e.value)),
  };
}

BillingBasis _basis(Object? raw) => switch (asString(raw)?.trim().toLowerCase()) {
  'amc' => BillingBasis.amc,
  'paid' => BillingBasis.paid,
  _ => BillingBasis.unknown,
};

/// Coverage lines: strings, or maps with a name/label and optional detail.
List<String> _coverage(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final c in raw)
      if (asString(c) case final s?)
        s
      else if (asMap(c) case final m?)
        if (asString(readFirst(m, ['label', 'name', 'title', 'item', 'description'])) case final name?)
          [
            name,
            ?asString(readFirst(m, ['detail', 'details', 'notes', 'frequency', 'visits'])),
          ].join(': '),
  ];
}

AmcContract? _contract(Object? raw) {
  final m = asMap(raw);
  if (m == null) return null;
  return AmcContract(
    number: asString(m['number']),
    name: asString(m['name']),
    startDate: asDateTime(m['start_date']),
    endDate: asDateTime(m['end_date']),
    current: asBool(m['current']) ?? false,
    coverage: _coverage(m['coverage']),
  );
}

/// `{basis: amc|paid|null, label, unit_on_amc, contract: {...}}`; null when absent.
BillingInfo? parseBilling(Object? raw) {
  final m = asMap(raw);
  if (m == null) return null;
  final info = BillingInfo(
    basis: _basis(m['basis']),
    label: asString(m['label']),
    unitOnAmc: asBool(m['unit_on_amc']) ?? false,
    contract: _contract(m['contract']),
  );
  final empty = info.basis == BillingBasis.unknown && info.label == null && !info.unitOnAmc && info.contract == null;
  return empty ? null : info;
}
