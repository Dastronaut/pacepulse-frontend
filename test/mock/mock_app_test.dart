import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pacepulse/core/domain/activity_aggregates.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';
import 'package:pacepulse/features/home/presentation/home_screen.dart';
import 'package:pacepulse/mock/mock_overrides.dart';
import 'package:pacepulse/mock/world/mock_world.dart';

void main() {
  testWidgets('Home shows MockWorld-derived data', (tester) async {
    final world = MockWorld.seed(
      anchor: MockWorld.galleryAnchor,
      latency: Duration.zero,
    );

    // Same tall surface as home_screen_test's pumpHome: content below
    // y=600 never mounts on the default one.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer.test(
      overrides: [...mockOverrides, mockWorldProvider.overrideWithValue(world)],
    );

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
    await tester.pump(PPMotion.deliberate);
    await tester.pump();

    // A populated Home captions the date, not a greeting; the name reaches
    // the screen as the avatar's label.
    expect(
      tester
          .widget<PPPressable>(find.byKey(const Key('home_avatar')))
          .semanticLabel,
      world.self.firstName,
    );

    final week = ActivityAggregates.weekDistance(
      world.activities,
      world.anchor,
    );
    expect(
      tester.widget<PPStatTile>(find.byKey(const Key('home_week_tile'))).value,
      week.km.toStringAsFixed(1),
    );
  });
}
