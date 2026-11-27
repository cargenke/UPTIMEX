import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/session/app_role.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/data/sync/image_disk_cache.dart';
import 'package:uptimex/domain/entities/user.dart';
import 'package:uptimex/features/customer/data/customer_files.dart';
import 'package:uptimex/features/customer/data/customer_session_repository.dart';
import 'package:uptimex/features/customer/domain/customer_account.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';

@immutable
sealed class AuthState {
  const AuthState();

  /// The signed-in role, or null when nobody is signed in (or still restoring).
  AppRole? get role => null;
}

/// Checking for a saved session at launch (splash screen).
final class AuthRestoring extends AuthState {
  const AuthRestoring();
}

/// A technician is signed in. (The name predates the customer role; it means
/// "technician signed in" everywhere in the technician features.)
final class Authenticated extends AuthState {
  const Authenticated(this.user, {this.profileStale = false});
  final User user;

  /// True when the app started with a saved token but could not reach /me
  /// (offline or server error). Technicians must still be able to work offline.
  final bool profileStale;

  @override
  AppRole get role => AppRole.technician;
}

/// A customer portal login is signed in.
final class CustomerSignedIn extends AuthState {
  const CustomerSignedIn(this.account, {this.profileStale = false});
  final CustomerAccount account;

  /// Started offline with a saved token; the account is the one cached on this phone.
  final bool profileStale;

  @override
  AppRole get role => AppRole.customer;
}

enum SignedOutReason { none, signedOut, sessionExpired }

final class Unauthenticated extends AuthState {
  const Unauthenticated([this.reason = SignedOutReason.none]);
  final SignedOutReason reason;
}

/// The setting that remembers the role last chosen on the login screen.
const kLastRoleSetting = 'login.role';

/// "Remember me" on the login screen: '1' (the default) or '0'.
const kRememberMeSetting = 'login.remember';

/// The email / customer code last signed in with, kept only while "Remember me" is on.
const kRememberedLoginSetting = 'login.identifier';

/// '1' while the current session was started with "Remember me" off: the next cold
/// start clears it, so closing the app signs out.
const kSessionOnlySetting = 'session.only';

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final sub = ref.read(sessionEventsProvider).stream.listen((event) {
      if (event == SessionEvent.unauthorized) unawaited(_onUnauthorized());
    });
    ref.onDispose(sub.cancel);
    unawaited(Future.microtask(_restore));
    return const AuthRestoring();
  }

  /// One account at a time: a saved technician session wins, then a customer one.
  Future<void> _restore() async {
    final repo = ref.read(authRepositoryProvider);
    if (await _readSetting(kSessionOnlySetting) == '1' && !await _technicianHasUnsentWork()) {
      // Signed in without "Remember me": this is a new app start, so that session ends.
      // (Not while a technician has unsent work: Android often closes the app while the
      // camera is open, and signing back in needs signal they may not have.)
      await repo.clearLocalSession();
      await ref.read(customerSessionRepositoryProvider).clearLocalSession();
      await _clearSessionData();
      await _writeSetting(kSessionOnlySetting, '0');
      _set(const Unauthenticated());
      return;
    }
    if (await repo.hasToken()) return _restoreTechnician();
    if (await ref.read(customerSessionRepositoryProvider).hasToken()) return _restoreCustomer();
    _set(const Unauthenticated());
  }

  /// A saved technician session with changes or photos still waiting to upload.
  Future<bool> _technicianHasUnsentWork() async {
    try {
      final repo = ref.read(authRepositoryProvider);
      if (!await repo.hasToken()) return false;
      final user = await repo.cachedUser();
      if (user == null) return false;
      final store = ref.read(localStoreProvider);
      final key = userKeyFor(user);
      return (await store.outbox(key)).isNotEmpty || (await store.media(key)).isNotEmpty;
    } on Object {
      return false;
    }
  }

  Future<void> _restoreTechnician() async {
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.me();
    switch (result) {
      case Ok(:final value):
        _set(Authenticated(value));
      case Err(failure: UnauthorizedFailure()):
        await repo.clearLocalSession();
        await _clearSessionData();
        _set(const Unauthenticated(SignedOutReason.sessionExpired));
      case Err():
        // Offline or server trouble: keep the session so work can continue,
        // with the profile last seen on this phone.
        final cached = await repo.cachedUser();
        _set(Authenticated(cached ?? User.offlinePlaceholder, profileStale: true));
    }
  }

  Future<void> _restoreCustomer() async {
    final repo = ref.read(customerSessionRepositoryProvider);
    switch (await repo.me()) {
      case Ok(:final value):
        _set(CustomerSignedIn(value));
      case Err(failure: UnauthorizedFailure()):
        await repo.clearLocalSession();
        await _clearSessionData();
        _set(const Unauthenticated(SignedOutReason.sessionExpired));
      case Err():
        final cached = await repo.cachedAccount();
        _set(CustomerSignedIn(cached ?? CustomerAccount.offlinePlaceholder, profileStale: true));
    }
  }

  Future<void> _onUnauthorized() async {
    final current = state;
    if (current is Unauthenticated || current is AuthRestoring) return;
    // The token is no longer valid (expired, revoked, or access turned off).
    // A technician's offline queue is kept and replays after the next sign-in.
    if (current is CustomerSignedIn) {
      await ref.read(customerSessionRepositoryProvider).clearLocalSession();
    } else {
      await ref.read(authRepositoryProvider).clearLocalSession();
    }
    await _clearSessionData();
    _set(const Unauthenticated(SignedOutReason.sessionExpired));
  }

  /// Technician sign-in. Returns null on success, otherwise the failure for the form.
  Future<Failure?> login({
    required String email,
    required String password,
    bool remember = true,
  }) async {
    final result = await ref.read(authRepositoryProvider).login(email: email, password: password);
    switch (result) {
      case Ok(:final value):
        // One account at a time: a leftover customer token must never be used again.
        await ref.read(customerSessionRepositoryProvider).clearLocalSession();
        // Another account may have used this phone: none of its cached data may show.
        await _clearSessionData();
        await rememberRole(AppRole.technician);
        await _saveRememberMe(remember: remember, identifier: email);
        _set(Authenticated(value));
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  /// Customer sign-in with the email or SAP CardCode. Null on success.
  Future<Failure?> loginCustomer({required String login, required String password, bool remember = true}) async {
    final result = await ref.read(customerSessionRepositoryProvider).login(login: login, password: password);
    switch (result) {
      case Ok(:final value):
        // The technician token is cleared, but a technician's unsent queue stays on
        // the phone, filed under that technician, for their next sign-in.
        await ref.read(authRepositoryProvider).clearLocalSession();
        await _clearSessionData();
        await rememberRole(AppRole.customer);
        await _saveRememberMe(remember: remember, identifier: login);
        _set(CustomerSignedIn(value));
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  /// "Remember me": on keeps the session and the email for next time; off forgets
  /// the email and ends the session at the next app start.
  Future<void> _saveRememberMe({required bool remember, required String identifier}) async {
    await _writeSetting(kRememberMeSetting, remember ? '1' : '0');
    await _writeSetting(kRememberedLoginSetting, remember ? identifier.trim() : '');
    await _writeSetting(kSessionOnlySetting, remember ? '0' : '1');
    ref.invalidate(loginPrefsProvider);
  }

  /// Whenever a session ends or a new one starts: the response cache, cached images
  /// and downloaded customer files go, so the next person on a shared phone never sees
  /// them. A technician's unsent queue and drafts stay (filed under that technician).
  Future<void> _clearSessionData() async {
    try {
      await ref.read(localStoreProvider).clearCache();
    } on Object {
      // Best effort.
    }
    ref.read(imageDiskCacheProvider)?.clear();
    unawaited(deleteCustomerFiles());
  }

  Future<String?> _readSetting(String key) async {
    try {
      return await ref.read(localStoreProvider).readSetting(key);
    } on Object {
      return null;
    }
  }

  Future<void> _writeSetting(String key, String value) async {
    try {
      await ref.read(localStoreProvider).writeSetting(key, value);
    } on Object {
      // Best effort.
    }
  }

  /// Saves the role chosen on the login screen (a preference, not a secret).
  Future<void> rememberRole(AppRole role) async {
    try {
      await ref.read(localStoreProvider).writeSetting(kLastRoleSetting, role.storageValue);
    } on Object {
      // Best effort.
    }
  }

  /// Re-fetches the profile (e.g. after the app regains signal).
  Future<void> refreshProfile() async {
    switch (state) {
      case Authenticated():
        final result = await ref.read(authRepositoryProvider).me();
        if (result case Ok(:final value)) _set(Authenticated(value));
      case CustomerSignedIn():
        final result = await ref.read(customerSessionRepositoryProvider).me();
        if (result case Ok(:final value)) _set(CustomerSignedIn(value));
      case AuthRestoring() || Unauthenticated():
        break;
    }
  }

  /// Signs out the current role. For technicians, the Profile screen warns first
  /// if unsent work would be left behind.
  Future<void> logout() async {
    if (state is CustomerSignedIn) {
      await ref.read(customerSessionRepositoryProvider).logout();
    } else {
      await ref.read(authRepositoryProvider).logout();
    }
    await _clearSessionData();
    _set(const Unauthenticated(SignedOutReason.signedOut));
  }

  /// Ends every token of the signed-in role's login (all devices).
  Future<Failure?> logoutAll() async {
    final result = state is CustomerSignedIn
        ? await ref.read(customerSessionRepositoryProvider).logoutAll()
        : await ref.read(authRepositoryProvider).logoutAll();
    if (result case Err(:final failure)) return failure;
    await _clearSessionData();
    _set(const Unauthenticated(SignedOutReason.signedOut));
    return null;
  }

  void _set(AuthState next) {
    if (ref.mounted) state = next;
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// The role the login screen opens on: the last one chosen on this phone, else
/// Customer (MASTER_PROMPT_v6). A technician who signed in before the customer role
/// existed has no saved choice but a cached profile, so they get Technician.
/// The login screen's "Remember me" state and the email / code to fill in.
final loginPrefsProvider = FutureProvider<({bool remember, String identifier})>((ref) async {
  final store = ref.watch(localStoreProvider);
  try {
    final remember = await store.readSetting(kRememberMeSetting) != '0';
    final identifier = remember ? (await store.readSetting(kRememberedLoginSetting) ?? '') : '';
    return (remember: remember, identifier: identifier);
  } on Object {
    return (remember: true, identifier: '');
  }
});

final lastRoleProvider = FutureProvider<AppRole>((ref) async {
  final store = ref.watch(localStoreProvider);
  try {
    final saved = AppRole.parse(await store.readSetting(kLastRoleSetting));
    if (saved != null) return saved;
    if (await ref.read(authRepositoryProvider).cachedUser() != null) return AppRole.technician;
  } on Object {
    // Fall through to the default.
  }
  return AppRole.customer;
});
