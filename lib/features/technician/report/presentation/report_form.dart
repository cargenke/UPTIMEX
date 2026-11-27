import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Renders the job's custom form (`report.fields`) and reports each answer.
/// Answers are plain JSON values: String, num, bool, or "yyyy-MM-dd" for dates.
class ReportForm extends StatelessWidget {
  const ReportForm({
    required this.fields,
    required this.answers,
    required this.onChanged,
    this.errors = const {},
    super.key,
  });

  final List<ReportField> fields;
  final Map<String, Object?> answers;
  final void Function(String key, Object? value) onChanged;

  /// Error text per field key (missing required answers, server 422s).
  final Map<String, String> errors;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final f in fields)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: _FieldInput(
            key: ValueKey('report.field.${f.key}'),
            field: f,
            value: answers[f.key],
            error: errors[f.key],
            onChanged: (v) => onChanged(f.key, v),
          ),
        ),
    ],
  );
}

class _FieldInput extends StatelessWidget {
  const _FieldInput({
    required this.field,
    required this.value,
    required this.error,
    required this.onChanged,
    super.key,
  });

  final ReportField field;
  final Object? value;
  final String? error;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = field.required ? '${field.label} ${l10n.requiredSuffix}' : field.label;

    InputDecoration deco() => InputDecoration(labelText: label, helperText: field.help, errorText: error);

    switch (field.type) {
      case ReportFieldType.text || ReportFieldType.multiline:
        final multi = field.type == ReportFieldType.multiline;
        return TextFormField(
          initialValue: asString(value) ?? '',
          minLines: multi ? 3 : 1,
          maxLines: multi ? 6 : 1,
          textCapitalization: TextCapitalization.sentences,
          decoration: deco(),
          onChanged: (t) => onChanged(t.trim().isEmpty ? null : t),
        );
      case ReportFieldType.number:
        return TextFormField(
          initialValue: asString(value) ?? '',
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          decoration: deco(),
          onChanged: (t) => onChanged(num.tryParse(t.trim().replaceAll(',', '.'))),
        );
      case ReportFieldType.checkbox:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: asBool(value) ?? false,
              title: Text(label),
              subtitle: field.help == null ? null : Text(field.help!),
              onChanged: (v) => onChanged(v ?? false),
            ),
            if (error != null) _ErrorLine(error!),
          ],
        );
      case ReportFieldType.choice:
        final current = asString(value);
        return DropdownButtonFormField<String>(
          initialValue: field.options.any((o) => o.value == current) ? current : null,
          isExpanded: true,
          hint: Text(l10n.choosePlaceholder),
          decoration: deco(),
          items: [
            for (final o in field.options)
              DropdownMenuItem(
                value: o.value,
                child: Text(o.label, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        );
      case ReportFieldType.date:
        final date = asDateTime(value);
        return InputDecorator(
          decoration: deco(),
          child: TextButton.icon(
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              minimumSize: const Size.fromHeight(AppSizes.minTap),
            ),
            icon: const Icon(LucideIcons.calendar),
            label: Text(date == null ? l10n.pickDate : DateFormat('EEE d MMM yyyy').format(date)),
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: date ?? now,
                firstDate: DateTime(now.year - 5),
                lastDate: DateTime(now.year + 5),
              );
              if (picked != null) onChanged(DateFormat('yyyy-MM-dd').format(picked));
            },
          ),
        );
      case ReportFieldType.unsupported:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(field.label, style: theme.textTheme.titleSmall),
            Text(
              l10n.fieldUnsupported,
              style: theme.textTheme.bodySmall?.copyWith(color: context.brandColors.mutedText),
            ),
          ],
        );
    }
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final danger = context.statusColors.danger.foreground;
    return Row(
      children: [
        Icon(LucideIcons.circleAlert, size: 16, color: danger),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: danger)),
        ),
      ],
    );
  }
}
