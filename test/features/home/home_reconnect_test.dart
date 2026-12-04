import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pacepulse/core/network/connectivity.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';
import 'package:pacepulse/features/home/data/home_repository_provider.dart';
import 'package:pacepulse/features/home/domain/home_repository.dart';
import 'package:pacepulse/features/home/domain/home_summary.dart';
import 'package:pacepulse/features/home/presentation/home_screen.dart';
import 'package:pacepulse/features/home/presentation/widgets/rings_card.dart';
import 'package:pacepulse/mock/fixtures/home_fixtures.dart';

// A plain Exception, not an Error: Riverpod's default retry skips Errors.
class _FailOnceRepository implements HomeRepository {
  var calls = 0;

  @override
  Future<HomeSummary> load() async {
    if (++calls == 1) throw Exception('load failed');
    return HomeFixtures.populated;
  }
}

class _CountingRepository implements HomeRepository {
  var calls = 0;

  @override
  Future<HomeSummary> load() async {
    calls++;
    return HomeFixtures.populated;
  }
}

Future<void> pumpHome(
  WidgetTester tester, {
  required HomeRepository repo,
  required Stream<bool> connectivity,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final container = ProviderContainer.test(
    overrides: <dynamic>[
      homeRepositoryProvider.overrideWithValue(repo),
      connectivityProvider.overrideWith((ref) => connectivity),
    ].cast(),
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

Future<void> _reconnect(
  WidgetTester tester,
  StreamController<bool> connectivity,
) async {
  connectivity.add(false);
  await tester.pump();
  await tester.pump(PPMotion.base);
  connectivity.add(true);
  await tester.pump();
  await tester.pump(PPMotion.deliberate);
}

void main() {
  testWidgets('Home reloads from the error state when the app comes back online',
      (tester) async {
    final connectivity = StreamController<bool>.broadcast();
    addTearDown(connectivity.close);
    final repo = _FailOnceRepository();

    await pumpHome(tester, repo: repo, connectivity: connectivity.stream);
    await tester.pump(PPMotion.deliberate);
    expect(find.byType(PPErrorState), findsOneWidget);

    connectivity.add(false);
    await tester.pump();
    await tester.pump(PPMotion.base);
    expect(find.byType(PPErrorState), findsOneWidget);
    connectivity.add(true);
    await tester.pump();
    await tester.pump(PPMotion.deliberate);

    expect(find.byType(RingsCard), findsOneWidget);
    expect(repo.calls, 2);
    // Lets the back-online toast expire.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Home with data does not reload on reconnect', (tester) async {
    final connectivity = StreamController<bool>.broadcast();
    addTearDown(connectivity.close);
    final repo = _CountingRepository();

    await pumpHome(tester, repo: repo, connectivity: connectivity.stream);
    await tester.pump(PPMotion.deliberate);
    expect(find.byType(RingsCard), findsOneWidget);

    await _reconnect(tester, connectivity);

    expect(repo.calls, 1);
    await tester.pump(const Duration(seconds: 5));
  });
}
