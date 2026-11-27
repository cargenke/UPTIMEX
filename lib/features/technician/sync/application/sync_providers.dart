import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/domain/entities/user.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';

/// Whose local data (queue rows, photos, drafts) is in use. Null when signed out.
/// The technician's user id; their email if the id isn't known yet.
final currentUserKeyProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is Authenticated ? userKeyFor(auth.user) : null;
});

/// The key local data is filed under for [u] (also used by the background sync).
String userKeyFor(User u) {
  if (u.id.isNotEmpty) return u.id;
  final email = u.email;
  return (email != null && email.isNotEmpty) ? email : 'local';
}

/// The signed-in technician's unsent changes, in replay order.
final outboxProvider = StreamProvider<List<OutboxItem>>((ref) {
  final user = ref.watch(currentUserKeyProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(localStoreProvider).watchOutbox(user);
});

/// The signed-in technician's photos waiting to upload.
final mediaOutboxProvider = StreamProvider<List<MediaItem>>((ref) {
  final user = ref.watch(currentUserKeyProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(localStoreProvider).watchMedia(user);
});

/// Local drafts, including work recovered after a conflict.
final draftsProvider = StreamProvider<List<DraftEntry>>((ref) {
  final user = ref.watch(currentUserKeyProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(localStoreProvider).watchDrafts(user);
});
