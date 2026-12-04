import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pacepulse/core/presentation/async_refresh.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';
import 'package:pacepulse/features/home/data/home_repository_provider.dart';
import 'package:pacepulse/features/home/domain/home_repository.dart';
import 'package:pacepulse/features/home/domain/home_summary.dart';
import 'package:pacepulse/features/home/presentation/home_screen.dart';
import 'package:pacepulse/features/home/presentation/widgets/home_skeleton.dart';
import 'package:pacepulse/features/home/presentation/widgets/rings_card.dart';
import 'package:pacepulse/mock/fixtures/home_fixtures.dart';

// A plain Exception, not an Error: Riverpod's default retry skips Errors.
class _FailingRepository implements HomeRepository {
  var calls = 0;

  @override
  Future<HomeSummary> load() async {
    calls++;
    throw Exception('load failed');
  }
}

class _HungRepository implements HomeRepository {
  @override
  Future<HomeSummary> load() => Completer<HomeSummary>().future;
}

class _SlowFirstRepository implements HomeRepository {
  var calls = 0;

  @override
  Future<HomeSummary> load() async {
    if (++calls == 1) await Future<void>.delayed(const Duration(seconds: 1));
    return HomeFixtures.populated;
  }
}

Future<void> pumpHome(
  WidgetTester tester, {
  required HomeRepository repo,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final container = ProviderContainer.test(
    overrides: <dynamic>[homeRepositoryProvider.overrideWithValue(repo)].cast(),
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: ppDarkTheme(),
        routerConfig: GoRouter(
          initialLocation: HomeScreen.path,
          routes: [
            GoRoute(
              path: HomeScreen.path,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump(Duration.zero);
}

void main() {
  testWidgets(
    'an Exception-failing first load shows the error state without auto-retry',
    (tester) async {
      final repo = _FailingRepository();
      await pumpHome(tester, repo: repo);

      await tester.pump(PPMotion.deliberate);
      expect(find.byType(PPErrorState), findsOneWidget);

      await tester.pump(const Duration(seconds: 10));
      expect(repo.calls, 1);
    },
  );

  testWidgets('a hung first load shows the error state at the 3 s timeout', (
    tester,
  ) async {
    await pumpHome(tester, repo: _HungRepository());

    await tester.pump(initialLoadTimeout);
    await tester.pump(PPMotion.deliberate);
    expect(find.byType(PPErrorState), findsOneWidget);
  });

  testWidgets('a pull during a slow first load does not race it', (
    tester,
  ) async {
    final repo = _SlowFirstRepository();
    await pumpHome(tester, repo: repo);

    tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show();
    await tester.pump(Duration.zero);
    // The pull's handler runs at the end of the indicator's snap, mid-load.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(HomeSkeleton), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(PPMotion.deliberate);
    expect(find.byType(RingsCard), findsOneWidget);
    expect(repo.calls, 1);
  });
}
