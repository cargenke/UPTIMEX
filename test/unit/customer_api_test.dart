import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';

import '../helpers/fake_jobs_repository.dart' show kTinyPng;
import '../helpers/helpers.dart';

Map<String, dynamic> customerFixture(String name) => loadFixture('customer/$name');

void main() {
  group('parsing (shapes from the backend code)', () {
    test('/me', () {
      final me = CustomerMe.fromJson(customerFixture('me.json'))!;
      expect(me.account.cardCode, 'C-TOY-C00011');
      expect(me.orderLines, ['DEVELON', 'TVS']);
      expect(me.canOrderParts, isTrue);
      expect(me.requestTypes.single.key, 'service');
    });

    test('/overview', () {
      final o = CustomerOverview.fromJson(customerFixture('overview.json'));
      expect((o.units, o.openRequests, o.openBreakdowns, o.completed90Days), (3, 1, 1, 4));
      expect(o.fleet.map((f) => (f.key, f.count)), [('DEVELON', 2), ('_unassigned', 1)]);
      final r = o.recent.single;
      expect((r.id, r.tone, r.isBreakdown, r.status), ('31', RequestTone.booked, true, 'Visit booked'));
      expect(o.feedbackDue?.requestId, '12');
    });

    test('/equipment and /equipment/{id}', () {
      final p = EquipmentPage.fromJson(customerFixture('equipment.json'));
      expect(p.units.map((u) => (u.id, u.onAmc)), [('7', true), ('8', false)]);
      expect(p.units.first.amcUntil, DateTime(2027, 11, 11));
      expect(p.meta.hasMore, isTrue);

      final d = EquipmentDetail.fromJson(customerFixture('unit.json'))!;
      final byKey = {for (final t in d.requestTypes) t.key: t};
      expect(byKey['service']!.asksBilling, isTrue);
      expect(byKey['service']!.usesSimpleForm, isTrue);
      expect(byKey['units']!.usesSimpleForm, isFalse); // later step
      expect(byKey['amc']!.usesSimpleForm, isFalse);
      expect(d.history.single.number, 'FSJ-202611-0031');
    });

    test('/requests and /requests/{id}', () {
      final p = RequestsPage.fromJson(customerFixture('requests_open.json'));
      expect((p.items.length, p.openCount), (1, 1));

      final d = RequestDetail.fromJson(customerFixture('request_detail.json'))!;
      expect(d.billingText, 'Paid service');
      expect(d.steps.map((s) => (s.label, s.done, s.skipped)).toList()[1], ('Quotation shared', false, true));
      expect(d.thread.map((m) => m.mine), [true, false]);
      final f = d.thread.last.files.single;
      expect((f.id, f.ext, f.viewable), ('55', 'PDF', true));
      expect(d.actions.canReply, isTrue);
      expect(d.filesAllowed.extensions, ['pdf', 'jpg', 'jpeg', 'png']);
    });

    test('junk never crashes', () {
      expect(CustomerMe.fromJson('x'), isNull);
      expect(CustomerOverview.fromJson(null).recent, isEmpty);
      expect(EquipmentPage.fromJson(42).units, isEmpty);
      expect(RequestDetail.fromJson({'number': 'no id'}), isNull);
      expect(RequestTone.parse('purple'), RequestTone.unknown);
    });
  });

  group('CustomerApi', () {
    late FakeAdapter adapter;
    late MemoryLocalStore store;

    CustomerApi api({String? scope = '4'}) => CustomerApi(
      createDio(
        config: testConfig,
        baseUrl: testConfig.customerBaseUrl,
        tokenStorage: InMemoryTokenStorage('cus_abc'),
        onUnauthorized: () {},
        adapter: adapter,
      ),
      scope: scope,
      cache: store,
      clock: () => DateTime(2026, 11, 24, 9),
    );

    Object? body(int i) {
      final d = adapter.requests[i].data;
      return d is String ? jsonDecode(d) : d;
    }

    setUp(() {
      store = MemoryLocalStore();
      adapter = FakeAdapter(
        (o) => switch (o.path) {
          '/overview' => (status: 200, body: customerFixture('overview.json')),
          '/requests' when o.method == 'POST' => (status: 201, body: customerFixture('raise_created.json')),
          '/requests/31/messages' => (
            status: 201,
            body: {'message': 'Message sent.', 'request': customerFixture('request_detail.json')},
          ),
          '/requests/parts-search' => (
            status: 200,
            body: {
              'data': [
                {'code': 'KB-HOSE-1', 'name': 'HYDRAULIC HOSE'},
              ],
            },
          ),
          _ => (status: 200, body: {'message': 'ok'}),
        },
      );
    });

    test('reads are cached per account; another account (or none) sees nothing', () async {
      await api().overview();
      expect((await api().cachedOverview())?.value.units, 3);
      expect(await api(scope: '5').cachedOverview(), isNull);
      expect(await api(scope: null).cachedOverview(), isNull);
    });

    test('raise on a unit: the documented body; billing and machine down only when they apply', () async {
      final r = await api().raiseOnUnit(
        UnitRequestDraft(
          equipmentId: '7',
          type: 'repair',
          description: '  Hydraulic leak on the boom  ',
          billing: 'paid',
          machineDown: true,
          preferredDate: DateTime(2026, 11, 25),
          contactName: ' Peter ',
          contactPhone: '',
        ),
      );
      expect(r.valueOrNull?.created, isTrue);
      expect(r.valueOrNull?.request.summary.id, '31');
      expect(body(0), {
        'equipment_id': 7,
        'type': 'repair',
        'description': 'Hydraulic leak on the boom',
        'billing': 'paid',
        'machine_down': true,
        'preferred_date': '2026-11-25',
        'contact_name': 'Peter',
      });

      await api().raiseOnUnit(
        const UnitRequestDraft(
          equipmentId: '7',
          type: 'service',
          description: 'Routine 500 h service',
          machineDown: true,
        ),
      );
      expect(body(1), {'equipment_id': 7, 'type': 'service', 'description': 'Routine 500 h service'});
    });

    test('created: false brings back the request already open', () async {
      adapter = FakeAdapter((_) => (status: 200, body: customerFixture('raise_existing.json')));
      final r = (await api().raiseOnUnit(
        const UnitRequestDraft(equipmentId: '7', type: 'repair', description: 'Leaking again today'),
      )).valueOrNull!;
      expect(r.created, isFalse);
      expect(r.message, startsWith('You already have an open Repair request'));
    });

    test('a business refusal keeps its code, message and field', () async {
      adapter = FakeAdapter(
        (_) => (
          status: 422,
          body: {
            'message': 'Develon DX225 is on an Annual Maintenance Contract. Choose whether to use it.',
            'code': 'billing_choice_required',
            'errors': {
              'billing': ['Develon DX225 is on an Annual Maintenance Contract. Choose whether to use it.'],
            },
            'context': <String, dynamic>{},
          },
        ),
      );
      final f = (await api().raiseOnUnit(
        const UnitRequestDraft(equipmentId: '7', type: 'service', description: 'Routine service'),
      )).failureOrNull!;
      expect(f, isA<ValidationFailure>());
      expect(f.code, 'billing_choice_required');
      expect((f as ValidationFailure).firstErrorFor('billing'), contains('Annual Maintenance Contract'));
    });

    test('order parts by line', () async {
      await api().orderParts(
        const PartsOrderDraft(
          productLine: 'TVS',
          items: [OrderItem(code: 'KB-HOSE-1', name: 'HYDRAULIC HOSE', qty: 2)],
        ),
      );
      expect(body(0), {
        'by_line': true,
        'type': 'spare_parts',
        'product_line': 'TVS',
        'parts': [
          {'code': 'KB-HOSE-1', 'qty': 2},
        ],
      });
    });

    test('parts search: under 2 characters asks nothing', () async {
      expect((await api().partsSearch('TVS', ' h ')).valueOrNull, isEmpty);
      expect(adapter.requests, isEmpty);
      final hits = (await api().partsSearch('TVS', 'hose')).valueOrNull!;
      expect(hits.single.code, 'KB-HOSE-1');
      expect(adapter.requests.single.queryParameters, {'line': 'TVS', 'q': 'hose'});
    });

    test('a message is multipart: body and attachments[]', () async {
      final r = await api().sendMessage(
        '31',
        body: ' Thanks ',
        attachments: [Attachment(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png')],
      );
      expect(r.valueOrNull?.summary.id, '31');
      final form = adapter.requests.single.data as FormData;
      expect(form.fields.single, isA<MapEntry<String, String>>().having((e) => e.value, 'body', 'Thanks'));
      expect(form.files.single.key, 'attachments[]');
      expect(form.files.single.value.filename, 'a.png');
    });

    test('files download with the token only from the API host', () async {
      adapter = FakeAdapter((_) => (status: 200, body: 'PDF'));
      final ok = await api().download('https://api.example.test/api/customer/v1/requests/31/files/55');
      expect(ok.valueOrNull, isNotEmpty);
      expect(adapter.requests.single.headers['Authorization'], 'Bearer cus_abc');

      final refused = await api().download('https://evil.example.com/steal');
      expect(refused.failureOrNull, isA<UnknownFailure>());
      expect(adapter.requests, hasLength(1)); // nothing sent there
    });
  });

  test('customerDioProvider is a separate client from the technician one', () {
    expect(identical(customerDioProvider, dioProvider), isFalse);
  });
}
