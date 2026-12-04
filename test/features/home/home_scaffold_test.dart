import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pacepulse/core/presentation/async_content_scaffold.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';
import 'package:pacepulse/features/home/data/home_repository_provider.dart';
import 'package:pacepulse/features/home/domain/home_copy.dart';
import 'package:pacepulse/features/home/domain/home_repository.dart';
import 'package:pacepulse/features/home/domain/home_summary.dart';
import 'package:pacepulse/features/home/presentation/home_screen.dart';
import 'package:pacepulse/mock/repositories/stub_home_repository.dart';

Future<void> pumpHome(
  WidgetTester tester, {
  HomeRepository repo = const StubHomeRepository(latency: Duration.zero),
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
  testWidgets('Home renders on AsyncContentScaffold', (tester) async {
    await pumpHome(tester);
    await tester.pump(PPMotion.deliberate);

    expect(find.byType(AsyncContentScaffold<HomeSummary>), findsOneWidget);
  });

  testWidgets('a failed refresh from the error state stays silent', (
    tester,
  ) async {
    await pumpHome(
      tester,
      repo: StubHomeRepository(
        latency: Duration.zero,
        failWith: StateError('x'),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(PPMotion.deliberate);
    expect(find.byType(PPErrorState), findsOneWidget);

    tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show();
    await tester.pump(Duration.zero);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(Duration.zero);

    expect(find.text(HomeCopy.refreshFailed), findsNothing);

    await tester.pump(const Duration(seconds: 5));
  });
}
