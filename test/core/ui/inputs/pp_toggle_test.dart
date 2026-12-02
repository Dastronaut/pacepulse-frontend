import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';

Widget wrap(Widget child,
    {bool dark = true, bool reducedMotion = false, double textScale = 1.0}) {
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

void main() {
  testWidgets('standalone toggle reports the flipped value', (tester) async {
    bool? got;
    await tester.pumpWidget(wrap(PPToggle(
        value: false,
        onChanged: (v) => got = v,
        semanticLabel: 'Only personal records')));
    await tester.tap(find.byType(PPToggle));
    expect(got, isTrue);
  });

  testWidgets('hit area reaches 44 px though the track is 32 tall',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(wrap(PPToggle(value: false, onChanged: (_) => taps++)));
    await tester.tapAt(
        tester.getCenter(find.byType(PPToggle)) + const Offset(0, 18));
    expect(taps, 1);
  });

  testWidgets('hit area reaches 44 px inside a 32 px Row', (tester) async {
    var taps = 0;
    await tester.pumpWidget(wrap(Row(mainAxisSize: MainAxisSize.min, children: [
      const Text('Only personal records'),
      PPToggle(value: false, onChanged: (_) => taps++),
    ])));
    await tester.tapAt(
        tester.getCenter(find.byType(PPToggle)) + const Offset(0, 18));
    expect(taps, 1);
  });

  for (final dark in [true, false]) {
    testWidgets('colours (${dark ? 'dark' : 'light'})', (tester) async {
      final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;
      for (final on in [true, false]) {
        await tester.pumpWidget(wrap(PPToggle(value: on), dark: dark));
        await tester.pumpAndSettle();
        final track = tester
            .widget<AnimatedContainer>(find.byKey(const Key('pp_toggle_track')))
            .decoration! as BoxDecoration;
        final knob = tester
            .widget<Container>(find.descendant(
                of: find.byType(AnimatedAlign),
                matching: find.byType(Container)))
            .decoration! as BoxDecoration;
        expect(track.color, on ? scheme.primary : scheme.outline);
        expect(knob.color, on ? scheme.onPrimary : scheme.onSurfaceVariant);
      }
    });
  }

  testWidgets('announces toggled state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(wrap(
        PPToggle(value: true, onChanged: (_) {}, semanticLabel: 'PRs only')));
    expect(
      tester.getSemantics(find.bySemanticsLabel('PRs only')),
      matchesSemantics(
        label: 'PRs only',
        isButton: true,
        hasTapAction: true,
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('reduced motion: zero-duration track and knob', (tester) async {
    await tester.pumpWidget(
        wrap(const PPToggle(value: true), reducedMotion: true));
    expect(
        tester
            .widget<AnimatedContainer>(find.byKey(const Key('pp_toggle_track')))
            .duration,
        Duration.zero);
    expect(tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).duration,
        Duration.zero);
  });

  testWidgets('settings group: custom divider inset applies',
      (tester) async {
    await tester.pumpWidget(wrap(PPSettingsGroup(dividerInset: 16, children: [
      PPSettingsRow.plain(icon: PPIcons.bell, title: 'A', onTap: () {}),
      PPSettingsRow.plain(icon: PPIcons.bell, title: 'B', onTap: () {}),
    ])));
    expect(
        tester
            .widget<Padding>(find.byKey(const Key('pp_settings_divider_1')))
            .padding,
        const EdgeInsets.only(left: 16));
  });
}
