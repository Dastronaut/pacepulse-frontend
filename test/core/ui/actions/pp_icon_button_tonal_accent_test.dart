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
  for (final dark in [true, false]) {
    testWidgets(
        'tonalAccent (${dark ? 'dark' : 'light'}): sheet fill, no shadow, accent icon',
        (tester) async {
      await tester.pumpWidget(wrap(
          PPIconButton(
              icon: PPIcons.zap,
              style: PPIconButtonStyle.tonalAccent,
              onPressed: () {}),
          dark: dark));
      final pp = dark ? PPColors.dark : PPColors.light;
      final d = tester
          .widget<AnimatedContainer>(find.byKey(const Key('pp_icon_button_box')))
          .decoration! as BoxDecoration;
      expect(
          d.color,
          dark
              ? ppDarkColorScheme.surfaceContainerHigh
              : ppLightColorScheme.surfaceContainer);
      expect(d.boxShadow, isNull);
      expect(tester.widget<PPIcon>(find.byType(PPIcon)).color, pp.accentText);
      expect(tester.getSize(find.byKey(const Key('pp_icon_button_box'))),
          const Size(44, 44));
    });
  }

  testWidgets('tonalAccent disabled: disabled icon colour', (tester) async {
    await tester.pumpWidget(wrap(const PPIconButton(
        icon: PPIcons.zap, style: PPIconButtonStyle.tonalAccent)));
    expect(tester.widget<PPIcon>(find.byType(PPIcon)).color,
        PPColors.dark.onSurfaceDisabled);
  });
}
