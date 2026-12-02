import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/router/app_router.dart';
import 'package:pacepulse/core/router/designed_routes.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/dev/gallery/gallery.dart';
import 'package:pacepulse/mock/mock_overrides.dart';
import 'package:pacepulse/mock/world/mock_world.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the Routes page opens every designed route', (tester) async {
    // The gallery lists are lazy; a tall surface lays out the index and
    // every route tile without scrolling.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer.test(
      overrides: [
        ...mockOverrides,
        mockWorldProvider.overrideWithValue(
          MockWorld.seed(
            anchor: MockWorld.galleryAnchor,
            latency: Duration.zero,
          ),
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

    router.go(GalleryScreen.path);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Routes'));
    await tester.pumpAndSettle();

    for (final entry in designedRoutes) {
      await tester.tap(find.byKey(ValueKey(entry.sample)));
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), entry.sample);
      // An unmatched location renders go_router's error page without
      // throwing, so the matched pattern proves the sample hit its route.
      expect(router.state.fullPath, entry.path, reason: entry.sample);
      expect(tester.takeException(), isNull, reason: entry.sample);
      router.pop();
      await tester.pumpAndSettle();
    }
  });
}
