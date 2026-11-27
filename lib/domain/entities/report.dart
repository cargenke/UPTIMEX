import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'report.freezed.dart';

/// The kinds of custom-form question the app can render.
enum ReportFieldType {
  text,
  multiline,
  number,
  checkbox,
  choice,
  date,

  /// Photo, signature or a type the app doesn't know. Shown as a note and never
  /// blocks completion: the server decides.
  unsupported,
}

@immutable
class FieldOption {
  const FieldOption({required this.value, required this.label});

  final String value;
  final String label;
}

/// One question of the job's custom form (`report.fields`).
/// Documented shape (TECHNICIAN_API.md): `{id, label, key, type, options, required, answer}`.
/// Answers are keyed by `id`. TODO(verify): the `type` values and `options` shape
/// (no captured job has a form yet).
@immutable
class ReportField {
  const ReportField({
    required this.key,
    required this.label,
    required this.type,
    this.required = false,
    this.options = const [],
    this.help,
    this.initialValue,
  });

  /// The key in `answers`: the field's `id`.
  final String key;
  final String label;
  final ReportFieldType type;
  final bool required;
  final List<FieldOption> options;
  final String? help;

  /// The answer already saved on the server, if any.
  final Object? initialValue;
}

/// What the technician fills in to complete a job. Saved to the server as a
/// draft (PUT /report) and sent in full with POST /complete.
@freezed
abstract class ReportDraft with _$ReportDraft {
  const factory ReportDraft({
    @Default('') String technicianNotes,
    @Default('') String technicianRecommendation,
    @Default('') String customerComments,
    int? travelMinutes,
    int? workMinutes,
    int? breakMinutes,
    @Default(<String, Object?>{}) Map<String, Object?> answers,

    /// One of the job's `sub_job_options` ids. Required to complete when the job type has any.
    String? subJobId,

    /// Where the work was done (max 255). Required to complete.
    @Default('') String workLocation,
    double? workLatitude,
    double? workLongitude,
  }) = _ReportDraft;

  const ReportDraft._();

  int get totalMinutes => (travelMinutes ?? 0) + (workMinutes ?? 0) + (breakMinutes ?? 0);
}
