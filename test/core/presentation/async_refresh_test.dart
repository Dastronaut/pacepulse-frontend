import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
