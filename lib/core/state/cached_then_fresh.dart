import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/utils/clock.dart';

/// A value read from the phone's cache, and when it was stored.
typedef CachedCopy<T> = ({T value, DateTime storedAt});

/// Unwraps a [Result] for an AsyncValue. A [Failure] becomes the error.
T unwrapResult<T>(Result<T> r) => switch (r) {
  Ok(:final value) => value,
  Err(:final failure) => throw failure,
};

/// Cached data younger than this isn't re-fetched straight away (e.g. right
/// after the sync engine refreshed it).
const kFreshFor = Duration(seconds: 10);

/// Stale-while-revalidate: shows the cached copy at once (works offline), then
/// replaces it with the server's when that arrives. With nothing cached, it
/// waits for the server. A failed background refresh keeps the cached copy.
abstract class CachedThenFresh<T> extends AsyncNotifier<T> {
  Future<CachedCopy<T>?> readCache();
  Future<Result<T>> fetch();

  @override
  Future<T> build() async {
    final cached = await readCache();
    if (cached != null) {
      if (ref.read(clockProvider)().difference(cached.storedAt) > kFreshFor) unawaited(_revalidate());
      return cached.value;
    }
    return unwrapResult(await fetch());
  }

  Future<void> _revalidate() async {
    // Let build publish the cached value first, so it can't overwrite the fresh one.
    await future.then((_) {}, onError: (Object _) {});
    if (!ref.mounted) return;
    final r = await fetch();
    if (ref.mounted && r is Ok<T>) state = AsyncData(r.value);
  }

  /// Pull to refresh: asks the server now. On failure what's shown stays (the
  /// offline banner explains why); with nothing shown, the error is.
  Future<void> refresh() async {
    final r = await fetch();
    if (!ref.mounted) return;
    switch (r) {
      case Ok(:final value):
        state = AsyncData(value);
      case Err(:final failure):
        if (!state.hasValue) state = AsyncError(failure, StackTrace.current);
    }
  }
}
