import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pacepulse/core/domain/activity.dart';
import 'package:pacepulse/core/router/app_router.dart';
import 'package:pacepulse/core/router/designed_routes.dart';
import 'package:pacepulse/core/router/routes.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';
import 'package:pacepulse/features/home/presentation/home_screen.dart';
import 'package:pacepulse/features/paywall/domain/paywall_source.dart';
import 'package:pacepulse/features/paywall/presentation/paywall_placeholder_screen.dart';
import 'package:pacepulse/features/shell/presentation/route_placeholder_screen.dart';
import 'package:pacepulse/mock/mock_overrides.dart';
import 'package:pacepulse/mock/world/mock_world.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<GoRouter> pumpRouter(WidgetTester tester) async {
  final container = ProviderContainer.test(
    overrides: [
      ...mockOverrides,
      mockWorldProvider.overrideWithValue(
        MockWorld.seed(anchor: MockWorld.galleryAnchor, latency: Duration.zero),
      ),
    ],
  );
  final router = container.read(appRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: ppDarkTheme(), routerConfig: router),
    ),
  );
  return router;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('helpers fill the patterns', () {
    expect(Routes.workoutStart(ActivityType.run), '/workout/start/run');
    expect(Routes.activityDetail('a1'), '/activity/a1');
    expect(Routes.challengeLobby('c1'), '/challenge/c1/lobby');
    expect(
      Routes.challengeCreate(friendId: 'f1'),
      '/challenge/create?friend=f1',
    );
    expect(Routes.challengeCreate(), '/challenge/create');
    expect(Routes.paywall(PaywallSource.stats), '/paywall?source=stats');
  });

  testWidgets('bad parameters redirect Home', (tester) async {
    final router = await pumpRouter(tester);

    for (final location in [
      '/workout/start/swim',
      '/workout/live/swim',
      '/paywall?source=nope',
      '/paywall',
    ]) {
      router.go(location);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget, reason: location);
      expect(tester.takeException(), isNull, reason: location);
    }
  });

  testWidgets('designed routes show no bottom nav', (tester) async {
    final router = await pumpRouter(tester);
    router.go(HomeScreen.path);
    await tester.pumpAndSettle();
    expect(find.byType(PPBottomNavBar), findsOneWidget);

    router.push(Routes.stats);
    await tester.pumpAndSettle();
    expect(find.byType(RoutePlaceholderScreen), findsOneWidget);
    expect(find.byType(PPBottomNavBar), findsNothing);
  });

  testWidgets('modal routes present as full-screen dialogs', (tester) async {
    final router = await pumpRouter(tester);
    router.go(HomeScreen.path);
    await tester.pumpAndSettle();

    for (final entry in designedRoutes) {
      router.push(entry.sample);
      await tester.pumpAndSettle();
      final screen = entry.path == Routes.paywallPath
          ? PaywallPlaceholderScreen
          : RoutePlaceholderScreen;
      final route =
          ModalRoute.of(tester.element(find.byType(screen)))! as PageRoute;
      expect(
        route.fullscreenDialog,
        entry.presentation == RoutePresentation.modal,
        reason: entry.sample,
      );
      router.pop();
      await tester.pumpAndSettle();
    }
  });
}
