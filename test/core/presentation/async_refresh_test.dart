import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/network/connectivity.dart';
import 'package:pacepulse/core/presentation/async_refresh.dart';

// Outside the notifier: invalidate builds a fresh instance each time.
final _fetches = <Completer<int>>[];

class _Probe extends AsyncNotifier<int> with AsyncRefresh<int> {
  @override
  Future<int> build() => initialFetch();

  @override
  Future<int> fetch() {
    final completer = Completer<int>();
    _fetches.add(completer);
    return completer.future;
  }
}

// Riverpod 3 retries failed builds by default; that would mask the error state.
final _probeProvider = AsyncNotifierProvider.autoDispose<_Probe, int>(
  _Probe.new,
  retry: noAutoRetry,
);

ProviderContainer _container() {
  _fetches.clear();
  final container = ProviderContainer.test();
  container.listen(_probeProvider, (_, _) {});
  return container;
}

class _ReconnectProbe extends AsyncNotifier<int> with AsyncRefresh<int> {
  @override
  Future<int> build() {
    reloadOnReconnect();
    return initialFetch();
  }

  @override
  Future<int> fetch() {
    final completer = Completer<int>();
    _fetches.add(completer);
    return completer.future;
  }
}

final _reconnectProvider =
    AsyncNotifierProvider.autoDispose<_ReconnectProbe, int>(
      _ReconnectProbe.new,
      retry: noAutoRetry,
    );

(ProviderContainer, StreamController<bool>) _reconnectContainer() {
  _fetches.clear();
  final online = StreamController<bool>.broadcast();
  addTearDown(online.close);
  final container = ProviderContainer.test(
    overrides: [connectivityProvider.overrideWith((ref) => online.stream)],
  );
  container.listen(_reconnectProvider, (_, _) {});
  return (container, online);
}

Future<void> _emit(
  WidgetTester tester,
  StreamController<bool> online,
  bool value,
) async {
  online.add(value);
  // Duration.zero, not a bare pump: it also runs Riverpod's zero-delay
  // refresh timer.
  await tester.pump(Duration.zero);
}

void main() {
  testWidgets('initialFetch times out after initialLoadTimeout', (
    tester,
  ) async {
    final container = _container();

    await tester.pump(initialLoadTimeout);

    final state = container.read(_probeProvider);
    expect(state, isA<AsyncError<int>>());
    expect(state.error, isA<TimeoutException>());
  });

  testWidgets('retry after a timeout loads data', (tester) async {
    final container = _container();
    await tester.pump(initialLoadTimeout);
    expect(container.read(_probeProvider), isA<AsyncError<int>>());

    container.invalidate(_probeProvider);
    container.read(_probeProvider); // forces the rebuild, calling fetch again
    expect(_fetches, hasLength(2));
    _fetches.last.complete(7);
    await tester.pump(Duration.zero);

    expect(container.read(_probeProvider), const AsyncData(7));
  });

  testWidgets('refresh success replaces data and clears lastRefreshError', (
    tester,
  ) async {
    final container = _container();
    _fetches.first.complete(1);
    await tester.pump();
    final notifier = container.read(_probeProvider.notifier);

    final failing = notifier.refresh();
    _fetches.last.completeError('boom');
    await failing;
    expect(notifier.lastRefreshError, 'boom');

    final succeeding = notifier.refresh();
    _fetches.last.complete(2);

    expect(await succeeding, isTrue);
    expect(notifier.lastRefreshError, isNull);
    expect(container.read(_probeProvider).value, 2);
  });

  testWidgets('refresh failure keeps data, records the error, returns false', (
    tester,
  ) async {
    final container = _container();
    _fetches.first.complete(1);
    await tester.pump();
    final notifier = container.read(_probeProvider.notifier);

    final result = notifier.refresh();
    _fetches.last.completeError('boom');

    expect(await result, isFalse);
    expect(notifier.lastRefreshError, 'boom');
    expect(container.read(_probeProvider), const AsyncData(1));
  });

  testWidgets('refresh from the error state recovers to data', (tester) async {
    final container = _container();
    _fetches.first.completeError('first');
    await tester.pump();
    expect(container.read(_probeProvider), isA<AsyncError<int>>());

    final result = container.read(_probeProvider.notifier).refresh();
    _fetches.last.complete(5);

    expect(await result, isTrue);
    expect(container.read(_probeProvider), const AsyncData(5));
  });

  testWidgets(
    'reloadOnReconnect reloads an errored controller when the app comes back '
    'online',
    (tester) async {
      final (container, online) = _reconnectContainer();
      _fetches.first.completeError(Exception('offline'));
      await tester.pump();
      expect(container.read(_reconnectProvider), isA<AsyncError<int>>());

      await _emit(tester, online, false);
      await _emit(tester, online, true);
      container.read(_reconnectProvider);

      expect(_fetches, hasLength(2));
      _fetches.last.complete(3);
      await tester.pump(Duration.zero);
      expect(container.read(_reconnectProvider), const AsyncData(3));
    },
  );

  testWidgets('reloadOnReconnect leaves data alone', (tester) async {
    final (container, online) = _reconnectContainer();
    _fetches.first.complete(1);
    await tester.pump();

    await _emit(tester, online, false);
    await _emit(tester, online, true);
    container.read(_reconnectProvider);

    expect(_fetches, hasLength(1));
    expect(container.read(_reconnectProvider), const AsyncData(1));
  });

  testWidgets('reconnect during a reload does not stack a second load', (
    tester,
  ) async {
    final (container, online) = _reconnectContainer();
    _fetches.first.completeError(Exception('offline'));
    await tester.pump();

    container.invalidate(_reconnectProvider);
    container.read(_reconnectProvider);
    // The Retry load has started and is still pending before any emission,
    // so a stacked reload would be a third fetch, not a coalesced second.
    expect(_fetches, hasLength(2));
    expect(_fetches.last.isCompleted, isFalse);
    expect(container.read(_reconnectProvider).isLoading, isTrue);

    await _emit(tester, online, false);
    await _emit(tester, online, true);
    container.read(_reconnectProvider);

    expect(_fetches, hasLength(2));
    _fetches.last.complete(2);
    await tester.pump(Duration.zero);
  });

  testWidgets('the first online emission reloads nothing', (tester) async {
    final (container, online) = _reconnectContainer();
    _fetches.first.completeError(Exception('offline'));
    await tester.pump();

    await _emit(tester, online, true);
    container.read(_reconnectProvider);

    expect(_fetches, hasLength(1));
  });

  testWidgets('reconnect during a pull-to-refresh does not stack a second load', (
    tester,
  ) async {
    final (container, online) = _reconnectContainer();
    _fetches.first.completeError(Exception('offline'));
    await tester.pump();
    final notifier = container.read(_reconnectProvider.notifier);

    final refreshed = notifier.refresh();
    expect(_fetches, hasLength(2));
    await _emit(tester, online, false);
    await _emit(tester, online, true);
    container.read(_reconnectProvider);

    expect(_fetches, hasLength(2));
    _fetches.last.complete(10);
    expect(await refreshed, isTrue);
    expect(container.read(_reconnectProvider), const AsyncData(10));
  });
}
