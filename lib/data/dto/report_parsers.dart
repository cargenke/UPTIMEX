import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/report.dart';

// Parser for the job's custom form (`report.fields`). Documented shape
// (TECHNICIAN_API.md): `{id, label, key, type, options, required, answer}`, answers
// keyed by `id`. It was `[]` in every captured sample, so the `type` values and the
// `options` shape are still guesses. TODO(verify) with a job type that has a form.

ReportFieldType _type(String? raw) => switch (raw?.trim().toLowerCase()) {
  null || '' || 'text' || 'string' || 'input' || 'short_text' => ReportFieldType.text,
  'textarea' || 'multiline' || 'long_text' || 'paragraph' => ReportFieldType.multiline,
  'number' || 'numeric' || 'integer' || 'decimal' => ReportFieldType.number,
  'checkbox' || 'boolean' || 'bool' || 'yes_no' || 'toggle' => ReportFieldType.checkbox,
  'select' || 'dropdown' || 'radio' || 'choice' || 'options' => ReportFieldType.choice,
  'date' => ReportFieldType.date,
  _ => ReportFieldType.unsupported,
};

List<FieldOption> _options(Object? raw) {
  if (raw is! List) {
    // `{value: label}` map.
    final m = asMap(raw);
    if (m == null) return const [];
    return [
      for (final e in m.entries)
        if (asString(e.value) case final label?) FieldOption(value: e.key, label: label),
    ];
  }
  return [
    for (final o in raw)
      if (asString(o) case final s?)
        FieldOption(value: s, label: s)
      else if (asMap(o) case final m?)
        if (asString(readFirst(m, ['value', 'id', 'key'])) case final v?)
          FieldOption(value: v, label: asString(readFirst(m, ['label', 'name', 'text'])) ?? v),
  ];
}

ReportField? parseReportField(Map<String, dynamic> m) {
  // Answers are keyed by the field's `id`; any other key is refused (422).
  final key = asString(readFirst(m, ['id', 'key', 'name', 'slug']));
  if (key == null) return null; // can't be answered without a key
  final options = _options(readFirst(m, ['options', 'choices', 'values']));
  var type = _type(asString(readFirst(m, ['type', 'field_type', 'input'])));
  // A "text" field that carries options is really a choice.
  if (type == ReportFieldType.text && options.isNotEmpty) type = ReportFieldType.choice;
  return ReportField(
    key: key,
    label: asString(readFirst(m, ['label', 'question', 'title', 'name', 'key'])) ?? key,
    type: type,
    required: asBool(readFirst(m, ['required', 'is_required', 'mandatory'])) ?? false,
    options: options,
    help: asString(readFirst(m, ['help', 'hint', 'description', 'placeholder'])),
    initialValue: readFirst(m, ['answer', 'value']),
  );
}
