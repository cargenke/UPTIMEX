import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/dto/catalogue_dto.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/dto/job_dto.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';

/// Job endpoints: reads, lifecycle writes (start, pause, resume), parts, photos and signature.
///
/// Every successful read is also stored (raw JSON) in [LocalStore], and the
/// `cachedX` methods parse it back, so the app can show the last known data offline.
class JobsApi {
  JobsApi(this._dio, {this._cache, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final LocalStore? _cache;
  final DateTime Function() _clock;

  static String summaryKey() => 'summary';
  static String jobsKey(JobFilter f, int page) => 'jobs:${f.name}:$page';
  static String jobKey(String id) => 'job:$id';
  static String catalogueKey(String jobId, String q) => 'catalogue:$jobId:${q.trim().toLowerCase()}';

  Future<void> _remember(String key, Object? body) async {
    final cache = _cache;
    if (cache == null || body == null) return;
    try {
      await cache.writeCache(key, jsonEncode(body), _clock());
    } on Object {
      // The cache is best effort: a failed write never fails the request.
    }
  }

  /// Parses a cached body; null if absent or unreadable.
  Future<({T value, DateTime storedAt})?> _recall<T>(String key, T? Function(Object? body) parse) async {
    final cache = _cache;
    if (cache == null) return null;
    try {
      final c = await cache.readCache(key);
      if (c == null) return null;
      final v = parse(jsonDecode(c.body));
      return v == null ? null : (value: v, storedAt: c.storedAt);
    } on Object {
      return null;
    }
  }

  Future<SummaryDto> summary() async {
    final res = await _dio.get<dynamic>('/summary');
    await _remember(summaryKey(), res.data);
    return SummaryDto.fromBody(res.data);
  }

  Future<({SummaryDto value, DateTime storedAt})?> cachedSummary() => _recall(summaryKey(), SummaryDto.fromBody);

  Future<Paged<Job>> jobs(JobFilter filter, {int page = 1}) async {
    final res = await _dio.get<dynamic>(
      '/jobs',
      queryParameters: {'filter': filter.apiValue, if (page > 1) 'page': page},
    );
    await _remember(jobsKey(filter, page), res.data);
    return JobDto.pageFromBody(res.data);
  }

  Future<({Paged<Job> value, DateTime storedAt})?> cachedJobs(JobFilter filter) =>
      _recall(jobsKey(filter, 1), JobDto.pageFromBody);

  Future<JobDetailDto> job(String id) async {
    final res = await _dio.get<dynamic>('/jobs/${Uri.encodeComponent(id)}');
    final dto = JobDetailDto.fromBody(res.data);
    if (dto == null || dto.job.id.isEmpty) {
      throw const UnknownFailure(
        debugMessage: 'Job detail response had no job',
      );
    }
    await _remember(jobKey(id), res.data);
    return dto;
  }

  Future<({JobDetailDto value, DateTime storedAt})?> cachedJob(String id) => _recall(jobKey(id), (body) {
    final dto = JobDetailDto.fromBody(body);
    return dto == null || dto.job.id.isEmpty ? null : dto;
  });

  /// POST /jobs/{id}/start. Wrong state -> 409 `{message: "Can't start the job: ..."}` (confirmed).
  /// The success body is not used: the app re-fetches the job after every action.
  Future<void> start(String id) => _post(id, 'start');

  /// POST /jobs/{id}/pause `{reason}`. Missing reason -> 422 `errors.reason` (confirmed).
  Future<void> pause(String id, String reason) => _post(id, 'pause', {'reason': reason});

  /// POST /jobs/{id}/resume. Wrong state -> 409 (confirmed).
  Future<void> resume(String id) => _post(id, 'resume');

  // Not retried by RetryInterceptor (GET/HEAD only): these writes aren't idempotent.
  // The API takes no occurred_at or client request id (Nov 2026): a replayed Start
  // records the server's time. Asked of the backend (MASTER_PROMPT_v6, BACKEND ASKS).
  Future<void> _post(
    String id,
    String action, [
    Map<String, Object?> body = const {},
  ]) async {
    await _dio.post<dynamic>('${_job(id)}/$action', data: body);
  }

  // ---- Parts ----

  /// GET /jobs/{id}/parts/catalogue?q=. Confirmed; `q` is required (empty -> 422).
  Future<CatalogueResult> catalogue(String id, String query) async {
    final res = await _dio.get<dynamic>('${_job(id)}/parts/catalogue', queryParameters: {'q': query});
    await _remember(catalogueKey(id, query), res.data);
    return CatalogueResult.fromBody(res.data);
  }

  Future<({CatalogueResult value, DateTime storedAt})?> cachedCatalogue(String id, String query) =>
      _recall(catalogueKey(id, query), CatalogueResult.fromBody);

  /// POST /jobs/{id}/parts `{product_id, quantity}`. Catalogue ids are numeric, so they're sent as numbers.
  Future<void> addPart(String id, {required String productId, required int quantity}) async {
    await _dio.post<dynamic>(
      '${_job(id)}/parts',
      data: {'product_id': int.tryParse(productId) ?? productId, 'quantity': quantity},
    );
  }

  /// DELETE /jobs/{id}/parts/{part_id}.
  Future<void> removePart(String id, String partId) async {
    await _dio.delete<dynamic>('${_job(id)}/parts/${Uri.encodeComponent(partId)}');
  }

  // ---- Photos and signature ----

  /// POST /jobs/{id}/photos, multipart: `photos[]` files plus one `caption` for the batch.
  Future<void> addPhotos(
    String id,
    List<PhotoUpload> photos, {
    String? caption,
    void Function(int sent, int total)? onProgress,
  }) async {
    final form = FormData();
    for (final p in photos) {
      form.files.add(
        MapEntry(
          'photos[]',
          MultipartFile.fromBytes(p.bytes, filename: p.filename, contentType: DioMediaType.parse(p.mimeType)),
        ),
      );
    }
    final c = caption?.trim();
    if (c != null && c.isNotEmpty) form.fields.add(MapEntry('caption', c));
    await _dio.post<dynamic>(
      '${_job(id)}/photos',
      data: form,
      onSendProgress: onProgress,
      // Several photos on a weak signal take longer than a normal request.
      options: Options(sendTimeout: const Duration(minutes: 3)),
    );
  }

  /// GET /jobs/{id}/photos/{photo_id}: the protected image bytes.
  Future<Uint8List> photo(String id, String photoId) => _bytes('${_job(id)}/photos/${Uri.encodeComponent(photoId)}');

  /// GET /jobs/{id}/signature: the customer's signature image (404 until signed).
  Future<Uint8List> signature(String id) => _bytes('${_job(id)}/signature');

  /// GET /jobs/{id}/technician-signature: the technician's signature image (404 until signed).
  Future<Uint8List> technicianSignature(String id) => _bytes('${_job(id)}/technician-signature');

  Future<Uint8List> _bytes(String path) async {
    final res = await _dio.get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes, headers: {'Accept': kAcceptImage}),
    );
    final data = res.data;
    if (data == null || data.isEmpty) throw const UnknownFailure(debugMessage: 'Empty image response');
    return data is Uint8List ? data : Uint8List.fromList(data);
  }

  // ---- Report and completion ----

  /// PUT /jobs/{id}/report: draft save, no completion (in progress or paused).
  /// Accepts every report key, including customer_comments, technician_recommendation,
  /// sub_job_id (one of `report.sub_job_options`) and work_location (max 255); a bad
  /// sub job, an over-long location or an unknown answer id is 422.
  /// The whole draft is sent: it starts from the server's report, so unchanged keys
  /// carry the saved value and nothing is wiped by accident.
  Future<void> saveReport(String id, ReportDraft d) async {
    await _dio.put<dynamic>('${_job(id)}/report', data: reportBody(d, includeEmpty: true));
  }

  /// The report keys shared by PUT /report and POST /complete.
  /// [includeEmpty] sends blank text as null (clears it); otherwise blank keys are left out.
  @visibleForTesting
  static Map<String, Object?> reportBody(ReportDraft d, {required bool includeEmpty}) {
    String? text(String s) => s.trim().isEmpty ? null : s.trim();
    final subJob = d.subJobId;
    final body = <String, Object?>{
      'technician_notes': text(d.technicianNotes),
      'technician_recommendation': text(d.technicianRecommendation),
      'customer_comments': text(d.customerComments),
      'travel_minutes': d.travelMinutes,
      'work_minutes': d.workMinutes,
      'break_minutes': d.breakMinutes,
      'answers': d.answers,
      // Sub job ids are numeric on the server (`integer` rule).
      'sub_job_id': subJob == null ? null : int.tryParse(subJob) ?? subJob,
      'work_location': text(d.workLocation),
      'work_latitude': d.workLatitude,
      'work_longitude': d.workLongitude,
    };
    if (!includeEmpty) body.removeWhere((_, v) => v == null);
    return body;
  }

  /// POST /jobs/{id}/complete, as JSON. All or nothing: on 422 nothing is saved.
  ///
  /// Parts and photos are NOT sent: they were saved through /parts and /photos as
  /// they were added, and the server ADDS what /complete carries to what is already
  /// there (TECHNICIAN_API.md), so sending them again would duplicate them.
  /// With no files to send, JSON is used rather than multipart.
  /// Required by the server: work_location, sub_job_id when the job type has sub
  /// jobs, and the customer signature when `actions.signature_required` (unless saved).
  Future<void> complete(
    String id,
    ReportDraft d, {
    String? signatureDataUri,
    String? technicianSignatureDataUri,
  }) async {
    final body = <String, Object?>{
      ...reportBody(d, includeEmpty: false),
      'signature': signatureDataUri,
      'technician_signature': technicianSignatureDataUri,
    }..removeWhere((_, v) => v == null);
    await _dio.post<dynamic>(
      '${_job(id)}/complete',
      data: body,
      // A signature image on a weak signal.
      options: Options(sendTimeout: const Duration(minutes: 2)),
    );
  }

  String _job(String id) => '/jobs/${Uri.encodeComponent(id)}';
}

final jobsApiProvider = Provider<JobsApi>(
  (ref) => JobsApi(ref.watch(dioProvider), cache: ref.watch(localStoreProvider), clock: ref.watch(clockProvider)),
);
