import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/account_screens.dart';
import 'package:uptimex/features/customer/presentation/attachments.dart';
import 'package:uptimex/l10n/app_localizations.dart';

import '../helpers/fake_jobs_repository.dart' show kTinyPng;
import '../helpers/helpers.dart';

Map<String, dynamic> fx(String name) => loadFixture('customer/$name');

void main() {
  late FakeAdapter adapter;

  CustomerApi api() => CustomerApi(
    createDio(
      config: testConfig,
      baseUrl: testConfig.customerBaseUrl,
      tokenStorage: InMemoryTokenStorage('cus_abc'),
      onUnauthorized: () {},
      adapter: adapter,
    ),
    scope: '4',
  );

  Object? body(int i) {
    final d = adapter.requests[i].data;
    return d is String ? jsonDecode(d) : d;
  }

  setUp(() {
    adapter = FakeAdapter(
      (o) => switch (o.path) {
        '/equipment/7/amc' => (
          status: 200,
          body: o.queryParameters['change'] == 1 ? fx('amc_packages.json') : fx('amc_ask.json'),
        ),
        '/requests' => (status: 201, body: fx('raise_created.json')),
        '/requests/feedback-options' => (status: 200, body: fx('feedback_options.json')),
        '/requests/31/feedback' => (status: 201, body: {'message': 'Thank you for your feedback.'}),
        '/me/devices' => (status: 200, body: fx('devices.json')),
        '/me/password' => (status: 200, body: {'message': 'Password changed. Other devices have been signed out.'}),
        _ => (
          status: 200,
          body: {'message': 'ok', 'request': fx('request_detail.json')},
        ),
      },
    );
  });

  group('parsing', () {
    test('AMC options: ask first, then packages', () {
      final ask = AmcOptions.fromJson(fx('amc_ask.json'));
      expect((ask.askChange, ask.packages.length, ask.currentLabel), (true, 0, 'AMC-2026-014'));
      expect(ask.currentEnd, DateTime(2027, 11, 11));
      final list = AmcOptions.fromJson(fx('amc_packages.json'));
      expect((list.changing, list.packages.length), (true, 2));
      expect(list.packages.first.inclusions, ['Labour', 'Filters']);
      expect(list.packages.last.price, 'Price on quotation');
    });

    test('feedback options and devices', () {
      final f = FeedbackOptions.fromJson(fx('feedback_options.json'));
      expect(f.branches.map((b) => (b.value, b.label)), [('Nairobi', 'Nairobi HQ'), ('Mombasa', 'Mombasa')]);
      expect(f.classifications.single.value, '2');
      expect(f.defaultPhone, '0700 000 000');
      final d = [for (final m in fx('devices.json')['data'] as List) CustomerDevice.fromJson(m)!];
      expect(d.map((x) => (x.id, x.thisDevice, x.lastUsedAt == null)), [('9', true, false), ('5', false, true)]);
    });

    test('unit: units_default; request: AMC block', () {
      final unit = EquipmentDetail.fromJson(fx('unit.json'))!;
      expect((unit.unitsAvailable, unit.unitsDefaultCode), (true, 'DX225'));
      final detail = fx('request_detail.json')
        ..['amc'] = {
          'stage': 'signed',
          'steps': [
            {'label': 'Request received', 'done': true, 'at': '1 Nov 2026, 10:00', 'skipped': false},
          ],
          'stopped': false,
          'stopped_label': 'Contract signed',
          'closed': true,
          'awaiting_acceptance': false,
          'salesperson': 'Anne',
          'contract': {
            'number': 'AMC-2026-020',
            'name': 'Gold',
            'from': '20 Nov 2026',
            'to': '19 Nov 2027',
            'coverage': ['Labour'],
          },
        }
        ..['amc_package'] = (fx('amc_packages.json')['packages'] as List).first
        ..['milestones'] = <dynamic>[];
      final d = RequestDetail.fromJson(detail)!;
      expect(
        (d.amcStage, d.amcSalesperson, d.amcContract?.number, d.amcPackage?.name),
        (
          'signed',
          'Anne',
          'AMC-2026-020',
          'Gold',
        ),
      );
      expect(d.steps.single.label, 'Request received');
    });
  });

  group('requests', () {
    test('AMC from a package, replacing the current one', () async {
      expect((await api().amcOptions('7')).valueOrNull?.askChange, isTrue);
      expect((await api().amcOptions('7', change: true)).valueOrNull?.packages, hasLength(2));
      expect(adapter.requests.last.queryParameters, {'change': 1});
      await api().raiseAmc('7', packageId: '3', change: true);
      expect(body(2), {'equipment_id': 7, 'type': 'amc', 'amc_package_id': 3, 'amc_change': true});
      await api().raiseAmc('7', description: 'We run two shifts a day');
      expect(body(3), {'equipment_id': 7, 'type': 'amc', 'description': 'We run two shifts a day'});
    });

    test('units: like this unit (code or same_unit), picked models, by line', () async {
      await api().orderUnits(
        const UnitsOrderDraft(
          productLine: 'DEVELON',
          equipmentId: '7',
          sameAsUnit: true,
          defaultCode: 'DX225',
          sameQty: 2,
        ),
      );
      expect(body(0), {
        'equipment_id': 7,
        'type': 'units',
        'product_line': 'DEVELON',
        'units': [
          {'code': 'DX225', 'qty': 2, 'default': true},
        ],
      });
      await api().orderUnits(const UnitsOrderDraft(productLine: 'DEVELON', equipmentId: '7', sameAsUnit: true));
      expect(body(1), {
        'equipment_id': 7,
        'type': 'units',
        'product_line': 'DEVELON',
        'same_unit': true,
        'same_unit_qty': 1,
      });
      await api().orderUnits(
        const UnitsOrderDraft(
          productLine: 'DEVELON',
          equipmentId: '7',
          sameAsUnit: true,
          defaultCode: 'DX225',
          items: [OrderItem(code: 'DX300', name: 'DX300', qty: 3)],
        ),
      );
      expect((body(2)! as Map)['units'], [
        {'code': 'DX300', 'qty': 3},
      ]);
      await api().orderUnits(
        const UnitsOrderDraft(
          productLine: 'TVS',
          items: [OrderItem(code: 'APACHE', name: 'Apache')],
        ),
      );
      expect(body(3), {
        'by_line': true,
        'type': 'units',
        'product_line': 'TVS',
        'units': [
          {'code': 'APACHE', 'qty': 1},
        ],
      });
    });

    test('confirm order and accept proposal are multipart with note and attachments[]', () async {
      final file = Attachment(bytes: kTinyPng, filename: 'LPO.png', mimeType: 'image/png');
      expect((await api().confirmOrder('31', note: ' PO 4501 ', attachments: [file])).valueOrNull?.summary.id, '31');
      var form = adapter.requests.last.data as FormData;
      expect(adapter.requests.last.path, '/requests/31/confirm-order');
      expect(form.fields.single.value, 'PO 4501');
      expect(form.files.single.key, 'attachments[]');

      await api().acceptProposal('31', attachments: [file]);
      form = adapter.requests.last.data as FormData;
      expect(adapter.requests.last.path, '/requests/31/accept-proposal');
      expect(form.fields, isEmpty);
      expect(form.files, hasLength(1));
    });

    test('feedback: descriptions only with their flag', () async {
      final r = await api().giveFeedback(
        '31',
        const FeedbackDraft(
          phone: ' 0700 000 000 ',
          branch: 'Nairobi',
          classificationId: '2',
          rating: 5,
          compliment: true,
          complimentText: 'Quick and professional',
          complaintText: 'ignored: no complaint',
        ),
      );
      expect(r.valueOrNull, 'Thank you for your feedback.');
      expect(body(0), {
        'phone_number': '0700 000 000',
        'branch_name': 'Nairobi',
        'classification_id': 2,
        'rating': 5,
        'compliment': true,
        'compliment_description': 'Quick and professional',
        'complaint': false,
      });
    });

    test('change password and devices', () async {
      await api().changePassword(current: 'Old', password: 'NewPassw0rd', confirmation: 'NewPassw0rd');
      expect(adapter.requests.single.method, 'PUT');
      expect(body(0), {'current_password': 'Old', 'password': 'NewPassw0rd', 'password_confirmation': 'NewPassw0rd'});
      expect((await api().devices()).valueOrNull, hasLength(2));
    });
  });

  test('password rules match the server', () {
    expect(const PasswordRules('NewPassw0rd', 'Old').allMet, isTrue);
    expect(const PasswordRules('newpassw0rd', 'Old').upper, isFalse);
    expect(const PasswordRules('NewPassword', 'Old').number, isFalse);
    expect(const PasswordRules('Short1A', 'Old').length, isFalse);
    expect(const PasswordRules('NewPassw0rd', 'NewPassw0rd').different, isFalse);
  });

  test('attachment checks: count, size, type', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    const limits = FilesAllowed(extensions: ['pdf', 'png'], maxFiles: 1, maxKb: 1);
    final png = Attachment(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png');
    expect(attachmentProblem(l10n, png, const [], limits), isNull);
    expect(attachmentProblem(l10n, png, [png], limits), 'Attach 1 files at most');
    final exe = Attachment(bytes: kTinyPng, filename: 'a.exe', mimeType: 'application/octet-stream');
    expect(attachmentProblem(l10n, exe, const [], limits), contains('PDF, PNG'));
  });
}
