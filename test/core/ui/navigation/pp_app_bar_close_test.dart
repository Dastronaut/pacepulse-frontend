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
    testWidgets('standard + onClose (${dark ? 'dark' : 'light'}): leading X, no back chevron, tap closes',
        (tester) async {
      var closed = 0;
      await tester.pumpWidget(wrap(
          PPAppBar.standard(title: 'Start workout', onClose: () => closed++),
          dark: dark));
      expect(find.byIcon(PPIcons.chevronLeft), findsNothing);
      final x = find.byIcon(PPIcons.x);
      expect(tester.getCenter(x).dx,
          lessThan(tester.getCenter(find.text('Start workout')).dx));
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      expect(tester.getSize(find.byKey(const Key('pp_icon_button_box'))),
          const Size(44, 44));
      await tester.tap(x);
      expect(closed, 1);
    });
  }

  test('standard rejects both onBack and onClose', () {
    expect(() => PPAppBar.standard(title: 't', onBack: () {}, onClose: () {}),
        throwsAssertionError);
  });
}
