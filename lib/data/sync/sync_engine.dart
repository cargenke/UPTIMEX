import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/data/sync/media_files.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uuid/uuid.dart';

/// What happened to a change the technician made.
sealed class WriteOutcome {
  const WriteOutcome();
}

/// The server accepted it.
final class Sent extends WriteOutcome {
  const Sent();
}

/// Saved on the phone; it syncs when the server is reachable.
final class Queued extends WriteOutcome {
  const Queued();
}

/// The server refused it. It stays in the queue (failed or conflict) for the
/// technician to retry, discard or resolve.
final class Rejected extends WriteOutcome {
  const Rejected(this.failure);
  final Failure failure;
}

@immutable
class EngineState {
  const EngineState({this.running = false, this.sessionPaused = false, this.lastSyncedAt});

  final bool running;

  /// A 401 stopped the queue. It resumes after the next sign-in; nothing is lost.
  final bool sessionPaused;
  final DateTime? lastSyncedAt;
}

enum _Next { proceed, holdJob, stop }

/// Replays the mutation queue and uploads the media outbox, in order, when the
/// server is reachable.
///
/// - Order: queue rows replay by `seq`. A row waiting for its backoff stops the
///   run, so nothing overtakes it. A rejected row (failed or conflict) holds
///   only its own job's later rows. Photos wait until their job has no queued changes.
/// - After the server accepts a change, the job is re-fetched (which updates the
///   cache) before the row is deleted, so the screen never flips back.
/// - Network errors, 5xx and 429 retry with exponential backoff. A 401 pauses
///   the queue until sign-in. 409/404/403 mark a conflict. Other errors (422)
///   mark the change failed.
/// - Requests are spaced by `throttle` (the API allows 60 requests a minute).
class SyncEngine {
  SyncEngine({
    required this._store,
    required this._remote,
    required this._files,
    required this._userKey,
    required this._isOnline,
    required this._clock,
    required this._onJobChanged,
    this._onState,
    this._throttle = const Duration(milliseconds: 1100),
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final LocalStore _store;
  final JobsRepository _remote;
  final MediaFiles _files;
  final String? Function() _userKey;
  final Future<bool> Function() _isOnline;
  final DateTime Function() _clock;
  final void Function(String jobId) _onJobChanged;
  final void Function(EngineState state)? _onState;
  final Duration _throttle;
  final String Function() _newId;

  Future<void>? _run;
  bool _again = false;
  bool _force = false;
  bool _sessionPaused = false;
  bool _disposed = false;
  DateTime? _lastSyncedAt;
  DateTime? _lastSendAt;

  /// The failure behind each rejected row from this session (for the UI).
  final Map<String, Failure> _failures = {};

  EngineState get state =>
      EngineState(running: _run != null, sessionPaused: _sessionPaused, lastSyncedAt: _lastSyncedAt);

  void _emit() {
    if (!_disposed) _onState?.call(state);
  }

  void dispose() => _disposed = true;

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  /// Queues a change and, when online, sends it (and anything queued before it).
  Future<WriteOutcome> submit(MutationKind kind, String jobId, Map<String, Object?> payload) async {
    final user = _userKey();
    if (user == null) return const Rejected(UnauthorizedFailure());
    final queued = (await _store.outbox(user)).where((i) => i.jobId == jobId).toList();
    bool waiting(OutboxItem i) => i.status == MutationStatus.pending;

    switch (kind) {
      case MutationKind.saveReport:
        // Latest wins: one queued report save per job.
        for (final i in queued.where((i) => waiting(i) && i.kind == MutationKind.saveReport)) {
          await _store.removeFromOutbox(i.id);
        }
      case MutationKind.complete:
        // /complete carries the whole report: earlier queued saves and completes are redundant.
        for (final i in queued.where(
          (i) => waiting(i) && (i.kind == MutationKind.saveReport || i.kind == MutationKind.complete),
        )) {
          await _store.removeFromOutbox(i.id);
        }
      case MutationKind.removePart:
        final partId = asString(payload[Payload.partId]) ?? '';
        if (partId.startsWith(Payload.tempPartPrefix)) {
          // The part was added offline and never sent: drop both.
          final add = queued.firstWhereOrNull(
            (i) => waiting(i) && i.kind == MutationKind.addPart && i.payload[Payload.tempId] == partId,
          );
          if (add != null) {
            await _store.removeFromOutbox(add.id);
            return const Sent();
          }
        }
      case MutationKind.start || MutationKind.pause || MutationKind.resume:
        // A double tap: the same change is already on its way.
        final last = queued.lastWhereOrNull((i) => !i.isBlocked);
        if (last != null && last.kind == kind) return const Queued();
      case MutationKind.addPart:
        break;
    }

    final item = await _store.addToOutbox(
      OutboxItem(
        id: _newId(),
        seq: 0,
        userId: user,
        jobId: jobId,
        kind: kind,
        payload: payload,
        localTimestamp: _clock(),
      ),
    );
    await syncNow();
    final after = (await _store.outbox(user)).firstWhereOrNull((i) => i.id == item.id);
    if (after == null) return const Sent();
    if (after.isBlocked) {
      // Refused while the technician waited: the screen shows the error and they
      // can fix and resend, so it doesn't stay in the queue (or raise a banner).
      // Only changes refused later, during a replay, stay for the Sync screen.
      final failure = _failures.remove(item.id) ?? UnknownFailure(debugMessage: after.error);
      await _store.removeFromOutbox(item.id);
      _onJobChanged(jobId);
      return Rejected(failure);
    }
    return const Queued();
  }

  /// Copies the photos into app storage, queues them and, when online, uploads them.
  Future<WriteOutcome> enqueuePhotos(String jobId, List<PhotoUpload> photos, {String? caption}) async {
    final user = _userKey();
    if (user == null) return const Rejected(UnauthorizedFailure());
    final c = caption?.trim();
    final ids = <String>[];
    for (final p in photos) {
      final id = _newId();
      final path = _files.save(id, p.bytes, p.filename);
      await _store.putMedia(
        MediaItem(
          id: id,
          userId: user,
          jobId: jobId,
          filePath: path,
          filename: p.filename,
          mimeType: p.mimeType,
          caption: (c == null || c.isEmpty) ? null : c,
          createdAt: _clock(),
        ),
      );
      ids.add(id);
    }
    await syncNow();
    final left = (await _store.media(user)).where((m) => ids.contains(m.id)).toList();
    if (left.isEmpty) return const Sent();
    final failed = left.firstWhereOrNull((m) => m.status == MediaStatus.failed || m.status == MediaStatus.missing);
    if (failed != null) return Rejected(_failures[failed.id] ?? UnknownFailure(debugMessage: failed.error));
    return const Queued();
  }

  // ---------------------------------------------------------------------------
  // Replay
  // ---------------------------------------------------------------------------

  /// Runs the queue now. Concurrent calls share one run (and trigger one more
  /// pass if something was queued meanwhile). [force] ignores backoff timers.
  Future<void> syncNow({bool force = false}) {
    if (force) _force = true;
    final running = _run;
    if (running != null) {
      _again = true;
      return running;
    }
    final run = _loop().whenComplete(() {
      _run = null;
      _emit();
    });
    _run = run;
    _emit();
    return run;
  }

  /// After sign-in: lift the 401 pause and sync.
  Future<void> resumeAfterSignIn() {
    _sessionPaused = false;
    return syncNow(force: true);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      final force = _force;
      _force = false;
      final user = _userKey();
      if (user == null || _disposed || _sessionPaused) return;
      if (!await _isOnline()) return;
      await _drainMutations(user, force: force);
      if (_sessionPaused || _disposed) return;
      await _drainMedia(user, force: force);
      if (_sessionPaused || _disposed) return;
      // A completion held back for its photos goes once they're uploaded. Not
      // forced: anything that just failed keeps its backoff.
      await _drainMutations(user, force: false);
    } while (_again && !_disposed && !_sessionPaused);
  }

  bool _due(DateTime? next, {required bool force}) => force || next == null || !next.isAfter(_clock());

  Future<void> _pace() async {
    final last = _lastSendAt;
    if (last != null && _throttle > Duration.zero) {
      final wait = _throttle - _clock().difference(last);
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    _lastSendAt = _clock();
  }

  Future<void> _drainMutations(String user, {required bool force}) async {
    final held = <String>{};
    // Jobs with photos still on their way. Their completion waits: once a job is
    // completed the server refuses new photos (409), so they'd never arrive.
    // A photo that failed for good (waiting for the technician) or whose file is
    // gone doesn't hold the job; it stays on the Sync screen.
    final uploading = {
      for (final m in await _store.media(user))
        if (m.status == MediaStatus.pending ||
            m.status == MediaStatus.uploading ||
            (m.status == MediaStatus.failed && m.nextAttemptAt != null))
          m.jobId,
    };
    for (final item in await _store.outbox(user)) {
      if (_disposed || _sessionPaused) return;
      if (item.isBlocked) {
        held.add(item.jobId);
        continue;
      }
      if (held.contains(item.jobId)) continue;
      if (item.kind == MutationKind.complete && uploading.contains(item.jobId)) {
        held.add(item.jobId);
        continue;
      }
      // Waiting for its backoff: keep the order, send nothing after it yet.
      if (!_due(item.nextAttemptAt, force: force)) return;
      switch (await _send(item)) {
        case _Next.proceed:
          break;
        case _Next.holdJob:
          held.add(item.jobId);
        case _Next.stop:
          return;
      }
    }
  }

  Future<Result<void>> _transport(OutboxItem i) {
    final p = i.payload;
    return switch (i.kind) {
      MutationKind.start => _remote.start(i.jobId),
      MutationKind.pause => _remote.pause(i.jobId, reason: asString(p[Payload.reason]) ?? ''),
      MutationKind.resume => _remote.resume(i.jobId),
      MutationKind.saveReport => _remote.saveReport(i.jobId, reportDraftFromMap(p[Payload.report])),
      MutationKind.addPart => _remote.addPart(
        i.jobId,
        productId: asString(p[Payload.productId]) ?? '',
        quantity: asInt(p[Payload.quantity]) ?? 1,
      ),
      MutationKind.removePart => _remote.removePart(i.jobId, asString(p[Payload.partId]) ?? ''),
      MutationKind.complete => _remote.complete(
        i.jobId,
        reportDraftFromMap(p[Payload.report]),
        signatureDataUri: asString(p[Payload.signature]),
      ),
    };
  }

  static bool _transient(Failure f) => switch (f) {
    NetworkFailure() => true,
    ServerFailure(:final statusCode) => statusCode == null || statusCode >= 500 || statusCode == 429,
    _ => false,
  };

  static bool _conflict(Failure f) => switch (f) {
    ConflictFailure() => true,
    ServerFailure(:final statusCode) => statusCode == 404 || statusCode == 403 || statusCode == 410,
    _ => false,
  };

  static int? _status(Failure f) => switch (f) {
    ValidationFailure() => 422,
    ConflictFailure() => 409,
    UnauthorizedFailure() => 401,
    ServerFailure(:final statusCode) => statusCode,
    _ => null,
  };

  Future<_Next> _send(OutboxItem item) async {
    final attempt = item.copyWith(
      status: MutationStatus.sending,
      attempts: item.attempts + 1,
      lastAttemptAt: _clock(),
    );
    await _store.updateOutbox(attempt);
    _emit();
    await _pace();
    final failure = (await _transport(item)).failureOrNull;

    if (failure == null) {
      // Refresh the job (and its cache) before the change leaves the queue.
      await _remote.job(item.jobId);
      return _done(item);
    }

    // A 409 on a replay often means an earlier send went through but its reply
    // was lost (no idempotency key in the API). If the job is already where this
    // change was taking it, the change is done, not a conflict.
    if (failure is ConflictFailure) {
      final server = (await _remote.job(item.jobId)).valueOrNull;
      if (server != null && alreadyApplied(item, server)) return _done(item);
    }

    _failures[item.id] = failure;
    final error = failure.serverMessage;
    if (failure is UnauthorizedFailure) {
      await _store.updateOutbox(attempt.copyWith(status: MutationStatus.pending, attempts: item.attempts));
      _sessionPaused = true;
      return _Next.stop;
    }
    if (_transient(failure)) {
      await _store.updateOutbox(
        attempt.copyWith(
          status: MutationStatus.pending,
          nextAttemptAt: _clock().add(backoffFor(attempt.attempts)),
          error: error,
          httpStatus: _status(failure),
        ),
      );
      return _Next.stop;
    }
    await _store.updateOutbox(
      attempt.copyWith(
        status: _conflict(failure) ? MutationStatus.conflict : MutationStatus.failed,
        clearNextAttempt: true,
        // Only the server's readable reason: technical detail is never shown.
        error: error,
        httpStatus: _status(failure),
      ),
    );
    // Show the office's version of the job alongside the banner.
    _onJobChanged(item.jobId);
    return _Next.holdJob;
  }

  Future<_Next> _done(OutboxItem item) async {
    await _store.removeFromOutbox(item.id);
    _failures.remove(item.id);
    _lastSyncedAt = _clock();
    _onJobChanged(item.jobId);
    return _Next.proceed;
  }

  /// Whether [server] already shows the result of [item], so a 409 for it means
  /// "done before" rather than "the office changed the job".
  ///
  /// A completion only counts when the server's report carries this change's notes
  /// (or work location): if the office completed the job instead, the technician's
  /// report must stay in the queue as a conflict, not be dropped.
  @visibleForTesting
  static bool alreadyApplied(OutboxItem item, JobDetail server) {
    final s = server.job.status;
    switch (item.kind) {
      case MutationKind.start:
        return s == JobStatus.inProgress || s == JobStatus.paused;
      case MutationKind.resume:
        return s == JobStatus.inProgress;
      case MutationKind.pause:
        return s == JobStatus.paused;
      case MutationKind.complete:
        if (!s.isDone) return false;
        final mine = reportDraftFromMap(item.payload[Payload.report]);
        String norm(String? t) => (t ?? '').trim();
        final notes = norm(mine.technicianNotes);
        final location = norm(mine.workLocation);
        if (notes.isNotEmpty) return norm(server.report.technicianNotes) == notes;
        return location.isNotEmpty && norm(server.report.workLocation) == location;
      case MutationKind.saveReport || MutationKind.addPart || MutationKind.removePart:
        return false;
    }
  }

  /// Media gets a few automatic retries after a non-network failure, then waits for the technician.
  static const _maxMediaAutoRetries = 5;

  Future<void> _drainMedia(String user, {required bool force}) async {
    // A job's photos wait for its queued changes (e.g. a start made offline), but
    // not for its completion, which waits for them instead (see _drainMutations).
    final busyJobs = (await _store.outbox(
      user,
    )).where((i) => i.kind != MutationKind.complete).map((i) => i.jobId).toSet();
    for (final m in await _store.media(user)) {
      if (_disposed || _sessionPaused) return;
      if (busyJobs.contains(m.jobId) || m.status == MediaStatus.missing) continue;
      if (m.status == MediaStatus.failed && m.nextAttemptAt == null && !force) continue;
      if (!_due(m.nextAttemptAt, force: force)) continue;

      final bytes = _files.read(m.filePath);
      if (bytes == null) {
        await _store.putMedia(m.copyWith(status: MediaStatus.missing, clearNextAttempt: true));
        continue;
      }
      final attempt = m.copyWith(status: MediaStatus.uploading, attempts: m.attempts + 1, lastAttemptAt: _clock());
      await _store.putMedia(attempt);
      await _pace();
      final failure = (await _remote.addPhotos(
        m.jobId,
        [PhotoUpload(bytes: bytes, filename: m.filename, mimeType: m.mimeType)],
        caption: m.caption,
      )).failureOrNull;

      if (failure == null) {
        _files.delete(m.filePath);
        await _store.removeMedia(m.id);
        _failures.remove(m.id);
        _lastSyncedAt = _clock();
        _onJobChanged(m.jobId);
        continue;
      }
      _failures[m.id] = failure;
      if (failure is UnauthorizedFailure) {
        await _store.putMedia(attempt.copyWith(status: MediaStatus.pending, attempts: m.attempts));
        _sessionPaused = true;
        return;
      }
      if (_transient(failure)) {
        await _store.putMedia(
          attempt.copyWith(status: MediaStatus.pending, nextAttemptAt: _clock().add(backoffFor(attempt.attempts))),
        );
        return;
      }
      final auto = attempt.attempts < _maxMediaAutoRetries;
      await _store.putMedia(
        attempt.copyWith(
          status: MediaStatus.failed,
          nextAttemptAt: auto ? _clock().add(backoffFor(attempt.attempts)) : null,
          clearNextAttempt: !auto,
          error: failure.serverMessage,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // The technician's decisions (Sync screen and banners)
  // ---------------------------------------------------------------------------

  /// Puts a failed change or photo back in line and syncs.
  Future<void> retry(String id) async {
    final user = _userKey();
    if (user == null) return;
    final item = (await _store.outbox(user)).firstWhereOrNull((i) => i.id == id);
    if (item != null) {
      await _store.updateOutbox(
        item.copyWith(status: MutationStatus.pending, clearNextAttempt: true, clearError: true),
      );
    }
    final media = (await _store.media(user)).firstWhereOrNull((m) => m.id == id);
    if (media != null && media.status != MediaStatus.missing) {
      await _store.putMedia(media.copyWith(status: MediaStatus.pending, clearNextAttempt: true, clearError: true));
    }
    _failures.remove(id);
    await syncNow(force: true);
  }

  /// Drops a change or photo (deleting the photo file).
  Future<void> discard(String id) async {
    final user = _userKey();
    if (user == null) return;
    final item = (await _store.outbox(user)).firstWhereOrNull((i) => i.id == id);
    if (item != null) {
      await _store.removeFromOutbox(id);
      _onJobChanged(item.jobId);
    }
    final media = (await _store.media(user)).firstWhereOrNull((m) => m.id == id);
    if (media != null) {
      _files.delete(media.filePath);
      await _store.removeMedia(id);
    }
    _failures.remove(id);
    // Rows held behind a discarded one can go now.
    unawaited(syncNow());
  }

  /// Banner 6. Both choices take the job's unsent changes and photos out of the
  /// queues and keep a recoverable copy (Sync screen > Recovered work), so no
  /// work is silently lost. "Keep my work" also keeps the local report and
  /// signature drafts; "Use office version" removes them.
  Future<void> resolveConflict(String jobId, {required bool keepMine}) async {
    final user = _userKey();
    if (user == null) return;
    final changes = (await _store.outbox(user)).where((i) => i.jobId == jobId).toList();
    final photos = (await _store.media(user)).where((m) => m.jobId == jobId).toList();
    final now = _clock();
    if (changes.isNotEmpty || photos.isNotEmpty) {
      await _store.writeDraft(
        DraftEntry(
          userId: user,
          key: DraftEntry.recoveredKey(jobId, now),
          jobId: jobId,
          updatedAt: now,
          json: jsonEncode({
            'job_id': jobId,
            'job_number': changes.map((c) => c.payload[Payload.jobNumber]).whereType<String>().firstOrNull,
            'kept_mine': keepMine,
            'changes': [
              for (final c in changes)
                {
                  'kind': c.kind.name,
                  'at': c.localTimestamp.toIso8601String(),
                  'payload': {
                    for (final e in c.payload.entries)
                      if (e.key != Payload.signature) e.key: e.value,
                  },
                  'error': c.error,
                },
            ],
            'photos': [
              for (final p in photos) {'path': p.filePath, 'filename': p.filename, 'caption': p.caption},
            ],
          }),
        ),
      );
    }
    for (final c in changes) {
      await _store.removeFromOutbox(c.id);
      _failures.remove(c.id);
    }
    // Photo files stay on the phone; the recovered copy points at them.
    for (final p in photos) {
      await _store.removeMedia(p.id);
    }
    if (!keepMine) {
      await _store.removeDraft(user, DraftEntry.reportKey(jobId));
      await _store.removeDraft(user, DraftEntry.signatureKey(jobId));
    }
    _onJobChanged(jobId);
    unawaited(syncNow());
  }

  /// Deletes a recovered copy and the photo files it kept.
  Future<void> deleteRecovered(DraftEntry entry) async {
    final m = asMap(_tryDecode(entry.json));
    for (final p in asMapList(m?['photos'])) {
      if (asString(p['path']) case final path?) _files.delete(path);
    }
    await _store.removeDraft(entry.userId, entry.key);
  }

  static Object? _tryDecode(String s) {
    try {
      return jsonDecode(s);
    } on FormatException {
      return null;
    }
  }

  /// Unsent changes and photos (for the sign-out warning).
  Future<int> unsentCount() async {
    final user = _userKey();
    if (user == null) return 0;
    return (await _store.outbox(user)).length + (await _store.media(user)).length;
  }

  /// Explicit sign-out: deletes the user's queue, photos, drafts and the cache.
  /// [userKey] is for after the session ended (sign-out on all devices).
  Future<void> wipe([String? userKey]) async {
    final user = userKey ?? _userKey();
    if (user == null) return;
    for (final m in await _store.media(user)) {
      _files.delete(m.filePath);
    }
    for (final d in await _store.drafts(user)) {
      if (d.isRecovered) await deleteRecovered(d);
    }
    await _store.wipeUser(user);
    _failures.clear();
  }
}
