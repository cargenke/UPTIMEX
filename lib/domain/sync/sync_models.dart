import 'package:flutter/foundation.dart';

/// A change the technician made that the server hasn't accepted yet.
enum MutationKind { start, pause, resume, saveReport, addPart, removePart, complete }

enum MutationStatus {
  /// Waiting to be sent (or to be retried after a network error).
  pending,
  sending,

  /// The server rejected it (e.g. 422). Needs the technician: retry or discard.
  failed,

  /// The job changed in the office (409, 404, 403). Needs "Keep my work" or "Use office version".
  conflict,
}

@immutable
class OutboxItem {
  const OutboxItem({
    required this.id,
    required this.seq,
    required this.userId,
    required this.jobId,
    required this.kind,
    required this.payload,
    required this.localTimestamp,
    this.status = MutationStatus.pending,
    this.attempts = 0,
    this.lastAttemptAt,
    this.nextAttemptAt,
    this.error,
    this.httpStatus,
  });

  final String id;

  /// Replay order (assigned by the store).
  final int seq;
  final String userId;
  final String jobId;
  final MutationKind kind;
  final Map<String, Object?> payload;
  final DateTime localTimestamp;
  final MutationStatus status;
  final int attempts;
  final DateTime? lastAttemptAt;
  final DateTime? nextAttemptAt;
  final String? error;
  final int? httpStatus;

  bool get isBlocked => status == MutationStatus.failed || status == MutationStatus.conflict;

  OutboxItem copyWith({
    int? seq,
    Map<String, Object?>? payload,
    MutationStatus? status,
    int? attempts,
    DateTime? lastAttemptAt,
    DateTime? nextAttemptAt,
    bool clearNextAttempt = false,
    String? error,
    bool clearError = false,
    int? httpStatus,
  }) => OutboxItem(
    id: id,
    seq: seq ?? this.seq,
    userId: userId,
    jobId: jobId,
    kind: kind,
    payload: payload ?? this.payload,
    localTimestamp: localTimestamp,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    nextAttemptAt: clearNextAttempt ? null : (nextAttemptAt ?? this.nextAttemptAt),
    error: clearError ? null : (error ?? this.error),
    httpStatus: clearError ? null : (httpStatus ?? this.httpStatus),
  );
}

enum MediaStatus { pending, uploading, failed, missing }

/// A photo waiting to upload. The file is in app storage (not the temp cache)
/// from the moment it is taken, and is deleted only after the server confirms.
@immutable
class MediaItem {
  const MediaItem({
    required this.id,
    required this.userId,
    required this.jobId,
    required this.filePath,
    required this.filename,
    required this.mimeType,
    required this.createdAt,
    this.caption,
    this.status = MediaStatus.pending,
    this.attempts = 0,
    this.lastAttemptAt,
    this.nextAttemptAt,
    this.error,
  });

  final String id;
  final String userId;
  final String jobId;
  final String filePath;
  final String filename;
  final String mimeType;
  final String? caption;
  final MediaStatus status;
  final int attempts;
  final DateTime? lastAttemptAt;
  final DateTime? nextAttemptAt;
  final String? error;
  final DateTime createdAt;

  MediaItem copyWith({
    MediaStatus? status,
    int? attempts,
    DateTime? lastAttemptAt,
    DateTime? nextAttemptAt,
    bool clearNextAttempt = false,
    String? error,
    bool clearError = false,
  }) => MediaItem(
    id: id,
    userId: userId,
    jobId: jobId,
    filePath: filePath,
    filename: filename,
    mimeType: mimeType,
    caption: caption,
    createdAt: createdAt,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    nextAttemptAt: clearNextAttempt ? null : (nextAttemptAt ?? this.nextAttemptAt),
    error: clearError ? null : (error ?? this.error),
  );
}

/// A locally stored draft (report, signature, or work recovered after a conflict).
@immutable
class DraftEntry {
  const DraftEntry({
    required this.userId,
    required this.key,
    required this.jobId,
    required this.json,
    required this.updatedAt,
  });

  final String userId;
  final String key;
  final String jobId;
  final String json;
  final DateTime updatedAt;

  static String reportKey(String jobId) => 'report:$jobId';
  static String signatureKey(String jobId) => 'signature:$jobId';
  static String recoveredKey(String jobId, DateTime at) => 'recovered:$jobId:${at.millisecondsSinceEpoch}';

  bool get isRecovered => key.startsWith('recovered:');
}

/// Exponential backoff: 5 s, 10 s, 20 s ... capped at 10 minutes.
Duration backoffFor(int attempts) {
  final seconds = 5 * (1 << (attempts - 1).clamp(0, 10));
  return Duration(seconds: seconds.clamp(5, 600));
}
