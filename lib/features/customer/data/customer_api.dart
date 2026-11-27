import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/network/error_mapper.dart';
import 'package:uptimex/core/state/cached_then_fresh.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';

/// A new request on a unit: service, repair, breakdown or spare parts (POST /requests).
@immutable
class UnitRequestDraft {
  const UnitRequestDraft({
    required this.equipmentId,
    required this.type,
    required this.description,
    this.billing,
    this.machineDown = false,
    this.preferredDate,
    this.contactName,
    this.contactPhone,
  });

  final String equipmentId;
  final String type;
  final String description;

  /// `amc` or `paid`; required when the unit is on an AMC (`asks_billing`).
  final String? billing;

  /// Repair only: makes it urgent.
  final bool machineDown;
  final DateTime? preferredDate;
  final String? contactName;
  final String? contactPhone;
}

/// One part in a by-line order.
@immutable
class OrderItem {
  const OrderItem({required this.code, required this.name, this.qty = 1});

  final String code;
  final String name;
  final int qty;

  OrderItem withQty(int q) => OrderItem(code: code, name: name, qty: q);
}

/// Spare parts by product line, no unit (POST /requests with `by_line=1`).
@immutable
class PartsOrderDraft {
  const PartsOrderDraft({
    required this.productLine,
    this.items = const [],
    this.description = '',
    this.preferredDate,
    this.contactName,
    this.contactPhone,
  });

  final String productLine;
  final List<OrderItem> items;
  final String description;
  final DateTime? preferredDate;
  final String? contactName;
  final String? contactPhone;
}

/// Units ("another machine") on a unit, or by product line (POST /requests, type `units`).
@immutable
class UnitsOrderDraft {
  const UnitsOrderDraft({
    required this.productLine,
    this.equipmentId,
    this.items = const [],
    this.sameAsUnit = false,
    this.defaultCode,
    this.sameQty = 1,
    this.description = '',
    this.preferredDate,
    this.contactName,
    this.contactPhone,
  });

  final String productLine;

  /// Null: by product line, no unit.
  final String? equipmentId;
  final List<OrderItem> items;

  /// "Another one like this unit" (only when no other units are picked).
  final bool sameAsUnit;
  final String? defaultCode;
  final int sameQty;
  final String description;
  final DateTime? preferredDate;
  final String? contactName;
  final String? contactPhone;
}

/// Most units per request, and of one model.
const kMaxOrderUnits = 10;
const kMaxUnitQty = 999;

/// POST /requests/{id}/feedback. Ratings: 1 Very poor … 5 Very good.
@immutable
class FeedbackDraft {
  const FeedbackDraft({
    required this.phone,
    required this.branch,
    required this.classificationId,
    required this.rating,
    this.compliment = false,
    this.complimentText = '',
    this.complaint = false,
    this.complaintText = '',
  });

  final String phone;
  final String branch;
  final String classificationId;
  final int rating;
  final bool compliment;
  final String complimentText;
  final bool complaint;
  final String complaintText;
}

/// A file attached to a message.
@immutable
class Attachment {
  const Attachment({required this.bytes, required this.filename, required this.mimeType});

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}

/// Most parts per by-line order (the server's limit).
const kMaxOrderParts = 30;

/// The customer API (CUSTOMER_API.md). Reads are cached per account so the app can
/// show the last known data offline (read-only: customers have no offline queue).
class CustomerApi {
  CustomerApi(this._dio, {required this.scope, this._cache, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final LocalStore? _cache;
  final DateTime Function() _clock;

  /// The signed-in account id: cache keys are filed under it, so one customer never
  /// sees another's cached data on a shared phone. Null: nothing is cached.
  final String? scope;

  String? _key(String name) => scope == null ? null : 'customer:$scope:$name';

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<T> _get<T>(
    String path,
    String? cacheName,
    T Function(Object? body) parse, {
    Map<String, Object?>? query,
  }) async {
    final res = await _dio.get<dynamic>(path, queryParameters: query);
    final value = parse(res.data);
    final key = cacheName == null ? null : _key(cacheName);
    final cache = _cache;
    if (key != null && cache != null && res.data != null) {
      try {
        await cache.writeCache(key, jsonEncode(res.data), _clock());
      } on Object {
        // Best effort.
      }
    }
    return value;
  }

  Future<CachedCopy<T>?> _recall<T>(String cacheName, T? Function(Object? body) parse) async {
    final key = _key(cacheName);
    final cache = _cache;
    if (key == null || cache == null) return null;
    try {
      final c = await cache.readCache(key);
      if (c == null) return null;
      final v = parse(jsonDecode(c.body));
      return v == null ? null : (value: v, storedAt: c.storedAt);
    } on Object {
      return null;
    }
  }

  static T _required<T>(T? v, String what) =>
      v ?? (throw UnknownFailure(debugMessage: 'Customer API: $what had an unexpected shape'));

  // ---- Reads ----

  Future<Result<CustomerMe>> me() => guard(() => _get('/me', 'me', (b) => _required(CustomerMe.fromJson(b), '/me')));
  Future<CachedCopy<CustomerMe>?> cachedMe() => _recall('me', CustomerMe.fromJson);

  Future<Result<CustomerOverview>> overview() => guard(() => _get('/overview', 'overview', CustomerOverview.fromJson));
  Future<CachedCopy<CustomerOverview>?> cachedOverview() => _recall('overview', CustomerOverview.fromJson);

  /// GET /equipment. Only the unfiltered first page is cached.
  Future<Result<EquipmentPage>> equipment({String? line, String? query, int page = 1}) {
    final q = query?.trim() ?? '';
    final plain = (line == null || line.isEmpty) && q.isEmpty && page == 1;
    return guard(
      () => _get(
        '/equipment',
        plain ? 'equipment' : null,
        EquipmentPage.fromJson,
        query: {
          if (line != null && line.isNotEmpty) 'line': line,
          if (q.isNotEmpty) 'q': q,
          if (page > 1) 'page': page,
        },
      ),
    );
  }

  Future<CachedCopy<EquipmentPage>?> cachedEquipment() => _recall('equipment', EquipmentPage.fromJson);

  Future<Result<EquipmentDetail>> unit(String id) => guard(
    () => _get(
      '/equipment/${Uri.encodeComponent(id)}',
      'unit:$id',
      (b) => _required(EquipmentDetail.fromJson(b), 'unit'),
    ),
  );
  Future<CachedCopy<EquipmentDetail>?> cachedUnit(String id) => _recall('unit:$id', EquipmentDetail.fromJson);

  /// GET /requests?show=open|closed. Only first pages are cached.
  Future<Result<RequestsPage>> requests({required bool open, int page = 1}) => guard(
    () => _get(
      '/requests',
      page == 1 ? 'requests:${open ? 'open' : 'closed'}' : null,
      RequestsPage.fromJson,
      query: {'show': open ? 'open' : 'closed', if (page > 1) 'page': page},
    ),
  );
  Future<CachedCopy<RequestsPage>?> cachedRequests({required bool open}) =>
      _recall('requests:${open ? 'open' : 'closed'}', RequestsPage.fromJson);

  Future<Result<RequestDetail>> request(String id) => guard(
    () => _get(
      '/requests/${Uri.encodeComponent(id)}',
      'request:$id',
      (b) => _required(RequestDetail.fromJson(b), 'request'),
    ),
  );
  Future<CachedCopy<RequestDetail>?> cachedRequest(String id) => _recall('request:$id', RequestDetail.fromJson);

  /// GET /requests/parts-search: up to 15 `{code, name}` (no prices or stock). [line]
  /// must be one of `me.order_lines`, exactly; fewer than 2 characters returns nothing.
  Future<Result<List<PartHit>>> partsSearch(String line, String query) =>
      _search('/requests/parts-search', line, query);

  // ---- Writes (online only) ----

  /// POST /requests on a unit. 201: created; 200 with `created: false`: one of this
  /// kind is already open for the unit, and that one comes back instead.
  /// Business refusals are 422 with a `code` (see CUSTOMER_API.md).
  Future<Result<RaiseResult>> raiseOnUnit(UnitRequestDraft d) => _raise({
    'equipment_id': int.tryParse(d.equipmentId) ?? d.equipmentId,
    'type': d.type,
    'description': d.description.trim(),
    'billing': ?d.billing,
    if (d.type == 'repair' && d.machineDown) 'machine_down': true,
    if (d.preferredDate case final p?) 'preferred_date': _ymd(p),
    if (d.contactName?.trim() case final n? when n.isNotEmpty) 'contact_name': n,
    if (d.contactPhone?.trim() case final p? when p.isNotEmpty) 'contact_phone': p,
  });

  /// POST /requests by product line: spare parts with no unit (`by_line=1`).
  Future<Result<RaiseResult>> orderParts(PartsOrderDraft d) => _raise({
    'by_line': true,
    'type': 'spare_parts',
    'product_line': d.productLine,
    if (d.items.isNotEmpty)
      'parts': [
        for (final i in d.items) {'code': i.code, 'qty': i.qty},
      ],
    if (d.description.trim().isNotEmpty) 'description': d.description.trim(),
    if (d.preferredDate case final p?) 'preferred_date': _ymd(p),
    if (d.contactName?.trim() case final n? when n.isNotEmpty) 'contact_name': n,
    if (d.contactPhone?.trim() case final p? when p.isNotEmpty) 'contact_phone': p,
  });

  Future<Result<RaiseResult>> _raise(Map<String, Object?> body) => guard(() async {
    final res = await _dio.post<dynamic>('/requests', data: body);
    final m = asMap(res.data);
    final request = _required(RequestDetail.fromJson(m?['request']), 'POST /requests');
    return RaiseResult(created: asBool(m?['created']) ?? true, request: request, message: asString(m?['message']));
  });

  /// POST /requests/{id}/messages (multipart): `body` and/or `attachments[]`.
  /// Returns the request as it is now. Closed requests refuse (422 `request_closed`).
  Future<Result<RequestDetail>> sendMessage(String id, {String? body, List<Attachment> attachments = const []}) =>
      guard(() async {
        final form = FormData();
        final text = body?.trim() ?? '';
        if (text.isNotEmpty) form.fields.add(MapEntry('body', text));
        for (final a in attachments) {
          form.files.add(
            MapEntry(
              'attachments[]',
              MultipartFile.fromBytes(a.bytes, filename: a.filename, contentType: DioMediaType.parse(a.mimeType)),
            ),
          );
        }
        final res = await _dio.post<dynamic>(
          '/requests/${Uri.encodeComponent(id)}/messages',
          data: form,
          options: Options(sendTimeout: const Duration(minutes: 3)),
        );
        return _required(RequestDetail.fromJson(asMap(res.data)?['request']), 'POST messages');
      });

  // ---- Step 4: AMC, units, quotations, proposals, feedback, account ----

  /// GET /equipment/{id}/amc. [change]: the customer agreed to replace the unit's
  /// current AMC, so list packages instead of asking.
  Future<Result<AmcOptions>> amcOptions(String unitId, {bool change = false}) => guard(() async {
    final res = await _dio.get<dynamic>(
      '/equipment/${Uri.encodeComponent(unitId)}/amc',
      queryParameters: {if (change) 'change': 1},
    );
    return AmcOptions.fromJson(res.data);
  });

  /// POST /requests, type `amc`: from a package, or custom (with a description).
  Future<Result<RaiseResult>> raiseAmc(
    String unitId, {
    String? packageId,
    String? description,
    bool change = false,
    String? contactName,
    String? contactPhone,
  }) => _raise({
    'equipment_id': int.tryParse(unitId) ?? unitId,
    'type': 'amc',
    if (packageId != null) 'amc_package_id': int.tryParse(packageId) ?? packageId,
    if (description?.trim() case final d? when d.isNotEmpty) 'description': d,
    if (change) 'amc_change': true,
    if (contactName?.trim() case final n? when n.isNotEmpty) 'contact_name': n,
    if (contactPhone?.trim() case final p? when p.isNotEmpty) 'contact_phone': p,
  });

  /// GET /requests/units-search (same shape as parts). [line] must match exactly.
  Future<Result<List<PartHit>>> unitsSearch(String line, String query) =>
      _search('/requests/units-search', line, query);

  Future<Result<List<PartHit>>> _search(String path, String line, String query) {
    if (query.trim().length < 2) return Future.value(const Ok([]));
    return guard(() async {
      final res = await _dio.get<dynamic>(path, queryParameters: {'line': line, 'q': query.trim()});
      return [
        for (final m in asMapList(asMap(res.data)?['data']))
          if (asString(m['code']) case final code?) PartHit(code: code, name: asString(m['name']) ?? code),
      ];
    });
  }

  /// POST /requests, type `units`: on a unit, or by product line (no unit).
  Future<Result<RaiseResult>> orderUnits(UnitsOrderDraft d) {
    final onUnit = d.equipmentId != null;
    final picked = [
      for (final i in d.items) {'code': i.code, 'qty': i.qty},
    ];
    return _raise({
      if (onUnit) 'equipment_id': int.tryParse(d.equipmentId!) ?? d.equipmentId else 'by_line': true,
      'type': 'units',
      'product_line': d.productLine,
      if (picked.isNotEmpty)
        'units': picked
      else if (onUnit && d.sameAsUnit && d.defaultCode != null)
        'units': [
          {'code': d.defaultCode, 'qty': d.sameQty, 'default': true},
        ]
      else if (onUnit && d.sameAsUnit) ...{
        'same_unit': true,
        'same_unit_qty': d.sameQty,
      },
      if (d.description.trim().isNotEmpty) 'description': d.description.trim(),
      if (d.preferredDate case final p?) 'preferred_date': _ymd(p),
      if (d.contactName?.trim() case final n? when n.isNotEmpty) 'contact_name': n,
      if (d.contactPhone?.trim() case final p? when p.isNotEmpty) 'contact_phone': p,
    });
  }

  /// POST /requests/{id}/confirm-order (multipart): optional `note` and files (e.g. the LPO).
  Future<Result<RequestDetail>> confirmOrder(String id, {String? note, List<Attachment> attachments = const []}) =>
      _multipartRequest('/requests/${Uri.encodeComponent(id)}/confirm-order', note, attachments);

  /// POST /requests/{id}/accept-proposal (multipart): the signed proposal is required.
  Future<Result<RequestDetail>> acceptProposal(String id, {required List<Attachment> attachments, String? note}) =>
      _multipartRequest('/requests/${Uri.encodeComponent(id)}/accept-proposal', note, attachments);

  Future<Result<RequestDetail>> _multipartRequest(String path, String? note, List<Attachment> attachments) =>
      guard(() async {
        final form = FormData();
        final text = note?.trim() ?? '';
        if (text.isNotEmpty) form.fields.add(MapEntry('note', text));
        for (final a in attachments) {
          form.files.add(
            MapEntry(
              'attachments[]',
              MultipartFile.fromBytes(a.bytes, filename: a.filename, contentType: DioMediaType.parse(a.mimeType)),
            ),
          );
        }
        final res = await _dio.post<dynamic>(
          path,
          data: form,
          options: Options(sendTimeout: const Duration(minutes: 3)),
        );
        return _required(RequestDetail.fromJson(asMap(res.data)?['request']), path);
      });

  /// GET /requests/feedback-options.
  Future<Result<FeedbackOptions>> feedbackOptions() => guard(() async {
    final res = await _dio.get<dynamic>('/requests/feedback-options');
    return FeedbackOptions.fromJson(res.data);
  });

  /// POST /requests/{id}/feedback (once). Returns the server's thank-you sentence;
  /// the request must be re-fetched to show `feedback_given`.
  Future<Result<String?>> giveFeedback(String id, FeedbackDraft d) => guard(() async {
    final res = await _dio.post<dynamic>(
      '/requests/${Uri.encodeComponent(id)}/feedback',
      data: {
        'phone_number': d.phone.trim(),
        'branch_name': d.branch,
        'classification_id': int.tryParse(d.classificationId) ?? d.classificationId,
        'rating': d.rating,
        'compliment': d.compliment,
        if (d.compliment && d.complimentText.trim().isNotEmpty) 'compliment_description': d.complimentText.trim(),
        'complaint': d.complaint,
        if (d.complaint && d.complaintText.trim().isNotEmpty) 'complaint_description': d.complaintText.trim(),
      },
    );
    return asString(asMap(res.data)?['message']);
  });

  /// PUT /me/password. Other devices are signed out; this one stays in.
  Future<Result<String?>> changePassword({
    required String current,
    required String password,
    required String confirmation,
  }) => guard(() async {
    final res = await _dio.put<dynamic>(
      '/me/password',
      data: {'current_password': current, 'password': password, 'password_confirmation': confirmation},
    );
    return asString(asMap(res.data)?['message']);
  });

  /// GET /me/devices, newest first. (There is no endpoint to sign out one device.)
  Future<Result<List<CustomerDevice>>> devices() => guard(() async {
    final res = await _dio.get<dynamic>('/me/devices');
    return asMapList(asMap(res.data)?['data']).map(CustomerDevice.fromJson).nonNulls.toList();
  });

  /// Downloads a conversation file with the bearer token (the `url` is protected).
  /// Only URLs on the customer API's own host are fetched, so the token can't leak
  /// to another server.
  Future<Result<Uint8List>> download(String url) => guard(() async {
    final target = Uri.tryParse(url);
    final api = Uri.parse(_dio.options.baseUrl);
    if (target == null || !target.hasScheme || target.host != api.host || target.scheme != api.scheme) {
      throw UnknownFailure(debugMessage: 'Refused to download from another host: $url');
    }
    final res = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes, headers: {'Accept': '*/*'}),
    );
    final data = res.data;
    if (data == null) throw const UnknownFailure(debugMessage: 'Empty file');
    return data is Uint8List ? data : Uint8List.fromList(data);
  });
}

final customerApiProvider = Provider<CustomerApi>((ref) {
  final auth = ref.watch(authControllerProvider);
  final scope = auth is CustomerSignedIn && auth.account.id.isNotEmpty ? auth.account.id : null;
  return CustomerApi(
    ref.watch(customerDioProvider),
    scope: scope,
    cache: ref.watch(localStoreProvider),
    clock: ref.watch(clockProvider),
  );
});
