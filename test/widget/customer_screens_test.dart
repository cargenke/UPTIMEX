import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/core/theme/app_theme.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_account.dart';
import 'package:uptimex/features/customer/presentation/attachments.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart' show isPortalImage;
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

import '../helpers/fake_jobs_repository.dart' show kTinyPng;
import '../helpers/helpers.dart';

Map<String, dynamic> fx(String name) => loadFixture('customer/$name');

/// A customer already signed in (no restore, no network).
class _SignedInCustomer extends AuthController {
  @override
  AuthState build() => CustomerSignedIn(CustomerAccount.fromJson(fx('me.json')['account'])!);
}

typedef _Reply = ({int status, Object? body});

void main() {
  late Map<String, _Reply Function(RequestOptions)> routes;
  late FakeAdapter adapter;
  late FakeNetworkMonitor network;

  _Reply ok(Object body, [int status = 200]) => (status: status, body: body);

  setUp(() {
    network = FakeNetworkMonitor();
    routes = {
      'GET /me': (_) => ok(fx('me.json')),
      'GET /overview': (_) => ok(fx('overview.json')),
      'GET /requests': (_) => ok(fx('requests_open.json')),
      'GET /equipment': (_) => ok(fx('equipment.json')),
      'GET /equipment/7': (_) => ok(fx('unit.json')),
      'GET /requests/31': (_) => ok(fx('request_detail.json')),
      'POST /requests': (_) => ok(fx('raise_created.json'), 201),
      'POST /requests/31/messages': (_) => ok({'message': 'Message sent.', 'request': fx('request_detail.json')}, 201),
      'GET /requests/parts-search': (_) => ok({
        'data': [
          {'code': 'KB-HOSE-1', 'name': 'HYDRAULIC HOSE'},
        ],
      }),
      'GET /equipment/7/amc': (o) =>
          ok(o.queryParameters['change'] == 1 ? fx('amc_packages.json') : fx('amc_ask.json')),
    };
    adapter = FakeAdapter((o) {
      final handler = routes['${o.method} ${o.path}'];
      return handler == null ? (status: 404, body: {'message': 'Not found'}) : handler(o);
    });
  });

  List<RequestOptions> sent(String method, String path) =>
      adapter.requests.where((r) => r.method == method && r.path == path).toList();

  Object? json(RequestOptions r) => r.data is String ? jsonDecode(r.data as String) : r.data;

  Finder list(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(Scrollable)).first;

  Future<void> settle(WidgetTester tester, [int frames = 10]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<GoRouter> open(WidgetTester tester, String location) async {
    // A tall phone (480 x 1200 dp), so lazy lists build what the tests look at.
    tester.view
      ..physicalSize = const Size(1200, 3000)
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          appConfigProvider.overrideWithValue(testConfig),
          ...offlineOverrides(network: network),
          authControllerProvider.overrideWith(_SignedInCustomer.new),
          customerDioProvider.overrideWith(
            (ref) => createDio(
              config: testConfig,
              baseUrl: testConfig.customerBaseUrl,
              tokenStorage: InMemoryTokenStorage('cus_abc'),
              onUnauthorized: () {},
              adapter: adapter,
            ),
          ),
          attachmentPickerProvider.overrideWithValue(
            (_, _) async => Attachment(bytes: kTinyPng, filename: 'leak.png', mimeType: 'image/png'),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(routerProvider);
            return MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
    await settle(tester, 3);
    router.go(location);
    await settle(tester);
    return router;
  }

  testWidgets('Home: counts, service to rate, open requests, fleet; See all opens Requests', (tester) async {
    await open(tester, AppRoutes.customerHome);
    expect(find.text('Hello, CFAO MOBILITY'), findsOneWidget);
    expect(find.byKey(const Key('home.feedbackDue')), findsOneWidget);
    expect(find.byKey(const Key('request.31')), findsOneWidget);
    expect(find.text('Visit booked'), findsWidgets);
    expect(find.byKey(const Key('home.orderParts')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('fleet.DEVELON')), 200, scrollable: list('customer.home'));
    expect(find.text('2 units'), findsOneWidget);

    await tester.tap(find.text('See all'));
    await settle(tester);
    expect(find.byKey(const Key('requests.open')), findsOneWidget);
    expect(find.byKey(const Key('request.31')), findsOneWidget);
  });

  testWidgets('a unit: its cards open the request form, units and AMC', (tester) async {
    final router = await open(tester, AppRoutes.customerUnit('7'));
    expect(find.text('Develon DX225'), findsWidgets);
    expect(find.text('AMC until 11 Nov 2027'), findsOneWidget);
    for (final (key, path) in [
      ('unit.request.service', AppRoutes.customerRaise('7', 'service')),
      ('unit.request.units', AppRoutes.customerUnitsOn('7')),
      ('unit.request.amc', AppRoutes.customerAmc('7')),
    ]) {
      await tester.scrollUntilVisible(find.byKey(Key(key)), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(Key(key)));
      await settle(tester);
      expect(router.state.uri.path, path);
      router.go(AppRoutes.customerUnit('7'));
      await settle(tester);
    }
  });

  testWidgets('raise on an AMC unit: billing must be chosen; the new request opens', (tester) async {
    final router = await open(tester, AppRoutes.customerRaise('7', 'service'));
    expect(find.text('Service request'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('raise.description')), 'Routine 500 hour service please');
    await tester.ensureVisible(find.byKey(const Key('raise.submit')));
    await tester.tap(find.byKey(const Key('raise.submit')));
    await settle(tester, 2);
    expect(find.byKey(const Key('raise.billingError')), findsOneWidget);
    expect(sent('POST', '/requests'), isEmpty);

    await tester.ensureVisible(find.text('Use my AMC'));
    await tester.tap(find.text('Use my AMC'));
    await settle(tester, 2);
    await tester.ensureVisible(find.byKey(const Key('raise.submit')));
    await tester.tap(find.byKey(const Key('raise.submit')));
    await settle(tester);
    final body = json(sent('POST', '/requests').single)! as Map<String, dynamic>;
    expect((body['equipment_id'], body['type'], body['billing']), (7, 'service', 'amc'));
    expect(body['contact_name'], 'CFAO MOBILITY'); // prefilled from the account
    expect(router.state.uri.path, AppRoutes.customerRequest('31'));
    expect(
      find.text("Request FSJ-202611-0031 sent. You'll see each update here as our team picks it up."),
      findsOneWidget,
    );
  });

  testWidgets('back on a form: leaves at once when empty, asks before throwing typed text away', (tester) async {
    final router = await open(tester, AppRoutes.customerHome);
    unawaited(router.push(AppRoutes.customerRaise('7', 'service')));
    await settle(tester);
    // Nothing typed: back just leaves.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byKey(const Key('raise.body')), findsNothing);

    unawaited(router.push(AppRoutes.customerRaise('7', 'service')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('raise.description')), 'Generator will not start');
    await tester.binding.handlePopRoute();
    await settle(tester, 3);
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await settle(tester, 3);
    expect(find.text('Generator will not start'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester, 3);
    await tester.tap(find.byKey(const Key('discardChanges.confirm')));
    await settle(tester);
    expect(find.byKey(const Key('raise.body')), findsNothing);
  });

  group('Request help', () {
    testWidgets('from Home: pick the unit, choose Repair, then the form; sent on that unit', (tester) async {
      final router = await open(tester, AppRoutes.customerHome);
      await tester.tap(find.byKey(const Key('home.requestHelp')));
      await settle(tester);
      expect(find.text('What do you need help with?'), findsNothing); // no unit yet
      await tester.tap(find.byKey(const Key('raise.pickUnit')));
      await settle(tester);
      expect(find.text('Which unit?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('unitPicker.unit.7')));
      await settle(tester);
      expect(find.byKey(const Key('raise.unit')), findsOneWidget);
      expect(find.byKey(const Key('raise.description')), findsNothing); // no type yet

      await tester.tap(find.byKey(const Key('raise.type.repair')));
      await settle(tester);
      expect(find.byKey(const Key('raise.machineDown')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('raise.description')), 'Hydraulic leak on the boom arm');
      await tester.ensureVisible(find.text('Use my AMC'));
      await tester.tap(find.text('Use my AMC'));
      await settle(tester, 2);
      await tester.ensureVisible(find.byKey(const Key('raise.submit')));
      await tester.tap(find.byKey(const Key('raise.submit')));
      await settle(tester);
      final body = json(sent('POST', '/requests').single)! as Map<String, dynamic>;
      expect((body['equipment_id'], body['type'], body['billing']), (7, 'repair', 'amc'));
      expect(router.state.uri.path, AppRoutes.customerRequest('31'));
    });

    testWidgets('a customer with one unit skips the picker', (tester) async {
      final one = fx('equipment.json');
      one['data'] = [(one['data'] as List).first];
      one['meta'] = {'current_page': 1, 'last_page': 1, 'per_page': 25, 'total': 1};
      routes['GET /equipment'] = (_) => ok(one);
      await open(tester, AppRoutes.customerRequestHelp());
      expect(find.byKey(const Key('raise.pickUnit')), findsNothing);
      expect(find.byKey(const Key('raise.unit')), findsOneWidget);
      expect(find.byKey(const Key('raise.type.service')), findsOneWidget);
    });

    testWidgets('from a unit card: filled in; changing the type keeps what was typed', (tester) async {
      await open(tester, AppRoutes.customerRaise('7', 'service'));
      expect(find.text('Service request'), findsOneWidget);
      expect(find.byKey(const Key('raise.unit')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('raise.description')), 'Engine makes a knocking noise');
      await tester.tap(find.byKey(const Key('raise.type.repair')));
      await settle(tester);
      expect(find.text('Repair request'), findsOneWidget);
      expect(find.text('Engine makes a knocking noise'), findsOneWidget);
    });

    testWidgets('AMC opens its own packages screen, as on the web portal', (tester) async {
      final router = await open(tester, AppRoutes.customerRequestHelp(unit: '7'));
      await tester.tap(find.byKey(const Key('raise.type.amc')));
      await settle(tester);
      expect(router.state.uri.path, AppRoutes.customerAmc('7'));
    });

    testWidgets('the Requests tab has Request help too', (tester) async {
      await open(tester, AppRoutes.customerRequests);
      await tester.tap(find.byKey(const Key('requests.requestHelp')));
      await settle(tester);
      expect(find.byKey(const Key('raise.pickUnit')), findsOneWidget);
    });

    testWidgets('a customer with no equipment goes straight to Order parts', (tester) async {
      final me = fx('me.json')..['parts_by_product_line'] = true;
      routes['GET /me'] = (_) => ok(me);
      final router = await open(tester, AppRoutes.customerRequests);
      await tester.tap(find.byKey(const Key('requests.requestHelp')));
      await settle(tester);
      expect(router.state.uri.path, AppRoutes.customerOrderParts);
    });
  });

  testWidgets('Home counts open their lists; Done opens Closed', (tester) async {
    final router = await open(tester, AppRoutes.customerHome);
    await tester.tap(find.byKey(const Key('home.count.Done in 90 days')));
    await settle(tester);
    expect(router.state.uri.queryParameters['show'], 'closed');
    final tabs = tester.widget<TabBar>(find.byType(TabBar));
    expect(DefaultTabController.of(tester.element(find.byWidget(tabs))).index, 1);

    router.go(AppRoutes.customerHome);
    await settle(tester);
    await tester.tap(find.byKey(const Key('home.count.Breakdowns')));
    await settle(tester);
    expect(router.state.uri.queryParameters['show'], 'open');
  });

  testWidgets('the server asks for billing the unit page did not: the choice appears with its message', (
    tester,
  ) async {
    final unit = fx('unit.json');
    for (final t in unit['request_types'] as List) {
      (t as Map<String, dynamic>)['asks_billing'] = false;
    }
    routes['GET /equipment/7'] = (_) => ok(unit);
    routes['POST /requests'] = (_) => ok({
      'message': 'Develon DX225 is on an Annual Maintenance Contract. Choose whether to use it.',
      'code': 'billing_choice_required',
      'errors': {
        'billing': ['Develon DX225 is on an Annual Maintenance Contract. Choose whether to use it.'],
      },
      'context': <String, dynamic>{},
    }, 422);
    await open(tester, AppRoutes.customerRaise('7', 'repair'));
    expect(find.text('Use my AMC'), findsNothing);
    await tester.enterText(find.byKey(const Key('raise.description')), 'Hydraulic leak on the boom');
    await tester.ensureVisible(find.byKey(const Key('raise.submit')));
    await tester.tap(find.byKey(const Key('raise.submit')));
    await settle(tester);
    expect(find.text('Use my AMC'), findsOneWidget);
    expect(find.textContaining('Choose whether to use it.'), findsOneWidget);
    expect(find.text('Hydraulic leak on the boom'), findsOneWidget); // the form is kept
  });

  testWidgets('request: thread and files; a reply with a photo is sent and the box clears', (tester) async {
    await open(tester, AppRoutes.customerRequest('31'));
    expect(find.text('FSJ-202611-0031'), findsOneWidget);
    expect(find.text('Paid service'), findsOneWidget);
    expect(find.text('Not needed'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('file.55')), 200, scrollable: list('request.body'));
    expect(find.text('Quote.pdf'), findsOneWidget);
    expect(find.text('PDF · 12 KB'), findsOneWidget);
    expect(find.text('Quotation shared · 08:00'), findsOneWidget); // stage and time, no date
    expect(find.text('20 Nov 2026'), findsOneWidget); // day line
    expect(find.text('21 Nov 2026'), findsOneWidget);
    expect(find.text('You'), findsNothing); // no name on your own bubble

    await tester.tap(find.byKey(const Key('attach.menu')));
    await settle(tester, 3);
    await tester.tap(find.text('Choose from gallery'));
    await settle(tester, 3);
    expect(find.text('leak.png'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('reply.text')), 'Photo of the leak');
    await tester.tap(find.byKey(const Key('reply.send')));
    await settle(tester);
    final form = sent('POST', '/requests/31/messages').single.data as FormData;
    expect(form.fields.single.value, 'Photo of the leak');
    expect(form.files.single.value.filename, 'leak.png');
    expect(find.text('leak.png'), findsNothing);
    expect(find.text('Photo of the leak'), findsNothing);
  });

  testWidgets('a closed request has no reply box; offline, sending is off', (tester) async {
    final closed = fx('request_detail.json');
    (closed['actions'] as Map<String, dynamic>)['can_reply'] = false;
    routes['GET /requests/31'] = (_) => ok(closed);
    await open(tester, AppRoutes.customerRequest('31'));
    expect(find.byKey(const Key('request.closed')), findsOneWidget);
    expect(find.byKey(const Key('reply.send')), findsNothing);

    routes['GET /requests/31'] = (_) => ok(fx('request_detail.json'));
    network.set(online: false);
    await tester.pumpWidget(const SizedBox());
    await open(tester, AppRoutes.customerRequest('31'));
    expect(find.byKey(const Key('customer.offline')), findsOneWidget);
    expect(find.text("You're offline. Connect to send this."), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const Key('reply.send'))).onPressed, isNull);
  });

  testWidgets('order parts by line: search, add, quantity, send', (tester) async {
    final router = await open(tester, AppRoutes.customerOrderParts);
    await tester.enterText(find.byKey(const Key('order.search')), 'h');
    await settle(tester, 6);
    expect(sent('GET', '/requests/parts-search'), isEmpty);
    expect(find.text('Type at least 2 characters to search'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('order.search')), 'hose');
    await settle(tester, 6);
    expect(sent('GET', '/requests/parts-search').single.queryParameters, {'line': 'DEVELON', 'q': 'hose'});
    await tester.tap(find.text('Add'));
    await settle(tester, 2);
    final item = find.byKey(const Key('order.item.KB-HOSE-1'));
    await tester.ensureVisible(item);
    await tester.tap(find.descendant(of: item, matching: find.byTooltip('Quantity')).last);
    await settle(tester, 2);

    await tester.ensureVisible(find.byKey(const Key('order.submit')));
    await tester.tap(find.byKey(const Key('order.submit')));
    await settle(tester);
    final body = json(sent('POST', '/requests').single)! as Map<String, dynamic>;
    expect(body['product_line'], 'DEVELON');
    expect(body['parts'], [
      {'code': 'KB-HOSE-1', 'qty': 2},
    ]);
    expect(router.state.uri.path, AppRoutes.customerRequest('31'));
  });

  testWidgets('order parts needs parts or words', (tester) async {
    await open(tester, AppRoutes.customerOrderParts);
    await tester.ensureVisible(find.byKey(const Key('order.submit')));
    await tester.tap(find.byKey(const Key('order.submit')));
    await settle(tester, 2);
    expect(find.text('Add parts, or describe what you need (at least 10 characters)'), findsOneWidget);
    expect(sent('POST', '/requests'), isEmpty);
  });

  group('Step 4', () {
    Map<String, dynamic> withActions(Map<String, bool> actions) {
      final d = fx('request_detail.json');
      (d['actions'] as Map<String, dynamic>).addAll(actions);
      return d;
    }

    testWidgets('AMC: the unit has one, so ask first; then a package replaces it', (tester) async {
      final router = await open(tester, AppRoutes.customerAmc('7'));
      expect(find.byKey(const Key('amc.ask')), findsOneWidget);
      expect(find.text('This unit already has an active AMC (AMC-2026-014, until 11 Nov 2027).'), findsOneWidget);
      await tester.tap(find.byKey(const Key('amc.change')));
      await settle(tester);
      expect(sent('GET', '/equipment/7/amc').last.queryParameters, {'change': 1});
      expect(find.text('Choosing a new AMC to replace the current one.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('amc.submit')));
      await settle(tester, 2);
      expect(find.text('Choose a package or Custom AMC'), findsOneWidget);
      await tester.tap(find.text('Gold'));
      await settle(tester, 2);
      await tester.ensureVisible(find.byKey(const Key('amc.submit')));
      await tester.tap(find.byKey(const Key('amc.submit')));
      await settle(tester);
      final body = json(sent('POST', '/requests').single)! as Map<String, dynamic>;
      expect((body['type'], body['amc_package_id'], body['amc_change']), ('amc', 3, true));
      expect(router.state.uri.path, AppRoutes.customerRequest('31'));
    });

    testWidgets('units on a unit: "another one like this unit" is sent as the default', (tester) async {
      final router = await open(tester, AppRoutes.customerUnitsOn('7'));
      expect(find.byKey(const Key('order.sameAsUnit')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('order.submit')));
      await tester.tap(find.byKey(const Key('order.submit')));
      await settle(tester);
      final body = json(sent('POST', '/requests').single)! as Map<String, dynamic>;
      expect((body['equipment_id'], body['type'], body['product_line']), (7, 'units', 'DEVELON'));
      expect(body['units'], [
        {'code': 'DX225', 'qty': 1, 'default': true},
      ]);
      expect(router.state.uri.path, AppRoutes.customerRequest('31'));
    });

    testWidgets('confirm the quotation with a note; the request redraws from the reply', (tester) async {
      routes['GET /requests/31'] = (_) => ok(withActions({'can_confirm_order': true}));
      routes['POST /requests/31/confirm-order'] = (_) =>
          ok({'message': 'Thank you.', 'request': fx('request_detail.json')});
      await open(tester, AppRoutes.customerRequest('31'));
      await tester.tap(find.text('Confirm order'));
      await settle(tester, 4);
      expect(find.byKey(const Key('action.confirmOrder')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('action.note')), 'Our PO is 4501');
      await tester.tap(find.byKey(const Key('action.send')));
      await settle(tester);
      final form = sent('POST', '/requests/31/confirm-order').single.data as FormData;
      expect(form.fields.single.value, 'Our PO is 4501');
      expect(find.byKey(const Key('action.confirmOrder')), findsNothing);
      expect(find.byKey(const Key('request.confirmOrder')), findsNothing); // can_confirm_order is false now
    });

    testWidgets('accepting a proposal needs the signed copy', (tester) async {
      routes['GET /requests/31'] = (_) => ok(withActions({'can_accept_proposal': true}));
      routes['POST /requests/31/accept-proposal'] = (_) =>
          ok({'message': 'Thank you.', 'request': fx('request_detail.json')});
      await open(tester, AppRoutes.customerRequest('31'));
      await tester.tap(find.text('Send signed proposal'));
      await settle(tester, 4);
      await tester.tap(find.byKey(const Key('action.send')));
      await settle(tester, 2);
      expect(find.text('Attach the signed proposal'), findsOneWidget);
      expect(sent('POST', '/requests/31/accept-proposal'), isEmpty);

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('action.acceptProposal')),
          matching: find.byKey(const Key('attach.menu')),
        ),
      );
      await settle(tester, 3);
      await tester.tap(find.text('Choose a file'));
      await settle(tester, 3);
      await tester.tap(find.byKey(const Key('action.send')));
      await settle(tester);
      final form = sent('POST', '/requests/31/accept-proposal').single.data as FormData;
      expect(form.files.single.value.filename, 'leak.png');
    });

    testWidgets('feedback: rating, branch, topic and phone are needed; then sent once', (tester) async {
      routes['GET /requests/31'] = (_) => ok(withActions({'feedback_due': true}));
      routes['GET /requests/feedback-options'] = (_) => ok(fx('feedback_options.json'));
      routes['POST /requests/31/feedback'] = (_) => ok({'message': 'Thank you for your feedback.'}, 201);
      await open(tester, AppRoutes.customerFeedback('31'));
      expect(find.text('0700 000 000'), findsOneWidget); // default phone
      await tester.ensureVisible(find.byKey(const Key('feedback.submit')));
      await tester.tap(find.byKey(const Key('feedback.submit')));
      await settle(tester, 2);
      expect(find.text('Choose a rating'), findsOneWidget);
      expect(sent('POST', '/requests/31/feedback'), isEmpty);

      await tester.ensureVisible(find.byKey(const Key('feedback.rating.5')));
      await tester.tap(find.byKey(const Key('feedback.rating.5')));
      await tester.tap(find.byKey(const Key('feedback.branch')));
      await settle(tester, 3);
      await tester.tap(find.text('Nairobi HQ').last);
      await settle(tester, 3);
      await tester.tap(find.byKey(const Key('feedback.classification')));
      await settle(tester, 3);
      await tester.tap(find.text('Service visit').last);
      await settle(tester, 3);
      await tester.ensureVisible(find.byKey(const Key('feedback.submit')));
      await tester.tap(find.byKey(const Key('feedback.submit')));
      await settle(tester);
      final body = json(sent('POST', '/requests/31/feedback').single)! as Map<String, dynamic>;
      expect((body['rating'], body['branch_name'], body['classification_id']), (5, 'Nairobi', 2));
    });

    testWidgets('feedback: no topics on the server (hive-test today) shows a notice, not a dead-end form', (
      tester,
    ) async {
      routes['GET /requests/31'] = (_) => ok(withActions({'feedback_due': true}));
      routes['GET /requests/feedback-options'] = (_) =>
          ok(fx('feedback_options.json')..['classifications'] = <dynamic>[]);
      await open(tester, AppRoutes.customerFeedback('31'));
      expect(find.byKey(const Key('feedback.unavailable')), findsOneWidget);
      expect(find.byKey(const Key('feedback.submit')), findsNothing);
    });

    testWidgets('change password: live rules; the server is only asked once they are met', (tester) async {
      routes['PUT /me/password'] = (_) => ok({'message': 'Password changed. Other devices have been signed out.'});
      await open(tester, AppRoutes.customerPassword);
      await tester.enterText(find.byKey(const Key('password.current')), 'OldPassw0rd');
      await tester.enterText(find.byKey(const Key('password.new')), 'short');
      await tester.enterText(find.byKey(const Key('password.confirm')), 'short');
      await tester.tap(find.byKey(const Key('password.save')));
      await settle(tester, 2);
      expect(find.text('The new password needs everything in the list'), findsOneWidget);
      expect(sent('PUT', '/me/password'), isEmpty);

      await tester.enterText(find.byKey(const Key('password.new')), 'NewPassw0rd');
      await tester.enterText(find.byKey(const Key('password.confirm')), 'NewPassw0rd');
      await tester.tap(find.byKey(const Key('password.save')));
      await settle(tester);
      expect(json(sent('PUT', '/me/password').single), {
        'current_password': 'OldPassw0rd',
        'password': 'NewPassw0rd',
        'password_confirmation': 'NewPassw0rd',
      });
    });

    testWidgets('devices: this one is marked', (tester) async {
      routes['GET /me/devices'] = (_) => ok(fx('devices.json'));
      await open(tester, AppRoutes.customerDevices);
      expect(find.byKey(const Key('device.9')), findsOneWidget);
      expect(find.textContaining('This device'), findsOneWidget);
      expect(find.textContaining('Not used yet'), findsOneWidget);
    });
  });

  group('same as the web portal', () {
    test('product-line pictures only from the API host', () {
      const api = 'https://hive-test.cargen.org/api/customer/v1';
      expect(isPortalImage('https://hive-test.cargen.org/img/Doosan1.png', api), isTrue);
      expect(isPortalImage('http://hive-test.cargen.org/img/Doosan1.png', api), isFalse);
      expect(isPortalImage('https://tracker.example.com/p.png', api), isFalse);
      expect(isPortalImage('/img/Doosan1.png', api), isFalse);
      expect(isPortalImage(null, api), isFalse);
    });

    testWidgets('Home: product lines show their picture and hint, else the badge', (tester) async {
      final overview = fx('overview.json');
      final fleet = (overview['fleet'] as List).cast<Map<String, dynamic>>();
      fleet[0]
        ..['image'] = 'https://api.example.test/img/Doosan1.png'
        ..['hint'] = 'Excavators & wheel loaders';
      fleet[1]['image'] = 'https://elsewhere.example.com/x.png';
      routes['GET /overview'] = (_) => ok(overview);
      await open(tester, AppRoutes.customerHome);
      await tester.scrollUntilVisible(
        find.byKey(const Key('fleet._unassigned')),
        200,
        scrollable: list('customer.home'),
      );
      expect(find.byKey(const Key('fleet.DEVELON.image')), findsOneWidget);
      expect(find.text('2 units · Excavators & wheel loaders'), findsOneWidget);
      // Not the API's host: badge only. (In tests the picture can't load either, so DV shows too.)
      expect(find.byKey(const Key('fleet._unassigned.image')), findsNothing);
      expect(find.text('OT'), findsOneWidget);
      expect(find.text('DV'), findsOneWidget);
    });

    testWidgets('a visit closed without the work: notice, no steps; link to the unit', (tester) async {
      routes['GET /requests/31'] = (_) => ok(fx('request_detail.json')..['is_stopped'] = true);
      final router = await open(tester, AppRoutes.customerRequest('31'));
      expect(find.byKey(const Key('request.notice.stopped')), findsOneWidget);
      expect(find.text('Progress'), findsNothing);
      expect(find.text('20 Nov 2026 by You'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('request.unitHistory')));
      await tester.tap(find.byKey(const Key('request.unitHistory')));
      await settle(tester);
      expect(router.state.uri.path, AppRoutes.customerUnit('7'));
    });

    testWidgets('an open visit with no technician says so; a done one shows arrival, completion, comments', (
      tester,
    ) async {
      routes['GET /requests/31'] = (_) => ok(fx('request_detail.json')..['technician'] = null);
      await open(tester, AppRoutes.customerRequest('31'));
      expect(find.text('Not assigned yet'), findsOneWidget);

      routes['GET /requests/32'] = (_) => ok(
        fx('request_detail.json')
          ..['id'] = 32
          ..['arrived_at'] = '26 Nov 2026, 09:40'
          ..['completed_at'] = '26 Nov 2026, 13:05'
          ..['customer_comments'] = 'Good job',
      );
      await open(tester, AppRoutes.customerRequest('32'));
      expect(find.text('26 Nov 2026, 09:40'), findsOneWidget);
      expect(find.text('26 Nov 2026, 13:05'), findsOneWidget);
      expect(find.text('Good job'), findsOneWidget);
    });

    testWidgets('parts on back order, and supplied', (tester) async {
      Map<String, dynamic> parts(Map<String, Object?> flags) => fx('request_detail.json')
        ..['is_parts'] = true
        ..['completed_at'] = '27 Nov 2026'
        ..['milestones'] = <dynamic>[]
        ..['parts'] = {
          'stage': 'quoted',
          'stage_label': 'Quotation sent',
          'steps': [
            {'label': 'Request received', 'done': true, 'at': '20 Nov 2026'},
          ],
          'back_order': false,
          'cancelled': false,
          'closed': false,
          ...flags,
        };
      routes['GET /requests/31'] = (_) => ok(parts({'back_order': true}));
      await open(tester, AppRoutes.customerRequest('31'));
      expect(find.byKey(const Key('request.notice.backOrder')), findsOneWidget);
      expect(find.text('Supplied'), findsOneWidget);
      expect(find.text('Request received'), findsOneWidget);

      routes['GET /requests/33'] = (_) => ok(parts({'cancelled': true})..['id'] = 33);
      await open(tester, AppRoutes.customerRequest('33'));
      expect(find.byKey(const Key('request.notice.cancelled')), findsOneWidget);
      expect(find.text('Request received'), findsNothing);
    });

    testWidgets('unit: maintenance row, and the AMC card offers renewal when covered', (tester) async {
      await open(tester, AppRoutes.customerUnit('7'));
      expect(find.text('Under AMC: AMC-2026-014, until 11 Nov 2027'), findsOneWidget);
      expect(
        find.text('This unit is under an AMC until 11 Nov 2027. Ask about renewal or an upgrade.'),
        findsOneWidget,
      );
    });
  });
}
