import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_colors.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// The customer signs on the phone. Undo and Clear; Save only once there is a
/// real signature (not a tap). The PNG is kept on the phone and sent with
/// POST /complete in Phase 5.
class SignatureScreen extends ConsumerStatefulWidget {
  const SignatureScreen({required this.jobId, super.key});

  final String jobId;

  @override
  ConsumerState<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends ConsumerState<SignatureScreen> {
  SignatureStrokes _strokes = const SignatureStrokes();
  Size _padSize = Size.zero;
  bool _saving = false;

  Offset _clamp(Offset p) =>
      Offset(p.dx.clamp(0, _padSize.width).toDouble(), p.dy.clamp(0, _padSize.height).toDouble());

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final png = await exportSignaturePng(_strokes, _padSize);
    if (!mounted) return;
    ref
        .read(signatureDraftProvider(widget.jobId).notifier)
        .save(SignatureDraft(png: png, capturedAt: ref.read(clockProvider)()));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.signatureSaved)));
    Navigator.of(context).pop();
  }

  /// Back (button or edge swipe, easy while the customer signs near the edge) asks
  /// before throwing away an unsaved signature.
  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.discardSignatureTitle),
        content: Text(l10n.discardSignatureBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l10n.keepSigning)),
          TextButton(
            key: const Key('signature.discard.confirm'),
            style: TextButton.styleFrom(foregroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l10n.discardAction),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) {
      setState(() => _strokes = const SignatureStrokes());
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tooShort = !_strokes.isEmpty && !_strokes.isMeaningful;

    return PopScope(
      canPop: _strokes.isEmpty || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.sectionSignature)),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.signatureInstruction, style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    label: l10n.signatureAreaSemantics,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.signaturePaper,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: context.brandColors.border, width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        child: LayoutBuilder(
                          builder: (context, box) {
                            _padSize = box.biggest;
                            return GestureDetector(
                              key: const Key('signature.pad'),
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (d) =>
                                  setState(() => _strokes = _strokes.startStroke(_clamp(d.localPosition))),
                              onPanUpdate: (d) => setState(() => _strokes = _strokes.extend(_clamp(d.localPosition))),
                              child: CustomPaint(painter: _SignaturePainter(_strokes), size: box.biggest),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // At least one line high (so the buttons don't jump), taller if the text wraps.
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 20),
                  child: tooShort
                      ? Text(
                          l10n.signatureTooShort,
                          style: theme.textTheme.bodySmall?.copyWith(color: context.brandColors.mutedText),
                        )
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('signature.undo'),
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
                        onPressed: _strokes.isEmpty || _saving
                            ? null
                            : () => setState(() => _strokes = _strokes.undo()),
                        icon: const Icon(LucideIcons.undo2, size: 20),
                        label: Text(l10n.undoAction),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('signature.clear'),
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
                        onPressed: _strokes.isEmpty || _saving
                            ? null
                            : () => setState(() => _strokes = const SignatureStrokes()),
                        icon: const Icon(LucideIcons.eraser, size: 20),
                        label: Text(l10n.clearAction),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                PrimaryButton(
                  key: const Key('signature.save'),
                  label: l10n.saveSignature,
                  icon: LucideIcons.check,
                  busy: _saving,
                  onPressed: _strokes.isMeaningful ? _save : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes);

  final SignatureStrokes strokes;

  @override
  void paint(Canvas canvas, Size size) => paintSignature(canvas, strokes);

  @override
  bool shouldRepaint(_SignaturePainter old) => old.strokes != strokes;
}
