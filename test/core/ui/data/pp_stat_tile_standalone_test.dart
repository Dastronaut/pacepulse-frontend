import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';

Widget wrap(
  Widget child, {
  bool dark = true,
  bool reducedMotion = false,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: ppLightTheme(),
    darkTheme: ppDarkTheme(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    builder: (context, w) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reducedMotion,
        textScaler: TextScaler.linear(textScale),
      ),
      child: w!,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

BoxDecoration _box(WidgetTester t) =>
    t.widget<Container>(find.byKey(const Key('pp_stat_tile_box'))).decoration!
        as BoxDecoration;

void main() {
  testWidgets(
    'standalone (dark): card surface, md radius, 12/16 padding, no shadow',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          const PPStatTile(
            label: 'Distance',
            value: '5.21',
            unit: 'km',
            surface: PPStatTileSurface.standalone,
          ),
        ),
      );
      expect(_box(tester).color, ppDarkColorScheme.surfaceContainerLow);
      expect(_box(tester).boxShadow, isNull);
      expect(_box(tester).borderRadius, BorderRadius.circular(PPRadius.md));
      expect(
        tester
            .widget<Container>(find.byKey(const Key('pp_stat_tile_box')))
            .padding,
        const EdgeInsets.symmetric(
          vertical: PPSpacing.s3,
          horizontal: PPSpacing.s4,
        ),
      );
    },
  );

  testWidgets('standalone (light) adds shadow1', (tester) async {
    await tester.pumpWidget(
      wrap(
        const PPStatTile(
          label: 'Distance',
          value: '5.21',
          surface: PPStatTileSurface.standalone,
        ),
        dark: false,
      ),
    );
    expect(_box(tester).color, ppLightColorScheme.surfaceContainerLow);
    expect(_box(tester).boxShadow, PPColors.light.shadow1);
  });

  testWidgets('iconless tile draws no icon', (tester) async {
    await tester.pumpWidget(
      wrap(const PPStatTile(label: 'Time', value: '28:41')),
    );
    expect(find.byType(PPIcon), findsNothing);
  });

  testWidgets('icon tile still draws its icon', (tester) async {
    await tester.pumpWidget(
      wrap(
        const PPStatTile(icon: PPIcons.flame, label: 'Calories', value: '486'),
      ),
    );
    expect(find.byType(PPIcon), findsOneWidget);
  });

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    final pp = dark ? PPColors.dark : PPColors.light;
    final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;

    testWidgets(
      'standalone value is h2 with tabular figures; accentValue uses accentText ($mode)',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const PPStatTile(
              label: 'Avg pace',
              value: '5:31',
              unit: '/km',
              surface: PPStatTileSurface.standalone,
              accentValue: true,
            ),
            dark: dark,
          ),
        );
        final s = tester.widget<Text>(find.text('5:31')).style!;
        expect(
          s.fontSize,
          (dark ? ppDarkTheme() : ppLightTheme())
              .textTheme
              .headlineMedium!
              .fontSize,
        );
        expect(s.fontFeatures, contains(const FontFeature.tabularFigures()));
        expect(s.color, pp.accentText);
      },
    );

    testWidgets('loss tone is error; negative stays warning ($mode)', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const Column(
            children: [
              PPStatTile(
                label: 'Elevation',
                value: '1,240',
                sub: '▼ 6% vs May',
                subTone: PPStatTone.loss,
              ),
              PPStatTile(
                label: 'HR',
                value: '54',
                sub: '▲ up',
                subTone: PPStatTone.negative,
              ),
            ],
          ),
          dark: dark,
        ),
      );
      expect(
        tester.widget<Text>(find.text('▼ 6% vs May')).style!.color,
        scheme.error,
      );
      expect(tester.widget<Text>(find.text('▲ up')).style!.color, pp.warning);
    });
  }

  testWidgets('value has no explicit colour without accentValue', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const PPStatTile(
          label: 'Distance',
          value: '5.21',
          surface: PPStatTileSurface.standalone,
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('5.21')).style!.color,
      ppDarkTheme().textTheme.headlineMedium!.color,
    );
  });

  testWidgets('standalone sub is mono 11 with tabular figures', (tester) async {
    await tester.pumpWidget(
      wrap(
        const PPStatTile(
          label: 'Distance',
          value: '142.6',
          sub: '▲ 8% vs May',
          subTone: PPStatTone.positive,
          surface: PPStatTileSurface.standalone,
        ),
      ),
    );
    final s = tester.widget<Text>(find.text('▲ 8% vs May')).style!;
    expect([s.fontFamily, s.fontSize], [PPTextStyles.monoS.fontFamily, 11]);
    expect(s.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('standalone value row scales down in a 156 px cell at x1.3',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          width: 156,
          child: PPStatTile(
            label: 'Distance',
            value: '142.6',
            unit: 'km',
            surface: PPStatTileSurface.standalone,
          ),
        ),
        textScale: 1.3,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
