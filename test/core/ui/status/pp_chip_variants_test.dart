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

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<Container>(find.byKey(const Key('pp_chip_box'))).decoration!
        as BoxDecoration;

EdgeInsetsGeometry? _padding(WidgetTester tester) =>
    tester.widget<Container>(find.byKey(const Key('pp_chip_box'))).padding;

void main() {
  for (final dark in [true, false]) {
    final pp = dark ? PPColors.dark : PPColors.light;
    final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;
    final mode = dark ? 'dark' : 'light';

    testWidgets('warning ($mode): container pair, 5/14 padding, icon in fg', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const PPChip(
            label: 'Paused',
            variant: PPChipVariant.warning,
            icon: PPIcons.pause,
          ),
          dark: dark,
        ),
      );
      expect(_deco(tester).color, pp.warningContainer);
      expect(
        _padding(tester),
        const EdgeInsets.symmetric(vertical: 5, horizontal: 14),
      );
      expect(
        tester.widget<Text>(find.text('PAUSED')).style!.color,
        pp.onWarningContainer,
      );
      expect(
        tester.widget<PPIcon>(find.byType(PPIcon)).color,
        pp.onWarningContainer,
      );
    });

    testWidgets('neutral ($mode): container, onSurfaceVariant, 4/12', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const PPChip(label: 'Sun 9:00', variant: PPChipVariant.neutral),
          dark: dark,
        ),
      );
      expect(
        _deco(tester).color,
        dark ? scheme.surfaceContainerHigh : scheme.surfaceContainer,
      );
      if (!dark) {
        expect(_deco(tester).color, isNot(scheme.surfaceContainerLow));
      }
      expect(
        _padding(tester),
        const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      );
      expect(
        tester.widget<Text>(find.text('SUN 9:00')).style!.color,
        scheme.onSurfaceVariant,
      );
    });

    testWidgets('newItem ($mode): primary bg, onPrimary 10px w700 tracked', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const PPChip(label: 'New', variant: PPChipVariant.newItem),
          dark: dark,
        ),
      );
      expect(_deco(tester).color, scheme.primary);
      expect(
        _padding(tester),
        const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      );
      final s = tester.widget<Text>(find.text('NEW')).style!;
      expect(
        [s.color, s.fontSize, s.fontWeight, s.letterSpacing],
        [scheme.onPrimary, 10, FontWeight.w700, 0.6],
      );
    });

    testWidgets('notSynced ($mode): no container, faint cloud-off, case kept', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const PPChip(label: 'not synced', variant: PPChipVariant.notSynced),
          dark: dark,
        ),
      );
      expect(tester.widget(find.byKey(const Key('pp_chip_box'))), isA<Row>());
      expect(find.text('not synced'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('not synced')).style!.color,
        pp.onSurfaceFaint,
      );
      final icon = tester.widget<PPIcon>(find.byType(PPIcon));
      expect([icon.icon, icon.color], [PPIcons.cloudOff, pp.onSurfaceFaint]);
    });

    testWidgets('hrZone ($mode): zone colour, zone ink text, case kept', (
      tester,
    ) async {
      for (var zone = 1; zone <= 5; zone++) {
        await tester.pumpWidget(
          wrap(
            PPChip.hrZone(zone: zone, label: 'Zone $zone · threshold'),
            dark: dark,
          ),
        );
        expect(_deco(tester).color, pp.hrZones[zone - 1]);
        expect(
          _padding(tester),
          const EdgeInsets.symmetric(vertical: 4, horizontal: 14),
        );
        expect(
          tester.widget<Text>(find.text('Zone $zone · threshold')).style!.color,
          pp.onHrZones[zone - 1],
        );
      }
    });
  }

  test('hrZone rejects zones outside 1-5', () {
    // no `const`: the assert must run at runtime
    expect(() => PPChip.hrZone(zone: 0, label: 'Z0'), throwsAssertionError);
    expect(() => PPChip.hrZone(zone: 6, label: 'Z6'), throwsAssertionError);
  });

  testWidgets('zoneless hrZone variant fails loudly in build', (tester) async {
    await tester.pumpWidget(
      wrap(PPChip(label: 'Z', variant: PPChipVariant.hrZone)),
    );
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('new variants use tabular figures', (tester) async {
    for (final chip in [
      PPChip.hrZone(zone: 4, label: 'Z4'),
      const PPChip(label: 'Z4', variant: PPChipVariant.warning),
      const PPChip(label: 'Z4', variant: PPChipVariant.neutral),
      const PPChip(label: 'Z4', variant: PPChipVariant.newItem),
      const PPChip(label: 'Z4', variant: PPChipVariant.notSynced),
    ]) {
      await tester.pumpWidget(wrap(chip));
      final t = tester.widget<Text>(
        find.textContaining(RegExp('Z4', caseSensitive: false)),
      );
      expect(
        t.style!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    }
  });

  testWidgets('tappable new variants reach 44 px alone', (tester) async {
    for (final mk in <PPChip Function(VoidCallback)>[
      (t) => PPChip(label: 'New', variant: PPChipVariant.newItem, onTap: t),
      (t) =>
          PPChip(label: 'not synced', variant: PPChipVariant.notSynced, onTap: t),
      (t) => PPChip.hrZone(zone: 4, label: 'Z4', onTap: t),
    ]) {
      var taps = 0;
      await tester.pumpWidget(wrap(mk(() => taps++)));
      await tester.tapAt(
          tester.getCenter(find.byType(PPChip)) + const Offset(0, 20));
      expect(taps, 1);
    }
  });

  test(
    'icon registry includes cloudOff',
    () => expect(PPIcons.all, contains(PPIcons.cloudOff)),
  );
}
