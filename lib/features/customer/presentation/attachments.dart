import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/l10n/app_localizations.dart';

enum AttachmentSource { camera, gallery, file }

/// Picks one attachment; null when the customer cancels. Throws [PlatformException]
/// when the phone refuses access (camera or photos turned off).
typedef AttachmentPicker = Future<Attachment?> Function(AttachmentSource source, FilesAllowed limits);

const _mimeByExt = {
  'pdf': 'application/pdf',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
  'doc': 'application/msword',
  'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xls': 'application/vnd.ms-excel',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'csv': 'text/csv',
  'txt': 'text/plain',
};

String extensionOf(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
}

String mimeFor(String name) => _mimeByExt[extensionOf(name)] ?? 'application/octet-stream';

Future<Attachment?> _pick(AttachmentSource source, FilesAllowed limits) async {
  if (source == AttachmentSource.file) {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: limits.extensions);
    if (f == null) return null;
    return Attachment(bytes: await f.readAsBytes(), filename: f.name, mimeType: mimeFor(f.name));
  }
  // Photos are scaled down here: phone cameras easily pass the upload limit.
  final x = await ImagePicker().pickImage(
    source: source == AttachmentSource.camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 80,
  );
  if (x == null) return null;
  final name = x.name.isEmpty ? 'photo.jpg' : x.name;
  return Attachment(bytes: await x.readAsBytes(), filename: name, mimeType: mimeFor(name));
}

final attachmentPickerProvider = Provider<AttachmentPicker>((ref) => _pick);

/// Why [a] can't be added under [limits] (count, size, type), or null when it can.
String? attachmentProblem(AppLocalizations l10n, Attachment a, List<Attachment> current, FilesAllowed limits) {
  if (current.length >= limits.maxFiles) return l10n.requestTooManyFiles(limits.maxFiles);
  if (a.bytes.length > limits.maxKb * 1024) return l10n.requestFileTooBig((limits.maxKb / 1024).round());
  if (!limits.extensions.contains(extensionOf(a.filename))) {
    return l10n.attachmentTypeRefused(limits.extensions.map((e) => e.toUpperCase()).join(', '));
  }
  return null;
}

/// The attach menu (camera, gallery, file) and the picked files as removable chips.
/// Problems (too many, too big, wrong type, permission off) go to [onError].
class AttachmentsField extends ConsumerWidget {
  const AttachmentsField({
    required this.files,
    required this.limits,
    required this.onChanged,
    required this.onError,
    this.enabled = true,
    this.compact = false,
    super.key,
  });

  final List<Attachment> files;
  final FilesAllowed limits;
  final ValueChanged<List<Attachment>> onChanged;
  final ValueChanged<String?> onError;
  final bool enabled;

  /// Only the paperclip button (the chips are shown by the caller), for the reply bar.
  final bool compact;

  Future<void> _attach(BuildContext context, WidgetRef ref, AttachmentSource source) async {
    final l10n = AppLocalizations.of(context);
    if (files.length >= limits.maxFiles) {
      onError(l10n.requestTooManyFiles(limits.maxFiles));
      return;
    }
    Attachment? picked;
    try {
      picked = await ref.read(attachmentPickerProvider)(source, limits);
    } on PlatformException {
      onError(switch (source) {
        AttachmentSource.camera => l10n.cameraDenied,
        AttachmentSource.gallery => l10n.galleryDenied,
        AttachmentSource.file => l10n.fileOpenFailed,
      });
      return;
    }
    if (picked == null) return;
    final problem = attachmentProblem(l10n, picked, files, limits);
    onError(problem);
    if (problem == null) onChanged([...files, picked]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final menu = PopupMenuButton<AttachmentSource>(
      key: const Key('attach.menu'),
      enabled: enabled,
      tooltip: l10n.attachAction,
      icon: const Icon(LucideIcons.paperclip),
      onSelected: (s) => unawaited(_attach(context, ref, s)),
      itemBuilder: (_) => [
        PopupMenuItem(value: AttachmentSource.camera, child: Text(l10n.takePhoto)),
        PopupMenuItem(value: AttachmentSource.gallery, child: Text(l10n.chooseFromGallery)),
        PopupMenuItem(value: AttachmentSource.file, child: Text(l10n.attachDocument)),
      ],
    );
    if (compact) return menu;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            menu,
            Expanded(child: Text(l10n.attachAction, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
        AttachmentChips(files: files, enabled: enabled, onChanged: onChanged),
      ],
    );
  }
}

class AttachmentChips extends StatelessWidget {
  const AttachmentChips({required this.files, required this.onChanged, this.enabled = true, super.key});

  final List<Attachment> files;
  final ValueChanged<List<Attachment>> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        for (final f in files)
          InputChip(
            avatar: Icon(f.mimeType.startsWith('image/') ? LucideIcons.image : LucideIcons.fileText, size: 16),
            label: Text(f.filename, overflow: TextOverflow.ellipsis),
            onDeleted: enabled ? () => onChanged([...files]..remove(f)) : null,
            deleteButtonTooltipMessage: l10n.removeAction,
          ),
      ],
    );
  }
}
