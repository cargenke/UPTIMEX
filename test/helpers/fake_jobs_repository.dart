import 'dart:typed_data';

import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/data/dto/catalogue_dto.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/dto/job_dto.dart';
import 'package:uptimex/data/dto/job_media_parsers.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';

import 'helpers.dart';

/// In-memory JobsRepository. Defaults to the REAL hive-test fixtures.
class FakeJobsRepository implements JobsRepository {
  FakeJobsRepository({
    Result<DaySummary>? summary,
    Map<JobFilter, List<Result<Paged<Job>>>>? pages,
    Map<String, Result<JobDetail>>? details,
  }) : summaryResult = summary ?? Ok(SummaryDto.fromBody(loadFixture('real/summary.json')).toEntity()),
       pages =
           pages ??
           {
             JobFilter.active: [Ok(JobDto.pageFromBody(loadFixture('real/jobs_active.json')))],
             JobFilter.history: [Ok(JobDto.pageFromBody(loadFixture('real/jobs_history.json')))],
           },
       details = details ?? {'7': Ok(JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity())};

  Result<DaySummary> summaryResult;
  Map<JobFilter, List<Result<Paged<Job>>>> pages;
  Map<String, Result<JobDetail>> details;
  final List<String> calls = [];

  /// Scripted results for start/pause/resume, addPart/removePart and addPhotos, keyed by
  /// method name. Default: success.
  final Map<String, Result<void>> actionResults = {};

  /// Catalogue search result. Default: the REAL `q` search fixture.
  Result<PartsCatalogue> catalogueResult = Ok(
    CatalogueResult.fromBody(loadFixture('real/parts_catalogue_q_filter.json')).toEntity(),
  );

  /// Bytes for any photo or signature request. Default: a 1×1 PNG.
  Result<Uint8List> imageResult = Ok(kTinyPng);

  /// Reports saved with [saveReport], and what [complete] sent.
  final List<ReportDraft> savedReports = [];
  final List<({ReportDraft draft, String? signature})> completions = [];

  /// Photos sent by [addPhotos], with their caption.
  final List<({List<PhotoUpload> photos, String? caption})> uploads = [];

  /// What the "phone cache" returns (null: nothing cached).
  Cached<DaySummary>? cachedSummaryValue;
  final Map<JobFilter, Cached<Paged<Job>>> cachedPages = {};
  final Map<String, Cached<JobDetail>> cachedDetails = {};
  final Map<String, Cached<PartsCatalogue>> cachedCatalogues = {};

  @override
  Future<Cached<DaySummary>?> cachedSummary() async => cachedSummaryValue;

  @override
  Future<Cached<Paged<Job>>?> cachedJobs(JobFilter filter) async => cachedPages[filter];

  @override
  Future<Cached<JobDetail>?> cachedJob(String id) async => cachedDetails[id];

  @override
  Future<Cached<PartsCatalogue>?> cachedCatalogue(String jobId, String query) async =>
      cachedCatalogues['$jobId:$query'];

  @override
  Future<Result<DaySummary>> summary() async {
    calls.add('summary');
    return summaryResult;
  }

  @override
  Future<Result<Paged<Job>>> jobs(JobFilter filter, {int page = 1}) async {
    calls.add('jobs:${filter.name}:$page');
    final list = pages[filter] ?? const [];
    if (page - 1 < list.length) return list[page - 1];
    return Ok(Paged(items: const [], currentPage: page, lastPage: page - 1));
  }

  @override
  Future<Result<JobDetail>> job(String id) async {
    calls.add('job:$id');
    return details[id] ?? const Err(ServerFailure(statusCode: 404));
  }

  @override
  Future<Result<void>> start(String id) async {
    calls.add('start:$id');
    return _act('start', id, JobStatus.inProgress, const JobActions(canPause: true, canComplete: true));
  }

  @override
  Future<Result<void>> pause(String id, {required String reason}) async {
    calls.add('pause:$id:$reason');
    return _act('pause', id, JobStatus.paused, const JobActions(canResume: true), reason: reason);
  }

  @override
  Future<Result<void>> resume(String id) async {
    calls.add('resume:$id');
    return _act('resume', id, JobStatus.inProgress, const JobActions(canPause: true, canComplete: true));
  }

  /// Like the server: on success the job moves to [to], so the re-fetch shows the change.
  Result<void> _act(String action, String id, JobStatus to, JobActions actions, {String? reason}) {
    final result = actionResults[action] ?? const Ok<void>(null);
    final current = details[id]?.valueOrNull;
    if (result.isOk && current != null) {
      details[id] = Ok(
        current.copyWith(
          job: current.job.copyWith(status: to),
          actions: actions,
          pauseReason: reason,
        ),
      );
    }
    return result;
  }

  @override
  Future<Result<PartsCatalogue>> catalogue(String jobId, String query) async {
    calls.add('catalogue:$jobId:$query');
    return catalogueResult;
  }

  @override
  Future<Result<void>> addPart(String jobId, {required String productId, required int quantity}) async {
    calls.add('addPart:$jobId:$productId:$quantity');
    final result = actionResults['addPart'] ?? const Ok<void>(null);
    final current = details[jobId]?.valueOrNull;
    if (result.isOk && current != null) {
      final part = JobPart(id: 'p${current.parts.length + 1}', productId: productId, quantity: quantity.toDouble());
      details[jobId] = Ok(current.copyWith(parts: [...current.parts, part]));
    }
    return result;
  }

  @override
  Future<Result<void>> removePart(String jobId, String partId) async {
    calls.add('removePart:$jobId:$partId');
    final result = actionResults['removePart'] ?? const Ok<void>(null);
    final current = details[jobId]?.valueOrNull;
    if (result.isOk && current != null) {
      details[jobId] = Ok(current.copyWith(parts: current.parts.where((p) => p.id != partId).toList()));
    }
    return result;
  }

  @override
  Future<Result<void>> addPhotos(
    String jobId,
    List<PhotoUpload> photos, {
    String? caption,
    void Function(double progress)? onProgress,
  }) async {
    calls.add('addPhotos:$jobId:${photos.length}');
    uploads.add((photos: photos, caption: caption));
    onProgress?.call(0.5);
    final result = actionResults['addPhotos'] ?? const Ok<void>(null);
    final current = details[jobId]?.valueOrNull;
    if (result.isOk && current != null) {
      final added = [
        for (var i = 0; i < photos.length; i++) JobPhoto(id: 'ph${current.photos.length + i + 1}', caption: caption),
      ];
      details[jobId] = Ok(current.copyWith(photos: [...current.photos, ...added]));
    }
    return result;
  }

  @override
  Future<Result<Uint8List>> photo(String jobId, String photoId) async {
    calls.add('photo:$jobId:$photoId');
    return imageResult;
  }

  @override
  Future<Result<Uint8List>> signature(String jobId) async {
    calls.add('signature:$jobId');
    return imageResult;
  }

  @override
  Future<Result<void>> saveReport(String jobId, ReportDraft draft) async {
    calls.add('saveReport:$jobId');
    savedReports.add(draft);
    return actionResults['saveReport'] ?? const Ok<void>(null);
  }

  @override
  Future<Result<void>> complete(String jobId, ReportDraft draft, {String? signatureDataUri}) async {
    calls.add('complete:$jobId');
    completions.add((draft: draft, signature: signatureDataUri));
    final result = actionResults['complete'] ?? const Ok<void>(null);
    final current = details[jobId]?.valueOrNull;
    if (result.isOk && current != null) {
      details[jobId] = Ok(
        current.copyWith(
          job: current.job.copyWith(status: JobStatus.completed),
          actions: const JobActions(),
        ),
      );
    }
    return result;
  }
}

/// A valid 1×1 transparent PNG.
final Uint8List kTinyPng = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);
