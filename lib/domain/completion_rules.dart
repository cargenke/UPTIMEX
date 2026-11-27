import 'package:flutter/foundation.dart';
import 'package:uptimex/domain/entities/report.dart';

/// The completion wizard's steps, in order.
/// The checklist step is skipped when the job has no custom form.
/// [work] is the sub job and work location, required by the server since Nov 2026.
enum CompletionStep { work, checklist, parts, photos, notes, signature, review }

/// Longest work location the server accepts.
const int kMaxWorkLocationLength = 255;

/// Total time above which the technician is asked to confirm (warning, not an error).
const int kLargeTotalMinutes = 12 * 60;

/// Most minutes allowed in one time field: a week. Anything above is a typo.
const int kMaxFieldMinutes = 7 * 24 * 60;

enum IssueKind {
  subJobMissing,
  workLocationMissing,
  workLocationTooLong,
  requiredAnswer,
  notesMissing,
  workMissing,
  minutesInvalid,
  signatureMissing,

  /// From a 422: the server's own message is shown.
  server,
}

/// Something that blocks Submit, and the step that fixes it.
@immutable
class CompletionIssue {
  const CompletionIssue(this.kind, this.step, {this.field, this.message});

  final IssueKind kind;
  final CompletionStep step;

  /// The form field key or time field (e.g. `travel_minutes`).
  final String? field;

  /// The label of the question, or the server's message.
  final String? message;
}

bool _answered(Object? v) => switch (v) {
  null => false,
  final String s => s.trim().isNotEmpty,
  // A required checkbox must be ticked.
  final bool b => b,
  _ => true,
};

/// Client-side checks before Submit. The server still validates (422).
///
/// The server requires (Nov 2026): a sub job when [subJobRequired], the work
/// location, and the customer signature when [signatureRequired]. Notes and work
/// minutes are the app's own rule (a report without them is of no use to the office).
List<CompletionIssue> validateCompletion({
  required ReportDraft draft,
  required List<ReportField> fields,
  required bool signatureRequired,
  required bool hasSignature,
  bool subJobRequired = false,
}) => [
  if (subJobRequired && (draft.subJobId == null || draft.subJobId!.isEmpty))
    const CompletionIssue(IssueKind.subJobMissing, CompletionStep.work, field: 'sub_job_id'),
  if (draft.workLocation.trim().isEmpty)
    const CompletionIssue(IssueKind.workLocationMissing, CompletionStep.work, field: 'work_location')
  else if (draft.workLocation.trim().length > kMaxWorkLocationLength)
    const CompletionIssue(IssueKind.workLocationTooLong, CompletionStep.work, field: 'work_location'),
  for (final f in fields)
    if (f.required && f.type != ReportFieldType.unsupported && !_answered(draft.answers[f.key]))
      CompletionIssue(IssueKind.requiredAnswer, CompletionStep.checklist, field: f.key, message: f.label),
  if (draft.technicianNotes.trim().isEmpty)
    const CompletionIssue(IssueKind.notesMissing, CompletionStep.notes, field: 'technician_notes'),
  if (draft.workMinutes == null)
    const CompletionIssue(IssueKind.workMissing, CompletionStep.notes, field: 'work_minutes'),
  for (final (key, v) in [
    ('travel_minutes', draft.travelMinutes),
    ('work_minutes', draft.workMinutes),
    ('break_minutes', draft.breakMinutes),
  ])
    if (v != null && (v < 0 || v > kMaxFieldMinutes))
      CompletionIssue(IssueKind.minutesInvalid, CompletionStep.notes, field: key),
  if (signatureRequired && !hasSignature)
    const CompletionIssue(IssueKind.signatureMissing, CompletionStep.signature, field: 'signature'),
];

/// Parses a minutes field: blank -> null, otherwise a whole number (may be invalid; see validation).
/// Returns `(value, ok)`; ok is false for text that isn't a whole number.
(int?, bool) parseMinutes(String text) {
  final t = text.trim();
  if (t.isEmpty) return (null, true);
  final v = int.tryParse(t);
  return (v, v != null);
}

/// Which step a 422 field error belongs to, e.g. `answers.temp` -> checklist.
CompletionStep stepForServerField(String key) {
  if (key.startsWith('sub_job') || key.startsWith('work_location') || key.startsWith('work_l')) {
    return CompletionStep.work;
  }
  if (key.startsWith('answers')) return CompletionStep.checklist;
  if (key.startsWith('technician_signature')) return CompletionStep.signature;
  if (key.startsWith('signature')) return CompletionStep.signature;
  if (key.startsWith('parts')) return CompletionStep.parts;
  if (key.startsWith('photo') || key.startsWith('images')) return CompletionStep.photos;
  return CompletionStep.notes;
}

/// 422 field errors as issues on the right steps.
List<CompletionIssue> issuesFromServer(Map<String, List<String>> fieldErrors) => [
  for (final e in fieldErrors.entries)
    if (e.value.isNotEmpty)
      CompletionIssue(IssueKind.server, stepForServerField(e.key), field: e.key, message: e.value.first),
];

/// Fields [validateCompletion] already checks against the (newer) local draft.
const _checkedLocally = {'sub_job_id', 'work_location', 'signature'};

/// The server's `actions.missing_to_complete` as issues, for fields the app does
/// not check itself. The ones it does check are judged on the draft, which is
/// newer than the server's list (from the last fetch), so they're not shown twice.
List<CompletionIssue> issuesFromMissing(Map<String, String> missing) => [
  for (final e in missing.entries)
    if (!_checkedLocally.contains(e.key))
      CompletionIssue(IssueKind.server, stepForServerField(e.key), field: e.key, message: e.value),
];
