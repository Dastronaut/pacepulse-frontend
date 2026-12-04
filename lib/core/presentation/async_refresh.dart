import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

// Home's initial-timeout convention, Flow 1.
const Duration initialLoadTimeout = Duration(seconds: 3);

/// Retry policy for screen controllers: a failed load surfaces at once and
/// the user retries.
Duration? noAutoRetry(int retryCount, Object error) => null;

/// Consumers declare `@Riverpod(retry: noAutoRetry)`. Riverpod's default
/// retry would hold the screen in loading long past [initialLoadTimeout].
mixin AsyncRefresh<T> on AnyNotifier<AsyncValue<T>, T> {
  /// The plain load, with no timeout.
  Future<T> fetch();

  /// For `build()`: bounds only the first load, so a hung request surfaces
  /// as an error the user can retry.
  Future<T> initialFetch() => fetch().timeout(initialLoadTimeout);

  Object? lastRefreshError;

  /// Returns true on success. A failure records [lastRefreshError] and leaves
  /// [state] alone so existing data stays on screen.
  Future<bool> refresh() async {
    // Holds the autoDispose provider alive across the await.
    final link = ref.keepAlive();
    try {
      final value = await fetch();
      lastRefreshError = null;
      state = AsyncData(value);
      return true;
    } catch (error) {
      lastRefreshError = error;
      return false;
    } finally {
      link.close();
    }
  }
}
