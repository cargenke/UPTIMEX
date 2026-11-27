import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/sync/media_files.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';

import '../helpers/fake_jobs_repository.dart';

void main() {
  late FakeJobsRepository remote;
  late MemoryLocalStore store;
  late MediaFiles files;
  late DateTime now;
  late bool online;
  late String? user;
  late List<String> changed;
  late SyncEngine engine;

  setUp(() {
    remote = FakeJobsRepository();
    store = MemoryLocalStore();
    files = MediaFiles(Directory.systemTemp.createTempSync('uptimex_engine_'));
    now = DateTime(2026, 11, 12, 9);
    online = true;
    user = 'u1';
    changed = [];
    var n = 0;
    engine = SyncEngine(
      store: store,
      remote: remote,
      files: files,
      userKey: () => user,
      isOnline: () async => online,
      clock: () => now,
      onJobChanged: changed.add,
      throttle: Duration.zero,
      newId: () => 'id${++n}',
    );
  });

  List<String> sent() => remote.calls.where((c) => !c.startsWith('job:')).toList();

  /// The office moved the job on (completed it with its own report), so a 409
  /// for the technician's change is a real conflict, not "already done".
  void officeCompleted(String id) {
    final d = remote.details[id]!.valueOrNull!;
    remote.details[id] = Ok(d.copyWith(job: d.job.copyWith(status: JobStatus.completed)));
  }

  Future<List<OutboxItem>> queue() => store.outbox('u1');
  const net = Err<void>(NetworkFailure(NetworkIssue.noConnection));

  group('mutations', () {
    test('online: sent at once, the job re-fetched, then removed from the queue', () async {
      expect(await engine.submit(MutationKind.start, '7', {}), isA<Sent>());
      expect(remote.calls, ['start:7', 'job:7']);
      expect(await queue(), isEmpty);
      expect(changed, ['7']);
      expect(engine.state.lastSyncedAt, now);
    });

    test('no network: queued, nothing sent; replayed in order when the network returns', () async {
      online = false;
      expect(await engine.submit(MutationKind.start, '7', {}), isA<Queued>());
      expect(await engine.submit(MutationKind.pause, '7', {Payload.reason: 'Break'}), isA<Queued>());
      expect(await engine.submit(MutationKind.start, '9', {}), isA<Queued>());
      expect(remote.calls, isEmpty);

      online = true;
      await engine.syncNow();
      expect(sent(), ['start:7', 'pause:7:Break', 'start:9']);
      expect(await queue(), isEmpty);
    });

    test('server unreachable: backoff; nothing overtakes the waiting change', () async {
      remote.actionResults['start'] = net;
      expect(await engine.submit(MutationKind.start, '7', {}), isA<Queued>());
      expect(await engine.submit(MutationKind.start, '9', {}), isA<Queued>());
      var q = await queue();
      expect((q.first.attempts, q.first.nextAttemptAt), (1, now.add(const Duration(seconds: 5))));
      expect(sent(), ['start:7']); // 9 waits behind 7

      remote.actionResults.remove('start');
      await engine.syncNow(); // not due yet
      expect(sent(), ['start:7']);
      now = now.add(const Duration(seconds: 6));
      await engine.syncNow();
      expect(sent(), ['start:7', 'start:7', 'start:9']);
      q = await queue();
      expect(q, isEmpty);
    });

    test('5xx and 429 retry like network errors', () async {
      remote.actionResults['start'] = const Err(ServerFailure(statusCode: 503));
      expect(await engine.submit(MutationKind.start, '7', {}), isA<Queued>());
      remote.actionResults['start'] = const Err(ServerFailure(statusCode: 429));
      await engine.syncNow(force: true);
      final q = (await queue()).single;
      expect((q.status, q.attempts, q.httpStatus), (MutationStatus.pending, 2, 429));
    });

    test('401 pauses the queue (nothing lost); sign-in resumes it', () async {
      remote.actionResults['start'] = const Err(UnauthorizedFailure());
      expect(await engine.submit(MutationKind.start, '7', {}), isA<Queued>());
      expect(engine.state.sessionPaused, isTrue);
      expect((await queue()).single.status, MutationStatus.pending);
      await engine.submit(MutationKind.pause, '7', {Payload.reason: 'x'});
      expect(sent(), ['start:7']); // paused: not even tried

      remote.actionResults.remove('start');
      await engine.resumeAfterSignIn();
      expect(sent(), ['start:7', 'start:7', 'pause:7:x']);
      expect(engine.state.sessionPaused, isFalse);
    });

    test('rejected while the technician waits (online): returned, not left queued', () async {
      officeCompleted('7');
      remote.actionResults['start'] = const Err(ConflictFailure(serverMessage: "Can't start"));
      final o = await engine.submit(MutationKind.start, '7', {});
      expect((o as Rejected).failure.serverMessage, "Can't start");
      expect(await queue(), isEmpty);
    });

    test('rejected during a replay: conflict holds only that job; others continue', () async {
      online = false;
      await engine.submit(MutationKind.start, '7', {});
      await engine.submit(MutationKind.pause, '7', {Payload.reason: 'x'});
      await engine.submit(MutationKind.start, '9', {});
      officeCompleted('7');
      remote.actionResults['start'] = const Err(ConflictFailure(serverMessage: 'Job is Cancelled'));
      online = true;
      await engine.syncNow();
      // 7's start conflicts, so 7's pause waits; 9's start was also refused (same fake result).
      expect(sent(), ['start:7', 'start:9']);
      final q = await queue();
      expect(q.map((i) => (i.jobId, i.kind, i.status)), [
        ('7', MutationKind.start, MutationStatus.conflict),
        ('7', MutationKind.pause, MutationStatus.pending),
        ('9', MutationKind.start, MutationStatus.conflict),
      ]);
      expect(q.first.error, 'Job is Cancelled');
      expect(q.first.httpStatus, 409);
    });

    test('422 during a replay: failed; Retry resends; Discard drops it', () async {
      online = false;
      await engine.submit(MutationKind.pause, '7', {Payload.reason: ''});
      remote.actionResults['pause'] = const Err(ValidationFailure(serverMessage: 'The reason field is required.'));
      online = true;
      await engine.syncNow();
      var q = (await queue()).single;
      expect((q.status, q.error, q.httpStatus), (MutationStatus.failed, 'The reason field is required.', 422));

      await engine.retry(q.id);
      q = (await queue()).single;
      expect(q.attempts, 2);
      await engine.discard(q.id);
      expect(await queue(), isEmpty);
    });

    test('coalescing: one queued report save per job (latest wins); complete folds them in', () async {
      online = false;
      Map<String, Object?> report(String notes) => {
        Payload.report: {'technician_notes': notes},
      };
      await engine.submit(MutationKind.saveReport, '7', report('a'));
      await engine.submit(MutationKind.saveReport, '7', report('ab'));
      var q = await queue();
      expect(q.single.kind, MutationKind.saveReport);
      expect(reportDraftFromMap(q.single.payload[Payload.report]).technicianNotes, 'ab');
      await engine.submit(MutationKind.complete, '7', report('done'));
      q = await queue();
      expect(q.map((i) => i.kind), [MutationKind.complete]);
    });

    test('409 on a replay when the job is already there: done, not a conflict', () async {
      // job 7 is in progress on the server; the earlier Start went through but its reply was lost.
      online = false;
      await engine.submit(MutationKind.start, '7', {});
      await engine.submit(MutationKind.pause, '7', {Payload.reason: 'Parts'});
      remote.actionResults['start'] = const Err(ConflictFailure(serverMessage: "Can't start: In Progress"));
      online = true;
      await engine.syncNow();
      expect(sent(), ['start:7', 'pause:7:Parts']);
      expect(await queue(), isEmpty);
    });

    test('409 on a replayed completion: done only if the server has this report', () async {
      Map<String, Object?> report(String notes) => {
        Payload.report: {'technician_notes': notes, 'work_location': 'Gate 2'},
      };
      final d = remote.details['7']!.valueOrNull!;
      remote.actionResults['complete'] = const Err(ConflictFailure(serverMessage: 'Already completed'));

      // Ours: the server's report carries these notes (the first send's reply was lost).
      remote.details['7'] = Ok(
        d.copyWith(
          job: d.job.copyWith(status: JobStatus.completed),
          report: d.report.copyWith(technicianNotes: 'Replaced hose'),
        ),
      );
      online = false;
      await engine.submit(MutationKind.complete, '7', report('Replaced hose'));
      online = true;
      await engine.syncNow();
      expect(await queue(), isEmpty);

      // The office's: different notes. The technician's report stays as a conflict.
      remote.details['7'] = Ok(
        d.copyWith(
          job: d.job.copyWith(status: JobStatus.invoiced),
          report: d.report.copyWith(technicianNotes: 'Closed by office'),
        ),
      );
      online = false;
      await engine.submit(MutationKind.complete, '7', report('Replaced hose'));
      online = true;
      await engine.syncNow();
      expect((await queue()).single.status, MutationStatus.conflict);
    });

    test('a completion waits for its photos; the photos do not wait for it', () async {
      online = false;
      await engine.enqueuePhotos('7', [PhotoUpload(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png')]);
      await engine.submit(MutationKind.complete, '7', {
        Payload.report: {'technician_notes': 'Done', 'work_location': 'Gate 2'},
      });
      await engine.submit(MutationKind.start, '9', {});
      online = true;
      await engine.syncNow();
      expect(sent(), ['start:9', 'addPhotos:7:1', 'complete:7']);
      expect(await queue(), isEmpty);
      expect(await store.media('u1'), isEmpty);
    });

    test('a photo that failed for good does not block the completion', () async {
      online = false;
      await engine.enqueuePhotos('7', [PhotoUpload(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png')]);
      final m = (await store.media('u1')).single;
      await store.putMedia(m.copyWith(status: MediaStatus.failed, clearNextAttempt: true));
      await engine.submit(MutationKind.complete, '7', {
        Payload.report: {'technician_notes': 'Done', 'work_location': 'Gate 2'},
      });
      online = true;
      await engine.syncNow();
      expect(sent(), ['complete:7']);
    });

    test('a double tap is not queued twice', () async {
      online = false;
      await engine.submit(MutationKind.start, '7', {});
      expect(await engine.submit(MutationKind.start, '7', {}), isA<Queued>());
      expect(await queue(), hasLength(1));
    });
  });

  group('conflict resolution', () {
    Future<void> conflictWithWork() async {
      online = false;
      await engine.submit(MutationKind.start, '7', {Payload.jobNumber: 'FSJ-1'});
      await engine.submit(MutationKind.saveReport, '7', {
        Payload.report: {'technician_notes': 'Replaced belt'},
      });
      await engine.enqueuePhotos('7', [PhotoUpload(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png')]);
      for (final key in [DraftEntry.reportKey('7'), DraftEntry.signatureKey('7')]) {
        await store.writeDraft(DraftEntry(userId: 'u1', key: key, jobId: '7', json: '{}', updatedAt: now));
      }
      officeCompleted('7');
      remote.actionResults['start'] = const Err(ConflictFailure(serverMessage: 'Job is Cancelled'));
      online = true;
      await engine.syncNow();
    }

    test('Use office version: queues emptied, a recoverable copy kept, local drafts removed', () async {
      await conflictWithWork();
      final photoPath = (await store.media('u1')).single.filePath;
      await engine.resolveConflict('7', keepMine: false);

      expect(await queue(), isEmpty);
      expect(await store.media('u1'), isEmpty);
      expect(File(photoPath).existsSync(), isTrue); // kept for the recovered copy
      final drafts = await store.drafts('u1');
      expect(drafts.map((d) => d.key.split(':').first), ['recovered']);
      final copy = jsonDecode(drafts.single.json) as Map<String, dynamic>;
      expect(copy['job_number'], 'FSJ-1');
      expect((copy['changes'] as List).length, 2);
      expect(((copy['photos'] as List).single as Map)['path'], photoPath);

      await engine.deleteRecovered(drafts.single);
      expect(File(photoPath).existsSync(), isFalse);
      expect(await store.drafts('u1'), isEmpty);
    });

    test('Keep my work: also keeps the report and signature drafts', () async {
      await conflictWithWork();
      await engine.resolveConflict('7', keepMine: true);
      final keys = (await store.drafts('u1')).map((d) => d.key.split(':').first).toSet();
      expect(keys, {'recovered', 'report', 'signature'});
    });
  });

  group('media outbox', () {
    PhotoUpload png(String name) => PhotoUpload(bytes: kTinyPng, filename: name, mimeType: 'image/png');

    test('copied to app storage at once; uploaded one by one; file deleted after the server confirms', () async {
      expect(await engine.enqueuePhotos('7', [png('a.png'), png('b.png')], caption: ' Before '), isA<Sent>());
      expect(remote.uploads.map((u) => (u.photos.single.filename, u.caption)), [
        ('a.png', 'Before'),
        ('b.png', 'Before'),
      ]);
      expect(await store.media('u1'), isEmpty);
      expect(files.dir.listSync(), isEmpty);
    });

    test('offline: kept with the file; uploaded later', () async {
      online = false;
      expect(await engine.enqueuePhotos('7', [png('a.png')]), isA<Queued>());
      final m = (await store.media('u1')).single;
      expect((m.status, File(m.filePath).existsSync()), (MediaStatus.pending, true));
      online = true;
      await engine.syncNow();
      expect(await store.media('u1'), isEmpty);
    });

    test("photos wait for their job's queued changes (e.g. a start made offline)", () async {
      online = false;
      await engine.submit(MutationKind.start, '7', {});
      await engine.enqueuePhotos('7', [png('a.png')]);
      remote.actionResults['start'] = net;
      online = true;
      await engine.syncNow();
      expect(remote.uploads, isEmpty);
      remote.actionResults.remove('start');
      await engine.syncNow(force: true);
      expect(sent(), ['start:7', 'start:7', 'addPhotos:7:1']);
    });

    test('a vanished file is marked missing, not retried', () async {
      online = false;
      await engine.enqueuePhotos('7', [png('a.png')]);
      File((await store.media('u1')).single.filePath).deleteSync();
      online = true;
      await engine.syncNow();
      expect((await store.media('u1')).single.status, MediaStatus.missing);
      expect(remote.uploads, isEmpty);
    });

    test('refused uploads retry automatically a few times, then wait for the technician', () async {
      remote.actionResults['addPhotos'] = const Err(ValidationFailure(serverMessage: 'Too large'));
      expect(await engine.enqueuePhotos('7', [png('a.png')]), isA<Rejected>());
      for (var i = 0; i < 6; i++) {
        now = now.add(const Duration(minutes: 30));
        await engine.syncNow();
      }
      final m = (await store.media('u1')).single;
      expect((m.status, m.attempts, m.nextAttemptAt, m.error), (MediaStatus.failed, 5, null, 'Too large'));

      remote.actionResults.remove('addPhotos');
      await engine.retry(m.id);
      expect(await store.media('u1'), isEmpty);
    });
  });

  test('wipe (explicit sign-out) deletes the queue, photo files and drafts', () async {
    online = false;
    await engine.submit(MutationKind.start, '7', {});
    await engine.enqueuePhotos('7', [PhotoUpload(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png')]);
    expect(await engine.unsentCount(), 2);
    await engine.wipe();
    expect(await engine.unsentCount(), 0);
    expect(files.dir.listSync(), isEmpty);
  });

  test('signed out: nothing is queued', () async {
    user = null;
    expect(await engine.submit(MutationKind.start, '7', {}), isA<Rejected>());
    expect(remote.calls, isEmpty);
  });
}
