import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pacepulse/core/domain/common_copy.dart';
import 'package:pacepulse/core/router/designed_routes.dart';
import 'package:pacepulse/core/router/routes.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/features/paywall/data/entitlement_notifier.dart';
import 'package:pacepulse/features/paywall/domain/entitlement.dart';
import 'package:pacepulse/features/paywall/domain/paywall_copy.dart';
import 'package:pacepulse/features/paywall/domain/paywall_source.dart';
import 'package:pacepulse/features/paywall/presentation/paywall_placeholder_screen.dart';
import 'package:pacepulse/features/paywall/presentation/require_premium.dart';
import 'package:pacepulse/mock/repositories/mock_entitlement_notifier.dart';
import 'package:pacepulse/mock/world/mock_world.dart';

void main() {
  const openerPath = '/opener';

  late MockWorld world;
  late ProviderContainer container;
  // What requirePremium returned; stays null if it never completes.
  bool? result;
  late bool ran;
  // Test-owned switch that unmounts the opener while the paywall is up.
  late ValueNotifier<bool> openerShown;

  void seed({Duration latency = Duration.zero}) {
    world = MockWorld.seed(anchor: MockWorld.galleryAnchor, latency: latency);
    world.entitlement = Entitlement.free;
    container = ProviderContainer.test(
      overrides: [
        mockWorldProvider.overrideWithValue(world),
        entitlementProvider.overrideWith(MockEntitlementNotifier.new),
      ],
    );
  }

  setUp(() {
    seed();
    result = null;
    ran = false;
    openerShown = ValueNotifier(true);
    addTearDown(openerShown.dispose);
  });

  // The gate sits on a pushed screen, as in the flows that consume it.
  Future<GoRouter> runGatedAction(WidgetTester tester) async {
    final paywall = designedRoutes.singleWhere(
      (r) => r.path == Routes.paywallPath,
    );
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const Scaffold()),
        GoRoute(
          path: openerPath,
          builder: (context, state) => Scaffold(
            body: Center(
              child: ValueListenableBuilder<bool>(
                valueListenable: openerShown,
                builder: (context, shown, _) => shown
                    ? Consumer(
                        builder: (context, ref, _) => TextButton(
                          onPressed: () async {
                            final ok = await requirePremium(
                              context,
                              ref,
                              source: PaywallSource.stats,
                            );
                            result = ok;
                            if (ok) ran = true;
                          },
                          child: const Text('Gated action'),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        // Same page shape as app_router.dart builds for designed routes.
        GoRoute(
          path: paywall.path,
          redirect: paywall.redirect,
          pageBuilder: (context, state) => MaterialPage<void>(
            key: state.pageKey,
            fullscreenDialog: paywall.presentation == RoutePresentation.modal,
            child: paywall.builder!(context, state),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(theme: ppDarkTheme(), routerConfig: router),
      ),
    );
    router.push(openerPath);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gated action'));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('premium runs the action without opening the paywall', (
    tester,
  ) async {
    world.entitlement = Entitlement.premium;
    await runGatedAction(tester);

    expect(find.byType(PaywallPlaceholderScreen), findsNothing);
    expect(result, isTrue);
    expect(ran, isTrue);
  });

  testWidgets(
    'free opens the paywall; buying returns true and the action runs',
    (tester) async {
      await runGatedAction(tester);
      expect(find.byType(PaywallPlaceholderScreen), findsOneWidget);
      expect(ran, isFalse);

      await tester.tap(find.text(PaywallCopy.buy));
      await tester.pumpAndSettle();

      expect(find.byType(PaywallPlaceholderScreen), findsNothing);
      expect(result, isTrue);
      expect(ran, isTrue);
      expect(container.read(entitlementProvider), Entitlement.premium);
    },
  );

  testWidgets('closing with X returns false and the action does not run', (
    tester,
  ) async {
    await runGatedAction(tester);
    expect(find.byType(PaywallPlaceholderScreen), findsOneWidget);

    // Unmount the opener under the paywall: once the paywall returns,
    // any use of the opener's ref or context throws.
    openerShown.value = false;
    await tester.pump();
    expect(find.text('Gated action', skipOffstage: false), findsNothing);

    await tester.tap(find.bySemanticsLabel(CommonCopy.close));
    await tester.pumpAndSettle();

    expect(find.byType(PaywallPlaceholderScreen), findsNothing);
    expect(result, isFalse);
    expect(ran, isFalse);
    expect(container.read(entitlementProvider), Entitlement.free);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving with system back returns false and the action does not '
      'run', (tester) async {
    await runGatedAction(tester);
    expect(find.byType(PaywallPlaceholderScreen), findsOneWidget);

    openerShown.value = false;
    await tester.pump();
    expect(find.text('Gated action', skipOffstage: false), findsNothing);

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isTrue);
    expect(find.byType(PaywallPlaceholderScreen), findsNothing);
    expect(result, isFalse);
    expect(ran, isFalse);
    expect(container.read(entitlementProvider), Entitlement.free);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a purchase landing after X completes without popping the opener',
    (tester) async {
      seed(latency: const Duration(milliseconds: 200));
      final router = await runGatedAction(tester);

      await tester.tap(find.text(PaywallCopy.buy));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.bySemanticsLabel(CommonCopy.close));
      await tester.pump(const Duration(milliseconds: 100));
      // The purchase has landed while the paywall is still animating out.
      expect(world.entitlement, Entitlement.premium);
      expect(find.byType(PaywallPlaceholderScreen), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(PaywallPlaceholderScreen), findsNothing);
      expect(find.text('Gated action'), findsOneWidget);
      expect(router.state.uri.toString(), openerPath);
      expect(result, isFalse);
      expect(ran, isFalse);
      expect(container.read(entitlementProvider), Entitlement.premium);
      expect(tester.takeException(), isNull);
    },
  );
}
