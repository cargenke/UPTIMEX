import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_images.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/photo_header.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/completion_rules.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/parts/presentation/parts_section.dart';
import 'package:uptimex/features/technician/photos/presentation/photos_section.dart';
import 'package:uptimex/features/technician/report/application/completion_controller.dart';
import 'package:uptimex/features/technician/report/presentation/report_form.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';
import 'package:uptimex/features/technician/signature/presentation/signature_section.dart';
import 'package:uptimex/l10n/app_localizations.dart';

extension on CompletionStep {
  String label(AppLocalizations l10n) => switch (this) {
    CompletionStep.work => l10n.stepWork,
    CompletionStep.checklist => l10n.stepChecklist,
    CompletionStep.parts => l10n.stepParts,
    CompletionStep.photos => l10n.stepPhotos,
    CompletionStep.notes => l10n.stepNotes,
    CompletionStep.signature => l10n.stepSignature,
    CompletionStep.review => l10n.stepReview,
  };
}

String issueText(AppLocalizations l10n, CompletionIssue i) => switch (i.kind) {
  IssueKind.subJobMissing => l10n.issueSubJobMissing,
  IssueKind.workLocationMissing => l10n.issueWorkLocationMissing,
  IssueKind.workLocationTooLong => l10n.issueWorkLocationTooLong,
  IssueKind.requiredAnswer => l10n.issueRequiredAnswer(i.message ?? i.field ?? ''),
  IssueKind.notesMissing => l10n.issueNotesMissing,
  IssueKind.workMissing => l10n.issueWorkMissing,
  IssueKind.minutesInvalid => l10n.issueMinutesInvalid,
  IssueKind.signatureMissing => l10n.issueSignatureMissing,
  IssueKind.server => i.message ?? '',
};

/// The text shown under an input for an issue.
String fieldErrorText(AppLocalizations l10n, CompletionIssue i) => switch (i.kind) {
  IssueKind.requiredAnswer => l10n.answerRequired,
  IssueKind.notesMissing => l10n.notesRequired,
  IssueKind.workMissing => l10n.workRequired,
  IssueKind.minutesInvalid => l10n.minutesInvalid,
  _ => issueText(l10n, i),
};

/// Completion wizard: 1) work done (sub job and location) → 2) checklist (only if
/// the job has a form) → 3) parts → 4) photos → 5) notes and time → 6) signature →
/// 7) review and submit.
/// The report autosaves (PUT /report) after edits, on step changes and on leaving.
class CompletionWizardScreen extends ConsumerStatefulWidget {
  const CompletionWizardScreen({required this.jobId, super.key});

  final String jobId;

  @override
  ConsumerState<CompletionWizardScreen> createState() => _CompletionWizardScreenState();
}

class _CompletionWizardScreenState extends ConsumerState<CompletionWizardScreen> {
  int _index = 0;

  /// Show "required" errors on the inputs once the technician has reached Review.
  bool _showErrors = false;

  CompletionController get _ctrl => ref.read(completionProvider(widget.jobId).notifier);

  @override
  void initState() {
    super.initState();
    ref.listenManual(jobDetailProvider(widget.jobId), (_, next) {
      final d = next.value;
      if (d == null) return;
      // Not during build: providers can't change while widgets build.
      unawaited(
        Future.microtask(() async {
          if (mounted) await _ctrl.ensureDraft(d, now: ref.read(clockProvider)());
        }),
      );
    }, fireImmediately: true);
  }

  List<CompletionStep> _steps(JobDetail d) => [
    CompletionStep.work,
    if (d.reportFields.isNotEmpty) CompletionStep.checklist,
    CompletionStep.parts,
    CompletionStep.photos,
    CompletionStep.notes,
    CompletionStep.signature,
    CompletionStep.review,
  ];

  void _go(int index, List<CompletionStep> steps) {
    unawaited(_ctrl.flush());
    setState(() {
      _index = index.clamp(0, steps.length - 1);
      if (steps[_index] == CompletionStep.review) _showErrors = true;
    });
  }

  Future<void> _submit(JobDetail detail, ReportDraft draft, List<CompletionIssue> issues) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _showErrors = true);
    if (issues.isNotEmpty) return;

    if (draft.totalMinutes > kLargeTotalMinutes) {
      final go = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          key: const Key('complete.largeTotal'),
          title: Text(l10n.largeTotalTitle),
          content: Text(l10n.largeTotalBody(formatMinutes(l10n, draft.totalMinutes))),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l10n.cancel)),
            TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l10n.submitAnyway)),
          ],
        ),
      );
      if (go != true || !mounted) return;
    }

    final outcome = await _ctrl.submit(signature: ref.read(signatureDraftProvider(widget.jobId)));
    if (!mounted || outcome == null) return;
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    switch (outcome) {
      case Sent():
        say(l10n.jobCompleted);
        Navigator.of(context).pop();
      case Queued():
        // Offline: the job shows as completed now and completes on the server later.
        say(l10n.completedOffline);
        Navigator.of(context).pop();
      case Rejected(:final failure):
        say(failure.message(l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(jobDetailProvider(widget.jobId));
    final state = ref.watch(completionProvider(widget.jobId));
    final detail = async.value;
    final draft = state.draft;

    if (detail == null || draft == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.completeTitle)),
        body: async.hasError && detail == null
            ? ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  ErrorView(error: async.error!, onRetry: () => ref.invalidate(jobDetailProvider(widget.jobId))),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }

    final steps = _steps(detail);
    final index = _index.clamp(0, steps.length - 1);
    final step = steps[index];
    final hasSignature = detail.hasSignature || ref.watch(signatureDraftProvider(widget.jobId)) != null;
    final issues = [
      ...validateCompletion(
        draft: draft,
        fields: detail.reportFields,
        signatureRequired: detail.requiresSignature,
        hasSignature: hasSignature,
        subJobRequired: detail.subJobRequired,
      ),
      // What the server still lists as missing, for fields the app doesn't check itself.
      ...issuesFromMissing(detail.actions.missingToComplete),
      ...state.serverIssues,
    ];
    Map<String, String> errorsFor(CompletionStep s) => {
      for (final i in issues)
        if (i.step == s && i.field != null && (_showErrors || i.kind == IssueKind.server))
          i.field!: fieldErrorText(l10n, i),
    };

    // System back (gesture or button) goes to the previous step, like the on-screen
    // Back; from the first step it leaves. The app-bar arrow always leaves. The draft
    // is saved on this phone either way.
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          unawaited(_ctrl.flush());
        } else if (!state.submitting) {
          _go(index - 1, steps);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          shape: const Border(),
          flexibleSpace: const AppBarPhoto(AppImages.activeJobsHeader),
          leading: BackButton(key: const Key('complete.leave'), onPressed: () => Navigator.of(context).pop()),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.completeTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                l10n.stepCounter(index + 1, steps.length, step.label(l10n)),
                key: const Key('complete.stepCounter'),
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [_SaveStatus(state: state)],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: (index + 1) / steps.length),
          ),
        ),
        body: PageBackground(
          child: ListView(
            key: const Key('complete.body'),
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
            children: [
              if (!detail.actions.canComplete) ...[
                StatusBanner(
                  tone: BannerTone.warning,
                  icon: LucideIcons.triangleAlert,
                  title: l10n.completeNotAllowed,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              ...switch (step) {
                CompletionStep.work => [
                  _Hint(l10n.workStepHint),
                  _WorkStep(
                    key: ValueKey('work.${widget.jobId}'),
                    detail: detail,
                    draft: draft,
                    errors: errorsFor(step),
                    onEdit: _ctrl.edit,
                  ),
                ],
                CompletionStep.checklist => [
                  ReportForm(
                    fields: detail.reportFields,
                    answers: draft.answers,
                    errors: errorsFor(step),
                    onChanged: (k, v) => _ctrl.edit((d) => d.copyWith(answers: {...d.answers, k: v})),
                  ),
                ],
                CompletionStep.parts => [_Hint(l10n.partsStepHint), PartsSection(detail: detail)],
                CompletionStep.photos => [_Hint(l10n.photosStepHint), PhotosSection(detail: detail)],
                CompletionStep.notes => [
                  _NotesStep(
                    key: ValueKey('notes.${widget.jobId}'),
                    draft: draft,
                    prefilled: state.prefilledFromTimer,
                    errors: errorsFor(step),
                    onEdit: _ctrl.edit,
                  ),
                ],
                CompletionStep.signature => [SignatureSection(detail: detail, alwaysShow: true)],
                CompletionStep.review => [
                  _Review(
                    detail: detail,
                    draft: draft,
                    issues: issues,
                    hasSignature: hasSignature,
                    onFix: (s) => _go(steps.contains(s) ? steps.indexOf(s) : index, steps),
                  ),
                ],
              },
            ],
          ),
        ),
        bottomNavigationBar: Material(
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(
            top: false,
            child: Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.brandColors.border)),
              ),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
              child: Row(
                children: [
                  if (index > 0) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('complete.back'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
                        ),
                        onPressed: state.submitting ? null : () => _go(index - 1, steps),
                        icon: const Icon(LucideIcons.chevronLeft, size: 20),
                        label: Text(l10n.backAction),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    flex: 2,
                    child: step == CompletionStep.review
                        ? PrimaryButton(
                            key: const Key('complete.submit'),
                            label: l10n.submitCompletion,
                            busyLabel: l10n.submittingCompletion,
                            icon: LucideIcons.circleCheck,
                            busy: state.submitting,
                            onPressed: detail.actions.canComplete
                                ? () => unawaited(_submit(detail, draft, issues))
                                : null,
                          )
                        : PrimaryButton(
                            key: const Key('complete.next'),
                            label: l10n.nextAction,
                            icon: LucideIcons.chevronRight,
                            onPressed: () => _go(index + 1, steps),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.brandColors.mutedText),
    ),
  );
}

class _SaveStatus extends StatelessWidget {
  const _SaveStatus({required this.state});

  final CompletionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = context.brandColors.mutedText;
    final (IconData? icon, String? text) = switch (state.saveStatus) {
      DraftSaveStatus.idle => (null, null),
      DraftSaveStatus.saving => (LucideIcons.refreshCw, l10n.draftSaving),
      DraftSaveStatus.saved => (LucideIcons.cloudCheck, l10n.draftSaved),
      DraftSaveStatus.queued => (LucideIcons.cloudOff, l10n.draftNotSaved),
      DraftSaveStatus.failed => (LucideIcons.cloudAlert, l10n.stateFailed),
    };
    if (icon == null || text == null) return const SizedBox.shrink();
    return Tooltip(
      message: text,
      child: Semantics(
        liveRegion: true,
        label: text,
        excludeSemantics: true,
        child: Padding(
          key: Key('complete.save.${state.saveStatus.name}'),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Icon(icon, size: 20, color: muted),
        ),
      ),
    );
  }
}

/// Sub job and work location: required by the server to complete (Nov 2026).
/// Both are saved through PUT /report as soon as they're set (autosave).
class _WorkStep extends StatefulWidget {
  const _WorkStep({
    required this.detail,
    required this.draft,
    required this.errors,
    required this.onEdit,
    super.key,
  });

  final JobDetail detail;
  final ReportDraft draft;
  final Map<String, String> errors;
  final void Function(ReportDraft Function(ReportDraft)) onEdit;

  @override
  State<_WorkStep> createState() => _WorkStepState();
}

class _WorkStepState extends State<_WorkStep> {
  late final _location = TextEditingController(text: widget.draft.workLocation);

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = context.brandColors.mutedText;
    final options = widget.detail.subJobOptions;
    final current = widget.draft.subJobId;
    final suggestion = widget.detail.workLocationSuggestion?.trim();
    final usingSuggestion =
        suggestion != null && suggestion.isNotEmpty && widget.draft.workLocation.trim() == suggestion;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (options.isNotEmpty)
          DropdownButtonFormField<String>(
            key: const Key('complete.sub_job_id'),
            initialValue: options.any((o) => o.id == current) ? current : null,
            isExpanded: true,
            hint: Text(l10n.subJobHint),
            decoration: InputDecoration(
              labelText: widget.detail.subJobRequired ? '${l10n.subJobLabel} ${l10n.requiredSuffix}' : l10n.subJobLabel,
              errorText: widget.errors['sub_job_id'],
              errorMaxLines: 2,
            ),
            items: [
              for (final o in options)
                DropdownMenuItem(
                  value: o.id,
                  child: Text(o.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => widget.onEdit((d) => d.copyWith(subJobId: v)),
          )
        else if (widget.detail.subJobRequired || widget.errors['sub_job_id'] != null)
          // Required but nothing to choose from: the office must set up the job type.
          StatusBanner(
            tone: BannerTone.danger,
            icon: LucideIcons.circleAlert,
            title: widget.errors['sub_job_id'] ?? l10n.issueSubJobMissing,
            detail: l10n.subJobNoOptions,
          ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const Key('complete.work_location'),
          controller: _location,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [LengthLimitingTextInputFormatter(kMaxWorkLocationLength)],
          decoration: InputDecoration(
            labelText: '${l10n.workLocationLabel} ${l10n.requiredSuffix}',
            hintText: l10n.workLocationHint,
            alignLabelWithHint: true,
            errorText: widget.errors['work_location'],
            errorMaxLines: 2,
          ),
          onChanged: (t) => widget.onEdit((d) => d.copyWith(workLocation: t)),
        ),
        if (usingSuggestion) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(LucideIcons.mapPin, size: 16, color: muted),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(l10n.workLocationSuggested, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Notes and time. Text controllers live here; every change goes to the draft.
class _NotesStep extends StatefulWidget {
  const _NotesStep({
    required this.draft,
    required this.prefilled,
    required this.errors,
    required this.onEdit,
    super.key,
  });

  final ReportDraft draft;
  final bool prefilled;
  final Map<String, String> errors;
  final void Function(ReportDraft Function(ReportDraft)) onEdit;

  @override
  State<_NotesStep> createState() => _NotesStepState();
}

class _NotesStepState extends State<_NotesStep> {
  late final _notes = TextEditingController(text: widget.draft.technicianNotes);
  late final _recommendation = TextEditingController(text: widget.draft.technicianRecommendation);
  late final _comments = TextEditingController(text: widget.draft.customerComments);
  late final _travel = TextEditingController(text: widget.draft.travelMinutes?.toString() ?? '');
  late final _work = TextEditingController(text: widget.draft.workMinutes?.toString() ?? '');
  late final _break = TextEditingController(text: widget.draft.breakMinutes?.toString() ?? '');

  @override
  void dispose() {
    for (final c in [_notes, _recommendation, _comments, _travel, _work, _break]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _minutes(String label, String errorKey, TextEditingController c, ReportDraft Function(ReportDraft, int?) set) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      key: Key('complete.$errorKey'),
      controller: c,
      keyboardType: TextInputType.number,
      // Digits only: no negatives, no decimals.
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
      decoration: InputDecoration(
        labelText: label,
        suffixText: l10n.minutesSuffix,
        errorText: widget.errors[errorKey],
        errorMaxLines: 2,
      ),
      onChanged: (t) => widget.onEdit((d) => set(d, parseMinutes(t).$1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('complete.technician_notes'),
          controller: _notes,
          minLines: 4,
          maxLines: 10,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: '${l10n.technicianNotesLabel} ${l10n.requiredSuffix}',
            hintText: l10n.technicianNotesHint,
            alignLabelWithHint: true,
            errorText: widget.errors['technician_notes'],
          ),
          onChanged: (t) => widget.onEdit((d) => d.copyWith(technicianNotes: t)),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const Key('complete.technician_recommendation'),
          controller: _recommendation,
          minLines: 2,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.technicianRecommendationLabel,
            hintText: l10n.technicianRecommendationHint,
            alignLabelWithHint: true,
            errorText: widget.errors['technician_recommendation'],
          ),
          onChanged: (t) => widget.onEdit((d) => d.copyWith(technicianRecommendation: t)),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const Key('complete.customer_comments'),
          controller: _comments,
          minLines: 2,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.customerCommentsLabel,
            alignLabelWithHint: true,
            errorText: widget.errors['customer_comments'],
          ),
          onChanged: (t) => widget.onEdit((d) => d.copyWith(customerComments: t)),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(l10n.timeHeading, style: theme.textTheme.titleSmall),
        if (widget.prefilled) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(LucideIcons.timer, size: 16, color: context.brandColors.mutedText),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.timePrefilledNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: context.brandColors.mutedText),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _minutes(
                l10n.travelMinutesLabel,
                'travel_minutes',
                _travel,
                (d, v) => d.copyWith(travelMinutes: v),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _minutes(
                '${l10n.workMinutesLabel} *',
                'work_minutes',
                _work,
                (d, v) => d.copyWith(workMinutes: v),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _minutes(l10n.breakMinutesLabel, 'break_minutes', _break, (d, v) => d.copyWith(breakMinutes: v)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.detail,
    required this.draft,
    required this.issues,
    required this.hasSignature,
    required this.onFix,
  });

  final JobDetail detail;
  final ReportDraft draft;
  final List<CompletionIssue> issues;
  final bool hasSignature;
  final void Function(CompletionStep) onFix;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.statusColors;
    String mins(int? m) => m == null ? l10n.reviewNoTime : formatMinutes(l10n, m);
    final answerable = detail.reportFields.where((f) => f.type != ReportFieldType.unsupported).toList();
    final answered = answerable.where((f) {
      final v = draft.answers[f.key];
      return v != null && v != '' && v != false;
    }).length;
    final total = detail.partsTotalOrSum;
    final subJobName = detail.subJobOptions.where((o) => o.id == draft.subJobId).firstOrNull?.name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (issues.isEmpty)
          StatusBanner(tone: BannerTone.success, icon: LucideIcons.circleCheck, title: l10n.reviewReady)
        else
          SectionCard(
            key: const Key('complete.issues'),
            title: l10n.reviewIssuesTitle,
            icon: LucideIcons.circleAlert,
            children: [
              for (final i in issues)
                Row(
                  children: [
                    Icon(LucideIcons.circleAlert, size: 18, color: colors.danger.foreground),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(issueText(l10n, i), style: theme.textTheme.bodyMedium)),
                    TextButton(onPressed: () => onFix(i.step), child: Text(l10n.fixAction)),
                  ],
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.md),
        SectionCard(
          title: l10n.stepReview,
          icon: LucideIcons.clipboardCheck,
          children: [
            if (subJobName != null) InfoRow(label: l10n.subJobLabel, value: subJobName),
            InfoRow(label: l10n.workLocationLabel, value: draft.workLocation.trim()),
            if (answerable.isNotEmpty)
              InfoRow(label: l10n.stepChecklist, value: l10n.reviewAnswers(answered, answerable.length)),
            InfoRow(
              label: l10n.stepParts,
              value: [
                if (detail.partsCount == 0) l10n.partsNone else l10n.partsCount(detail.partsCount),
                if ((total ?? 0) > 0) formatKes(total!),
              ].join(' · '),
            ),
            InfoRow(
              label: l10n.stepPhotos,
              value: detail.photosCount == 0 ? l10n.photosNone : l10n.photosCount(detail.photosCount),
            ),
            InfoRow(label: l10n.technicianNotesLabel, value: draft.technicianNotes.trim()),
            InfoRow(label: l10n.reviewRecommendation, value: draft.technicianRecommendation.trim()),
            InfoRow(label: l10n.customerCommentsLabel, value: draft.customerComments.trim()),
            InfoRow(
              label: l10n.timeHeading,
              value: l10n.reviewTime(mins(draft.travelMinutes), mins(draft.workMinutes), mins(draft.breakMinutes)),
            ),
            InfoRow(
              label: l10n.stepSignature,
              value: hasSignature ? l10n.reviewSignatureReady : l10n.reviewSignatureNone,
            ),
          ],
        ),
      ],
    );
  }
}
