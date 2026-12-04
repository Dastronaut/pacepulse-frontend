import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/connectivity.dart';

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

  /// For `build()`: reloads, as Retry does, when the app comes back online
  /// while this controller shows an error. Data and in-flight loads are left
  /// alone; after Retry the state is an error that is also loading, and a
  /// pull-to-refresh never sets loading, so it is tracked apart.
  void reloadOnReconnect() {
    ref.listen(connectivityProvider, (previous, next) {
      final reconnected = previous?.value == false && next.value == true;
      final busy = state.isLoading || _refreshing;
      if (reconnected && state.hasError && !busy) {
        ref.invalidateSelf();
      }
    });
  }

  Object? lastRefreshError;

  bool _refreshing = false;

  /// Returns true on success. A failure records [lastRefreshError] and leaves
  /// [state] alone so existing data stays on screen.
  Future<bool> refresh() async {
    // Holds the autoDispose provider alive across the await.
    final link = ref.keepAlive();
    _refreshing = true;
    try {
      final value = await fetch();
      lastRefreshError = null;
      state = AsyncData(value);
      return true;
    } catch (error) {
      lastRefreshError = error;
      return false;
    } finally {
      _refreshing = false;
      link.close();
    }
  }
}
