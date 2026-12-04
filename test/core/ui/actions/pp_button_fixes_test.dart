import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';

Widget wrap(Widget child, {bool dark = true}) {
  return MaterialApp(
    theme: ppLightTheme(),
    darkTheme: ppDarkTheme(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: Center(child: child)),
  );
}

BoxDecoration _decoOf(WidgetTester tester) {
  final box = tester.widget<AnimatedContainer>(
      find.byKey(const Key('pp_button_box')));
  return box.decoration! as BoxDecoration;
}

ThemeData _themeOf(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(PPButton)));

void main() {
  testWidgets('an sm button takes a tap 3 px above and below its box',
      (tester) async {
    var presses = 0;
    await tester.pumpWidget(wrap(PPButton(
        label: 'Connect',
        size: PPButtonSize.sm,
        onPressed: () => presses++)));
    final v = tester.getRect(find.byKey(const Key('pp_button_box')));

    await tester.tapAt(Offset(v.center.dx, v.bottom + 3));
    await tester.tapAt(Offset(v.center.dx, v.top - 3));
    await tester.pumpAndSettle();

    expect(presses, 2);
  });

  testWidgets(
      'the device tile Connect button takes a tap 3 px below its box, '
      'not the tile', (tester) async {
    var connects = 0;
    var tileTaps = 0;
    await tester.pumpWidget(wrap(PPDeviceTile(
      name: 'HRM',
      rssiDbm: -60,
      onConnect: () => connects++,
      onTap: () => tileTaps++,
    )));
    final v = tester.getRect(find.byKey(const Key('pp_button_box')));

    await tester.tapAt(Offset(v.center.dx, v.bottom + 3));
    await tester.pumpAndSettle();

    expect(connects, 1);
    expect(tileTaps, 0);
  });

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('a loading secondary button keeps its enabled colours ($mode)',
        (tester) async {
      await tester.pumpWidget(wrap(
          PPButton(
              label: 'Retry',
              variant: PPButtonVariant.secondary,
              loading: true,
              onPressed: () {}),
          dark: dark));
      final scheme = _themeOf(tester).colorScheme;

      expect(tester.widget<PPSpinner>(find.byType(PPSpinner)).color,
          scheme.onSurface);
      expect((_decoOf(tester).border! as Border).top.color, scheme.outline);
    });

    testWidgets('a loading ghost button keeps its accent colour ($mode)',
        (tester) async {
      await tester.pumpWidget(wrap(
          PPButton(
              label: 'Skip',
              variant: PPButtonVariant.ghost,
              loading: true,
              onPressed: () {}),
          dark: dark));
      final pp = _themeOf(tester).extension<PPColors>()!;

      expect(tester.widget<PPSpinner>(find.byType(PPSpinner)).color,
          pp.accentText);
    });

    testWidgets('disabled secondary and ghost keep the disabled palette ($mode)',
        (tester) async {
      await tester.pumpWidget(wrap(
          Column(mainAxisSize: MainAxisSize.min, children: const [
            PPButton(
                label: 'Secondary',
                variant: PPButtonVariant.secondary,
                onPressed: null),
            PPButton(
                label: 'Ghost',
                variant: PPButtonVariant.ghost,
                onPressed: null),
          ]),
          dark: dark));
      final theme = Theme.of(tester.element(find.byType(PPButton).first));
      final pp = theme.extension<PPColors>()!;

      expect(tester.widget<Text>(find.text('Secondary')).style!.color,
          pp.onSurfaceDisabled);
      final secondaryBox = tester.widget<AnimatedContainer>(
          find.byKey(const Key('pp_button_box')).first);
      expect(
          ((secondaryBox.decoration! as BoxDecoration).border! as Border)
              .top
              .color,
          theme.colorScheme.outlineVariant);
      expect(tester.widget<Text>(find.text('Ghost')).style!.color,
          pp.onSurfaceDisabled);
    });
  }
}
