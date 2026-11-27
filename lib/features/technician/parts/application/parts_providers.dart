import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily, NotifierProviderFamily;
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:uuid/uuid.dart';

/// Shortest search the app sends. The server requires a non-empty `q`.
const kMinPartQueryLength = 2;

typedef CatalogueQuery = ({String jobId, String query});

/// One catalogue search. The screen debounces typing before reading this.
/// Offline, the last results for the same search are shown, if any.
final FutureProviderFamily<PartsCatalogue, CatalogueQuery> catalogueSearchProvider = FutureProvider.autoDispose
    .family<PartsCatalogue, CatalogueQuery>((ref, q) async {
      final repo = ref.watch(jobsRepositoryProvider);
      switch (await repo.catalogue(q.jobId, q.query)) {
        case Ok(:final value):
          return value;
        case Err(:final failure):
          if (failure is NetworkFailure) {
            final cached = await repo.cachedCatalogue(q.jobId, q.query);
            if (cached != null) return cached.value;
          }
          throw failure;
      }
    });

/// Adds and removes parts on one job, through the sync queue. The state holds
/// what's being sent (`add`, or `remove:<partId>`); those buttons are disabled meanwhile.
class PartsController extends Notifier<Set<String>> {
  PartsController(this.jobId);

  final String jobId;

  static const addKey = 'add';
  static String removeKey(String partId) => 'remove:$partId';

  @override
  Set<String> build() => const {};

  /// Offline, the part shows on the job at once with a temporary id.
  Future<WriteOutcome?> add(CatalogueItem item, {required int quantity, String? jobNumber}) =>
      _send(addKey, MutationKind.addPart, {
        Payload.jobNumber: ?jobNumber,
        Payload.productId: item.id,
        Payload.quantity: quantity,
        Payload.tempId: '${Payload.tempPartPrefix}${const Uuid().v4()}',
        Payload.name: ?item.name,
        Payload.code: ?item.code,
        Payload.price: ?item.price,
      });

  /// Removing a part that was added offline and not sent yet just cancels both.
  Future<WriteOutcome?> remove(JobPart part, {String? jobNumber}) =>
      _send(removeKey(part.id), MutationKind.removePart, {
        Payload.jobNumber: ?jobNumber,
        Payload.partId: part.id,
        Payload.name: ?part.name,
      });

  Future<WriteOutcome?> _send(String key, MutationKind kind, Map<String, Object?> payload) async {
    if (state.contains(key)) return null;
    state = {...state, key};
    final outcome = await ref.read(syncEngineProvider).submit(kind, jobId, payload);
    if (ref.mounted) state = {...state}..remove(key);
    return outcome;
  }
}

final NotifierProviderFamily<PartsController, Set<String>, String> partsControllerProvider =
    NotifierProvider.family<PartsController, Set<String>, String>(PartsController.new);
