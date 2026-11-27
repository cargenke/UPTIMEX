import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/error_mapper.dart';
import 'package:uptimex/data/api/jobs_api.dart';
import 'package:uptimex/data/dto/job_media_parsers.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';

/// Online only for now. Phase 6 puts the drift cache in front of this
/// (stale-while-revalidate).
class JobsRepositoryImpl implements JobsRepository {
  JobsRepositoryImpl(this._api);
  final JobsApi _api;

  @override
  Future<Cached<DaySummary>?> cachedSummary() async {
    final c = await _api.cachedSummary();
    return c == null ? null : (value: c.value.toEntity(), storedAt: c.storedAt);
  }

  @override
  Future<Cached<Paged<Job>>?> cachedJobs(JobFilter filter) => _api.cachedJobs(filter);

  @override
  Future<Cached<JobDetail>?> cachedJob(String id) async {
    final c = await _api.cachedJob(id);
    return c == null ? null : (value: c.value.toEntity(), storedAt: c.storedAt);
  }

  @override
  Future<Cached<PartsCatalogue>?> cachedCatalogue(String jobId, String query) async {
    final c = await _api.cachedCatalogue(jobId, query);
    return c == null ? null : (value: c.value.toEntity(), storedAt: c.storedAt);
  }

  @override
  Future<Result<DaySummary>> summary() => guard(() async => (await _api.summary()).toEntity());

  @override
  Future<Result<Paged<Job>>> jobs(JobFilter filter, {int page = 1}) => guard(() => _api.jobs(filter, page: page));

  @override
  Future<Result<JobDetail>> job(String id) => guard(() async => (await _api.job(id)).toEntity());

  @override
  Future<Result<void>> start(String id) => guard(() => _api.start(id));

  @override
  Future<Result<void>> pause(String id, {required String reason}) => guard(() => _api.pause(id, reason));

  @override
  Future<Result<void>> resume(String id) => guard(() => _api.resume(id));

  @override
  Future<Result<PartsCatalogue>> catalogue(String jobId, String query) =>
      guard(() async => (await _api.catalogue(jobId, query)).toEntity());

  @override
  Future<Result<void>> addPart(String jobId, {required String productId, required int quantity}) =>
      guard(() => _api.addPart(jobId, productId: productId, quantity: quantity));

  @override
  Future<Result<void>> removePart(String jobId, String partId) => guard(() => _api.removePart(jobId, partId));

  @override
  Future<Result<void>> addPhotos(
    String jobId,
    List<PhotoUpload> photos, {
    String? caption,
    void Function(double progress)? onProgress,
  }) => guard(
    () => _api.addPhotos(
      jobId,
      photos,
      caption: caption,
      onProgress: onProgress == null ? null : (sent, total) => onProgress(total <= 0 ? 0 : sent / total),
    ),
  );

  @override
  Future<Result<Uint8List>> photo(String jobId, String photoId) => guard(() => _api.photo(jobId, photoId));

  @override
  Future<Result<Uint8List>> signature(String jobId) => guard(() => _api.signature(jobId));

  @override
  Future<Result<void>> saveReport(String jobId, ReportDraft draft) => guard(() => _api.saveReport(jobId, draft));

  @override
  Future<Result<void>> complete(String jobId, ReportDraft draft, {String? signatureDataUri}) =>
      guard(() => _api.complete(jobId, draft, signatureDataUri: signatureDataUri));
}

final jobsRepositoryProvider = Provider<JobsRepository>(
  (ref) => JobsRepositoryImpl(ref.watch(jobsApiProvider)),
);
