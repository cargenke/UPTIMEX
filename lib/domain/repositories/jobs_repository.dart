import 'dart:typed_data';

import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/report.dart';

/// A value read from the phone's cache, and when it was stored.
typedef Cached<T> = ({T value, DateTime storedAt});

enum JobFilter {
  active,
  history;

  String get apiValue => name;
}

abstract interface class JobsRepository {
  Future<Result<DaySummary>> summary();

  // ---- Last known data, for offline and instant display (null when nothing is cached) ----
  Future<Cached<DaySummary>?> cachedSummary();
  Future<Cached<Paged<Job>>?> cachedJobs(JobFilter filter);
  Future<Cached<JobDetail>?> cachedJob(String id);
  Future<Cached<PartsCatalogue>?> cachedCatalogue(String jobId, String query);

  /// One page of jobs (the server pages 20 at a time).
  Future<Result<Paged<Job>>> jobs(JobFilter filter, {int page = 1});

  Future<Result<JobDetail>> job(String id);

  Future<Result<void>> start(String id);

  Future<Result<void>> pause(String id, {required String reason});

  Future<Result<void>> resume(String id);

  /// Searches the parts catalogue for the job's product line. [query] must not be empty.
  Future<Result<PartsCatalogue>> catalogue(String jobId, String query);

  Future<Result<void>> addPart(String jobId, {required String productId, required int quantity});

  Future<Result<void>> removePart(String jobId, String partId);

  /// Uploads already-compressed photos in one request with one shared caption.
  /// [onProgress] gets 0..1.
  Future<Result<void>> addPhotos(
    String jobId,
    List<PhotoUpload> photos, {
    String? caption,
    void Function(double progress)? onProgress,
  });

  Future<Result<Uint8List>> photo(String jobId, String photoId);

  Future<Result<Uint8List>> signature(String jobId);

  /// PUT /report: saves the report as a draft (no completion).
  Future<Result<void>> saveReport(String jobId, ReportDraft draft);

  /// POST /complete. [signatureDataUri] is `data:image/png;base64,...`.
  Future<Result<void>> complete(String jobId, ReportDraft draft, {String? signatureDataUri});
}
