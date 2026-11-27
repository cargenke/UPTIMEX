import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/data/api/jobs_api.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/dto/job_media_parsers.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/parts/application/parts_providers.dart';
import 'package:uptimex/features/technician/photos/application/photos_providers.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

void main() {
  group('parsing GUESSED part / photo / signature shapes', () {
    test('REAL completed job (hive-test): part, photo and signature', () {
      final d = JobDetailDto.fromBody(loadFixture('real/job_detail_completed.json'))!.toEntity();
      expect(d.job.status, JobStatus.completed);
      final part = d.parts.single;
      expect((part.id, part.code, part.quantity, part.unitPrice, part.total), ('1', 'DS400403-00035', 1.0, 0.0, 0.0));
      final photo = d.photos.single;
      expect((photo.id, photo.caption, photo.takenBy), ('1', null, '<redacted:by>'));
      expect(photo.takenAt!.isAtSameMomentAs(DateTime.parse('2026-11-06T15:07:41+03:00')), isTrue);
      expect(d.signature!.signedAt!.isAtSameMomentAs(DateTime.parse('2026-11-06T15:08:54+03:00')), isTrue);
      expect(d.signature!.signedBy, isNull);
      expect(d.actions.canAddParts, isFalse);
    });

    test('flat part', () {
      final p = parseJobPart({
        'id': 31,
        'product_id': 696,
        'code': 'IRSN54672522',
        'name': 'Belt',
        'quantity': 2,
        'unit_price': '16531',
        'total': 33062,
      })!;
      expect((p.id, p.productId, p.code, p.name, p.quantity), ('31', '696', 'IRSN54672522', 'Belt', 2.0));
      expect(p.total, 33062);
    });

    test('part with a nested product; total computed from qty × price', () {
      final p = parseJobPart({
        'id': '9',
        'qty': '3',
        'product': {'id': 5, 'code': 'X1', 'name': 'Filter', 'price': 100},
      })!;
      expect((p.productId, p.code, p.name, p.unitPrice, p.total), ('5', 'X1', 'Filter', 100.0, 300.0));
    });

    test('items without an id are skipped', () {
      expect(parseJobPart({'name': 'x'}), isNull);
      expect(parseJobPhoto({'caption': 'x'}), isNull);
    });

    test('photo', () {
      final p = parseJobPhoto({'id': 4, 'caption': 'Before', 'created_at': '2026-11-12T09:00:00+03:00'})!;
      expect((p.id, p.caption, p.takenAt != null), ('4', 'Before', true));
    });

    test('signature: null, empty, URL, true or object', () {
      expect(parseSignature(null), isNull);
      expect(parseSignature(''), isNull);
      expect(parseSignature(false), isNull);
      expect(parseSignature('https://x/sig.png'), isNotNull);
      expect(parseSignature(true), isNotNull);
      final s = parseSignature({'signed_by': 'Jane', 'signed_at': '2026-11-12 10:00:00'})!;
      expect((s.signedBy, s.signedAt?.hour), ('Jane', 10));
    });

    test('REAL job detail with injected parts and photos', () {
      final body = loadFixture('real/job_detail.json');
      final data = body['data'] as Map<String, dynamic>
        ..['parts'] = [
          {'id': 1, 'name': 'A', 'quantity': 1, 'unit_price': 50},
          {'id': 2, 'name': 'B', 'quantity': 2, 'unit_price': 25},
          {'name': 'no id, skipped'},
        ]
        ..['photos'] = [
          {'id': 10, 'caption': 'c'},
        ]
        ..['signature'] = {'signed_by': 'Jane'};
      final d = JobDetailDto.fromBody(body)!.toEntity();
      expect(d.partsCount, 2);
      expect(d.photosCount, 1);
      expect(d.hasSignature, isTrue);
      // parts_total is 0 in the fixture, so the line totals are summed.
      expect(d.partsTotalOrSum, 100);
      data['parts_total'] = 999;
      expect(JobDetailDto.fromBody(body)!.toEntity().partsTotalOrSum, 999);
    });
  });

  group('JobsApi parts and photos', () {
    late FakeAdapter adapter;
    JobsRepositoryImpl repo(({int status, Object? body}) Function(RequestOptions) handler) {
      adapter = FakeAdapter(handler);
      return JobsRepositoryImpl(
        JobsApi(
          createDio(
            config: testConfig,
            tokenStorage: InMemoryTokenStorage('t'),
            onUnauthorized: () {},
            adapter: adapter,
          ),
        ),
      );
    }

    test('catalogue: GET with q; parses the REAL response', () async {
      final r = repo((_) => (status: 200, body: loadFixture('real/parts_catalogue_q_filter.json')));
      final c = (await r.catalogue('7', 'belt')).valueOrNull!;
      expect(adapter.requests.single.path, '/jobs/7/parts/catalogue');
      expect(adapter.requests.single.queryParameters, {'q': 'belt'});
      expect(c.productLine, 'Ingersoll Rand');
      final priced = c.items.firstWhere((i) => i.id == '696');
      expect((priced.code, priced.price, priced.hasPrice), ('IRSN54672522', 16531.0, true));
      expect(c.items.first.hasPrice, isFalse); // price 0 -> price on request
    });

    test('catalogue: REAL 422 for an empty q', () async {
      final r = repo((_) => (status: 422, body: loadFixture('real/parts_catalogue_empty_q.json')));
      final f = (await r.catalogue('7', '')).failureOrNull! as ValidationFailure;
      expect(f.firstErrorFor('q'), 'The q field is required.');
    });

    test('addPart posts a numeric product_id; removePart deletes by id', () async {
      final r = repo((_) => (status: 200, body: {'message': 'ok'}));
      expect((await r.addPart('7', productId: '696', quantity: 2)).isOk, isTrue);
      expect((await r.removePart('7', '31')).isOk, isTrue);
      final add = adapter.requests[0];
      final body = add.data is String ? jsonDecode(add.data as String) : add.data;
      expect((add.method, add.path), ('POST', '/jobs/7/parts'));
      expect(body, {'product_id': 696, 'quantity': 2});
      expect((adapter.requests[1].method, adapter.requests[1].path), ('DELETE', '/jobs/7/parts/31'));
    });

    test('addPhotos: multipart photos[] plus one caption; reports progress', () async {
      final r = repo((_) => (status: 200, body: {'message': 'ok'}));
      final photo = PhotoUpload(bytes: Uint8List.fromList([1, 2, 3]), filename: 'a.jpg');
      final progress = <double>[];
      final result = await r.addPhotos('7', [photo, photo], caption: '  Before  ', onProgress: progress.add);
      expect(result.isOk, isTrue);
      final req = adapter.requests.single;
      expect((req.method, req.path), ('POST', '/jobs/7/photos'));
      final form = req.data as FormData;
      expect(form.files.map((f) => f.key), ['photos[]', 'photos[]']);
      expect(form.files.first.value.filename, 'a.jpg');
      expect(form.files.first.value.contentType.toString(), 'image/jpeg');
      expect(form.fields.map((e) => '${e.key}=${e.value}'), ['caption=Before']);
      expect(progress, isNotEmpty);
    });

    test('photo and signature: authenticated GET of image bytes', () async {
      final r = repo((_) => (status: 200, body: 'png-bytes'));
      expect((await r.photo('7', '10')).valueOrNull, isNotEmpty);
      expect((await r.signature('7')).valueOrNull, isNotEmpty);
      expect(adapter.requests.map((o) => o.path), ['/jobs/7/photos/10', '/jobs/7/signature']);
      expect(adapter.requests.first.headers['Accept'], kAcceptImage);
      expect(adapter.requests.first.headers['Authorization'], 'Bearer t');
      expect(adapter.requests.first.responseType, ResponseType.bytes);
    });

    test('photo 404 -> ServerFailure', () async {
      final r = repo((_) => (status: 404, body: {'message': 'No query results'}));
      expect((await r.photo('7', '999')).failureOrNull, isA<ServerFailure>());
    });
  });

  group('signature', () {
    test('a tap or a short scribble is not a signature; a real stroke is', () {
      var s = const SignatureStrokes().startStroke(Offset.zero);
      expect(s.isMeaningful, isFalse);
      s = s.extend(const Offset(60, 0));
      expect(s.isMeaningful, isFalse);
      s = s.startStroke(const Offset(0, 10)).extend(const Offset(80, 10));
      expect(s.inkLength, 140);
      expect(s.isMeaningful, isTrue);
      expect(s.undo().isMeaningful, isFalse);
      expect(s.undo().undo().undo().isEmpty, isTrue);
    });

    testWidgets('exports a PNG and a data URI', (tester) async {
      final strokes = const SignatureStrokes().startStroke(const Offset(10, 10)).extend(const Offset(200, 80));
      final png = (await tester.runAsync(() => exportSignaturePng(strokes, const Size(300, 150))))!;
      expect(png.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      final draft = SignatureDraft(png: png, capturedAt: DateTime(2026, 11, 12));
      expect(draft.dataUri, startsWith('data:image/png;base64,iVBORw0KGgo'));
    });
  });

  group('controllers', () {
    ProviderContainer containerWith(FakeJobsRepository fake, {LocalStore? store}) {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          jobsRepositoryProvider.overrideWithValue(fake),
          ...offlineOverrides(store: store),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    const belt = CatalogueItem(id: '696', code: 'IRSN54672522', name: 'Belt', price: 16531);

    test('PartsController.add sends through the queue, then re-fetches the job', () async {
      final fake = FakeJobsRepository();
      final c = containerWith(fake);
      final sub = c.listen(jobDetailProvider('7'), (_, _) {});
      addTearDown(sub.close);
      await c.read(jobDetailBaseProvider('7').future);
      fake.calls.clear();

      expect(await c.read(partsControllerProvider('7').notifier).add(belt, quantity: 2), isA<Sent>());
      expect(c.read(partsControllerProvider('7')), isEmpty);
      final d = await c.read(jobDetailBaseProvider('7').future);
      expect(d.parts.single.productId, '696');
      expect(fake.calls, containsAllInOrder(['addPart:7:696:2', 'job:7']));
    });

    test('offline: the part shows at once; removing it before it syncs cancels both', () async {
      final fake = FakeJobsRepository()..actionResults['addPart'] = const Err(NetworkFailure(NetworkIssue.timeout));
      final store = MemoryLocalStore();
      final c = containerWith(fake, store: store);
      final sub = c.listen(jobDetailProvider('7'), (_, _) {});
      addTearDown(sub.close);
      await c.read(jobDetailBaseProvider('7').future);

      // The app keeps the queue streams active (syncTriggersProvider); so does this test.
      final keep = c.listen(outboxProvider, (_, _) {});
      addTearDown(keep.close);
      expect(await c.read(partsControllerProvider('7').notifier).add(belt, quantity: 2), isA<Queued>());
      await Future<void>.delayed(Duration.zero);
      final shown = c.read(jobDetailProvider('7')).value!.parts.single;
      expect((shown.name, shown.quantity, shown.id.startsWith('local-')), ('Belt', 2.0, true));

      expect(await c.read(partsControllerProvider('7').notifier).remove(shown), isA<Sent>());
      await Future<void>.delayed(Duration.zero);
      expect(c.read(jobDetailProvider('7')).value!.parts, isEmpty);
      expect(await store.outbox('u1'), isEmpty);
      expect(fake.calls.where((x) => x.startsWith('removePart')), isEmpty); // never sent
    });

    test('PhotoUploadController: offline photos wait in app storage; busy while copying', () async {
      final fake = FakeJobsRepository()..actionResults['addPhotos'] = const Err(NetworkFailure(NetworkIssue.timeout));
      final store = MemoryLocalStore();
      final c = containerWith(fake, store: store);
      final seen = <bool>[];
      c.listen(photoUploadProvider('7'), (_, v) => seen.add(v));
      final photo = PhotoUpload(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png');
      final outcome = await c.read(photoUploadProvider('7').notifier).upload([photo], caption: 'x');
      expect(outcome, isA<Queued>());
      expect(seen, [true, false]);
      final queued = (await store.media('u1')).single;
      expect((queued.status, queued.caption, File(queued.filePath).existsSync()), (MediaStatus.pending, 'x', true));
    });

    test('mimeFromName', () {
      expect(mimeFromName('a.PNG'), 'image/png');
      expect(mimeFromName('a.heic'), 'image/heic');
      expect(mimeFromName('a'), 'image/jpeg');
    });
  });
}
