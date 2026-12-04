import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/network/connectivity.dart';
import 'package:pacepulse/core/presentation/async_content_scaffold.dart';
import 'package:pacepulse/core/presentation/async_refresh.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';

const _fade = Duration(milliseconds: 300);

Widget _host({
  required StreamController<bool> connectivity,
  required Widget Function(BuildContext context, AsyncValue<int> value)
  scaffold,
  AsyncValue<int> initial = const AsyncLoading(),
  void Function(void Function(AsyncValue<int>))? onSetter,
  bool reducedMotion = false,
}) {
  return ProviderScope(
    overrides: [
      connectivityProvider.overrideWith((ref) => connectivity.stream),
    ],
    child: MaterialApp(
      theme: ppLightTheme(),
      darkTheme: ppDarkTheme(),
      themeMode: ThemeMode.dark,
      builder: (context, w) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
        child: w!,
      ),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            var value = initial;
            return StatefulBuilder(
              builder: (context, setInner) {
                onSetter?.call((v) => setInner(() => value = v));
                return scaffold(context, value);
              },
            );
          },
        ),
      ),
    ),
  );
}

AsyncContentScaffold<int> _scaffold(
  AsyncValue<int> value, {
  VoidCallback? onRetry,
  Future<bool> Function()? onRefresh,
  Widget Function(BuildContext, Widget)? errorLayout,
  Widget Function(BuildContext, int)? data,
  bool Function(int)? isEmpty,
  void Function(int? data, bool offline)? onHeader,
}) {
  return AsyncContentScaffold<int>(
    value: value,
    header: (context, d, offline) {
      onHeader?.call(d, offline);
      return Text('header data=$d offline=$offline');
    },
    loading: (_) => const Text('loading-skeleton'),
    data: data ?? (_, v) => Text('data $v'),
    isEmpty: isEmpty,
    empty: isEmpty == null ? null : (_) => const Text('empty-state'),
    errorTitle: 'Err title',
    errorBody: 'Err body',
    onRetry: onRetry ?? () {},
    errorLayout: errorLayout,
    offlineMessage: 'You are offline',
    backOnlineMessage: 'Back online',
    onRefresh: onRefresh,
    refreshFailedMessage: onRefresh == null ? null : 'Refresh failed',
  );
}

// The first build throws; later builds wait on [reload]. A Retry then leaves
// an AsyncError that is loading, which AsyncValue's public API can't build.
FutureProvider<int> _failThenReload(Completer<int> reload) {
  var builds = 0;
  return FutureProvider.autoDispose<int>((ref) async {
    if (++builds == 1) throw Exception('first load');
    return reload.future;
  }, retry: noAutoRetry);
}

Widget _providerHost({
  required StreamController<bool> connectivity,
  required FutureProvider<int> provider,
  required VoidCallback onRetry,
  Future<bool> Function()? onRefresh,
}) {
  return _host(
    connectivity: connectivity,
    scaffold: (_, _) => Consumer(
      builder: (context, ref, _) => _scaffold(
        ref.watch(provider),
        onRetry: () {
          onRetry();
          ref.invalidate(provider);
        },
        onRefresh: onRefresh,
      ),
    ),
  );
}

Future<void> _retryIntoReload(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(_fade);
  await tester.tap(find.text('Try again'));
  await tester.pump();
  final value = tester
      .widget<AsyncContentScaffold<int>>(find.byType(AsyncContentScaffold<int>))
      .value;
  expect(value, isA<AsyncError<int>>());
  expect(value.isLoading, isTrue);
  expect(find.byType(PPErrorState), findsOneWidget);
}

void main() {
  late StreamController<bool> conn;
  setUp(() => conn = StreamController<bool>.broadcast());
  tearDown(() => conn.close());

  testWidgets('loading shows the caller skeleton under a live header', (
    tester,
  ) async {
    int? seen = 1;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        scaffold: (c, v) => _scaffold(v, onHeader: (d, _) => seen = d),
      ),
    );
    await tester.pump();
    expect(find.text('loading-skeleton'), findsOneWidget);
    expect(find.textContaining('header data=null'), findsOneWidget);
    expect(seen, isNull);
  });

  testWidgets('data builds; isEmpty switches to the empty builder', (
    tester,
  ) async {
    late void Function(AsyncValue<int>) set;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: const AsyncData(3),
        onSetter: (s) => set = s,
        scaffold: (c, v) => _scaffold(v, isEmpty: (d) => d == 0),
      ),
    );
    await tester.pump();
    expect(find.text('data 3'), findsOneWidget);
    expect(find.text('empty-state'), findsNothing);

    set(const AsyncData(0));
    await tester.pump();
    await tester.pump(_fade);
    expect(find.text('empty-state'), findsOneWidget);
    expect(find.text('data 0'), findsNothing);
  });

  testWidgets(
    'error shows PPErrorState with the caller copy; Retry calls onRetry; errorLayout wraps it',
    (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        _host(
          connectivity: conn,
          initial: AsyncError(Exception('x'), StackTrace.empty),
          scaffold: (c, v) => _scaffold(
            v,
            onRetry: () => retries++,
            errorLayout: (ctx, err) =>
                Column(children: [err, const Text('below-error')]),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(PPErrorState), findsOneWidget);
      expect(find.text('Err title'), findsOneWidget);
      expect(find.text('Err body'), findsOneWidget);
      expect(find.text('below-error'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    },
  );

  testWidgets('phases are full width', (tester) async {
    late void Function(AsyncValue<int>) set;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: AsyncError(Exception('x'), StackTrace.empty),
        onSetter: (s) => set = s,
        // Shrink-wraps on its own; the scaffold must stretch it.
        scaffold: (c, v) => _scaffold(v, data: (_, d) => const Text('tiny')),
      ),
    );
    await tester.pump();
    final listWidth = tester.getSize(find.byType(ListView)).width;
    double phaseWidth() => tester
        .getSize(
          find
              .descendant(
                of: find.byType(AnimatedSwitcher),
                matching: find.byType(KeyedSubtree),
              )
              .first,
        )
        .width;
    expect(phaseWidth(), listWidth);

    set(const AsyncData(1));
    await tester.pump();
    await tester.pump(_fade);
    expect(phaseWidth(), listWidth);
    set(const AsyncLoading());
    await tester.pump();
    await tester.pump(_fade);
    expect(phaseWidth(), listWidth);
  });

  testWidgets('offline banner appears and pushes the phase down', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: const AsyncData(1),
        scaffold: (c, v) => _scaffold(v),
      ),
    );
    conn.add(true);
    await tester.pump();
    await tester.pump();
    final before = tester.getTopLeft(find.text('data 1')).dy;
    expect(find.byType(PPOfflineBanner), findsNothing);

    conn.add(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(_fade);
    expect(find.text('You are offline'), findsOneWidget);
    expect(find.textContaining('offline=true'), findsOneWidget);
    expect(tester.getTopLeft(find.text('data 1')).dy, greaterThan(before));
  });

  group('back-online toast', () {
    Future<void> boot(WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          connectivity: conn,
          initial: const AsyncData(1),
          scaffold: (c, v) => _scaffold(v),
        ),
      );
      await tester.pump();
    }

    testWidgets('only on false→true', (tester) async {
      await boot(tester);
      conn.add(false);
      await tester.pump();
      await tester.pump();
      expect(find.text('Back online'), findsNothing);
      conn.add(true);
      await tester.pump();
      await tester.pump();
      expect(find.text('Back online'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('an initial true gives none', (tester) async {
      await boot(tester);
      conn.add(true);
      await tester.pump();
      await tester.pump();
      expect(find.text('Back online'), findsNothing);
    });

    testWidgets('true→true gives none', (tester) async {
      await boot(tester);
      conn.add(true);
      await tester.pump();
      conn.add(true);
      await tester.pump();
      await tester.pump();
      expect(find.text('Back online'), findsNothing);
    });
  });

  Future<void> refresh(WidgetTester tester) async {
    tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show();
    await tester.pump(Duration.zero);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('failed refresh in the data phase keeps data and toasts', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: const AsyncData(7),
        scaffold: (c, v) => _scaffold(v, onRefresh: () async => false),
      ),
    );
    await tester.pump();
    await refresh(tester);
    expect(find.text('Refresh failed'), findsOneWidget);
    expect(find.text('data 7'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('successful refresh in the data phase does not toast', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: const AsyncData(7),
        scaffold: (c, v) => _scaffold(v, onRefresh: () async => true),
      ),
    );
    await tester.pump();
    await refresh(tester);
    expect(find.text('Refresh failed'), findsNothing);
    expect(find.text('data 7'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('failed refresh in the error phase stays silent', (tester) async {
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: AsyncError(Exception('x'), StackTrace.empty),
        scaffold: (c, v) => _scaffold(v, onRefresh: () async => false),
      ),
    );
    await tester.pump();
    await refresh(tester);
    expect(find.text('Refresh failed'), findsNothing);
    expect(find.byType(PPErrorState), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('successful refresh from the error phase shows data', (
    tester,
  ) async {
    late void Function(AsyncValue<int>) set;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: AsyncError(Exception('x'), StackTrace.empty),
        onSetter: (s) => set = s,
        scaffold: (c, v) => _scaffold(
          v,
          onRefresh: () async {
            set(const AsyncData(9));
            return true;
          },
        ),
      ),
    );
    await tester.pump();
    await refresh(tester);
    await tester.pump(_fade);
    expect(find.text('data 9'), findsOneWidget);
    expect(find.text('Refresh failed'), findsNothing);
    expect(find.byType(PPErrorState), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('pull-to-refresh is inert while loading', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        scaffold: (c, v) => _scaffold(
          v,
          onRefresh: () async {
            refreshes++;
            return false;
          },
        ),
      ),
    );
    await tester.pump();
    await refresh(tester);
    expect(refreshes, 0);
    expect(find.text('Refresh failed'), findsNothing);
  });

  testWidgets('pull-to-refresh is inert during a Retry reload', (tester) async {
    var refreshes = 0;
    final reload = Completer<int>();
    await tester.pumpWidget(
      _providerHost(
        connectivity: conn,
        provider: _failThenReload(reload),
        onRetry: () {},
        onRefresh: () async {
          refreshes++;
          return true;
        },
      ),
    );
    await _retryIntoReload(tester);

    await refresh(tester);
    expect(refreshes, 0);

    reload.complete(4);
    await tester.pump();
    await tester.pump(_fade);
    expect(find.text('data 4'), findsOneWidget);
  });

  testWidgets('Retry shows a busy state while reloading', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      _providerHost(
        connectivity: conn,
        provider: _failThenReload(Completer<int>()),
        onRetry: () => retries++,
      ),
    );
    await _retryIntoReload(tester);
    expect(retries, 1);

    final retry = find.descendant(
      of: find.byType(PPErrorState),
      matching: find.byType(PPButton),
    );
    expect(tester.widget<PPButton>(retry).loading, isTrue);
    await tester.tap(retry);
    await tester.pump();
    expect(retries, 1);
  });

  // show() bypasses notificationPredicate; only a real drag exercises it.
  // Pump sequence from the SDK's own RefreshIndicator tests.
  Future<void> flingDown(WidgetTester tester, Matcher indicator) async {
    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    expect(find.byType(RefreshProgressIndicator), indicator);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a fling down in the data phase refreshes once', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        initial: const AsyncData(7),
        scaffold: (c, v) => _scaffold(
          v,
          onRefresh: () async {
            refreshes++;
            return true;
          },
        ),
      ),
    );
    await tester.pump();
    await flingDown(tester, findsOneWidget);
    expect(refreshes, 1);
  });

  testWidgets('the same fling in the loading phase refreshes nothing', (
    tester,
  ) async {
    var refreshes = 0;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        scaffold: (c, v) => _scaffold(
          v,
          onRefresh: () async {
            refreshes++;
            return true;
          },
        ),
      ),
    );
    await tester.pump();
    await flingDown(tester, findsNothing);
    expect(refreshes, 0);
  });

  testWidgets(
    'rapid phase flips do not throw and the outgoing Retry is not tappable',
    (tester) async {
      var retries = 0;
      late void Function(AsyncValue<int>) set;
      final err = AsyncError<int>(Exception('x'), StackTrace.empty);
      await tester.pumpWidget(
        _host(
          connectivity: conn,
          initial: err,
          onSetter: (s) => set = s,
          scaffold: (c, v) => _scaffold(v, onRetry: () => retries++),
        ),
      );
      await tester.pump();
      final step = PPMotion.base ~/ 4;
      for (final v in [
        const AsyncLoading<int>(),
        err,
        const AsyncLoading<int>(),
      ]) {
        set(v);
        await tester.pump();
        await tester.pump(step);
        expect(tester.takeException(), isNull);
      }
      set(err);
      await tester.pump();
      set(const AsyncLoading<int>());
      await tester.pump();
      await tester.pump(step);
      expect(tester.takeException(), isNull);
      // Retry of the fading-out error phase must not receive taps.
      expect(find.text('Try again'), findsOneWidget);
      await tester.tap(find.text('Try again'), warnIfMissed: false);
      expect(retries, 0);
      await tester.pump(_fade);
    },
  );

  testWidgets('reduced motion: zero-duration switch and banner', (
    tester,
  ) async {
    late void Function(AsyncValue<int>) set;
    await tester.pumpWidget(
      _host(
        connectivity: conn,
        reducedMotion: true,
        onSetter: (s) => set = s,
        scaffold: (c, v) => _scaffold(v),
      ),
    );
    await tester.pump();
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
    expect(find.byType(AnimatedSize), findsNothing);
    set(const AsyncData(5));
    await tester.pump();
    await tester.pump();
    expect(find.text('loading-skeleton'), findsNothing);
    expect(find.text('data 5'), findsOneWidget);
    conn.add(false);
    await tester.pump();
    await tester.pump();
    expect(find.byType(PPOfflineBanner), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
