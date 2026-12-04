import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';

Widget wrap(Widget child, {required bool dark}) {
  // Keyed per theme: a reused MaterialApp animates the theme change, and the
  // first frame would still show the other theme.
  return MaterialApp(
    key: ValueKey(dark),
    theme: ppLightTheme(),
    darkTheme: ppDarkTheme(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: Center(child: child)),
  );
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  testWidgets('every zone chip clears 4.5:1 in both themes', (tester) async {
    final failures = <String>[];
    for (final dark in [true, false]) {
      for (var zone = 1; zone <= 5; zone++) {
        await tester.pumpWidget(
            wrap(PPChip.hrZone(zone: zone, label: 'Z$zone'), dark: dark));
        final fill = (tester
                .widget<Container>(find.byKey(const Key('pp_chip_box')))
                .decoration! as BoxDecoration)
            .color!;
        final ink = tester.widget<Text>(find.text('Z$zone')).style!.color!;
        final ratio = _contrast(fill, ink);
        if (ratio < 4.5) {
          failures.add('${dark ? 'dark' : 'light'} z$zone: '
              '${ratio.toStringAsFixed(2)}');
        }
      }
    }
    expect(failures, isEmpty);
  });

  test('content on Ember stays slate', () {
    var emberZones = 0;
    for (final (pp, scheme) in [
      (PPColors.dark, ppDarkColorScheme),
      (PPColors.light, ppLightColorScheme),
    ]) {
      for (var i = 0; i < 5; i++) {
        if (pp.hrZones[i] != scheme.primary) continue;
        emberZones++;
        expect(pp.onHrZones[i], scheme.onPrimary, reason: 'zone ${i + 1}');
      }
    }
    expect(emberZones, greaterThan(0));
  });

  test('copyWith and lerp carry the zone inks', () {
    expect(PPColors.dark.lerp(PPColors.light, 1).onHrZones,
        PPColors.light.onHrZones);
    const x = Color(0xFF123456);
    expect(PPColors.dark.copyWith(onHrZone5: x).onHrZone5, x);
  });
}
