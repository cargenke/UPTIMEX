import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/data/db/app_database.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/domain/sync/sync_models.dart';

OutboxItem item(String id, {String user = 'u1', String job = '7', MutationKind kind = MutationKind.start}) =>
    OutboxItem(
      id: id,
      seq: 0,
      userId: user,
      jobId: job,
      kind: kind,
      payload: const {'reason': 'x', 'n': 1},
      localTimestamp: DateTime(2026, 11, 12, 9),
    );

MediaItem photo(String id, {String user = 'u1'}) => MediaItem(
  id: id,
  userId: user,
  jobId: '7',
  filePath: '/x/$id.jpg',
  filename: '$id.jpg',
  mimeType: 'image/jpeg',
  caption: 'c',
  createdAt: DateTime(2026, 11, 12, 9, int.parse(id.substring(1))),
);

/// The same contract, run against SQLite (drift, in memory) and the in-memory store.
void contract(String name, LocalStore Function() create, {Future<void> Function()? close}) {
  group(name, () {
    late LocalStore s;
    setUp(() => s = create());
    tearDown(() async => close?.call());

    test('cache: write, read, overwrite', () async {
      expect(await s.readCache('k'), isNull);
      await s.writeCache('k', '{"a":1}', DateTime(2026, 11, 12));
      await s.writeCache('k', '{"a":2}', DateTime(2026, 11, 13));
      final c = (await s.readCache('k'))!;
      expect((c.body, c.storedAt), ('{"a":2}', DateTime(2026, 11, 13)));
    });

    test('outbox: ordered by seq, per user; update keeps order; remove', () async {
      final a = await s.addToOutbox(item('a'));
      await s.addToOutbox(item('b', kind: MutationKind.pause));
      await s.addToOutbox(item('other', user: 'u2'));
      expect((await s.outbox('u1')).map((i) => i.id), ['a', 'b']);
      await s.updateOutbox(
        a.copyWith(status: MutationStatus.failed, attempts: 2, error: 'nope', httpStatus: 422),
      );
      final first = (await s.outbox('u1')).first;
      expect(
        (first.id, first.status, first.attempts, first.error, first.httpStatus),
        (
          'a',
          MutationStatus.failed,
          2,
          'nope',
          422,
        ),
      );
      expect(first.payload, {'reason': 'x', 'n': 1});
      await s.removeFromOutbox('a');
      expect((await s.outbox('u1')).map((i) => i.id), ['b']);
    });

    test('outbox: watch emits the current value, then changes', () async {
      final seen = <int>[];
      final sub = s.watchOutbox('u1').listen((l) => seen.add(l.length));
      await pumpEventQueue();
      await s.addToOutbox(item('a'));
      await pumpEventQueue();
      await s.removeFromOutbox('a');
      await pumpEventQueue();
      await sub.cancel();
      expect(seen.first, 0);
      expect(seen, containsAllInOrder([0, 1, 0]));
    });

    test('media: put (insert or update), ordered by time, remove', () async {
      await s.putMedia(photo('m2'));
      await s.putMedia(photo('m1'));
      await s.putMedia(photo('m1').copyWith(status: MediaStatus.failed, attempts: 3));
      final all = await s.media('u1');
      expect(all.map((m) => m.id), ['m1', 'm2']);
      expect((all.first.status, all.first.attempts), (MediaStatus.failed, 3));
      await s.removeMedia('m1');
      expect((await s.media('u1')).map((m) => m.id), ['m2']);
    });

    test('drafts and settings; wipeUser removes only that user (and the cache)', () async {
      final d = DraftEntry(userId: 'u1', key: 'report:7', jobId: '7', json: '{}', updatedAt: DateTime(2026));
      await s.writeDraft(d);
      await s.writeDraft(DraftEntry(userId: 'u2', key: 'report:7', jobId: '7', json: '{}', updatedAt: DateTime(2026)));
      expect((await s.readDraft('u1', 'report:7'))!.json, '{}');
      await s.writeSetting('theme_mode', 'dark');
      await s.writeCache('job:7', '{}', DateTime(2026));
      await s.addToOutbox(item('a'));
      await s.putMedia(photo('m1'));

      await s.wipeUser('u1');
      expect(await s.readDraft('u1', 'report:7'), isNull);
      expect(await s.readDraft('u2', 'report:7'), isNotNull);
      expect(await s.outbox('u1'), isEmpty);
      expect(await s.media('u1'), isEmpty);
      expect(await s.readCache('job:7'), isNull);
      expect(await s.readSetting('theme_mode'), 'dark'); // a device preference, not user data
    });
  });
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  contract('DriftLocalStore (SQLite in memory)', () {
    db = AppDatabase(NativeDatabase.memory());
    return DriftLocalStore(db);
  }, close: () => db.close());
  contract('MemoryLocalStore', MemoryLocalStore.new);
}
