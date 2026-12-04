import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';

Widget _wrap(Widget child, {bool dark = true}) {
  return MaterialApp(
    theme: ppLightTheme(),
    darkTheme: ppDarkTheme(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: Center(child: child)),
  );
}

PPButton _retryButton(WidgetTester tester) =>
    tester.widget<PPButton>(find.byType(PPButton));

void main() {
  for (final dark in [true, false]) {
    testWidgets('retrying: the retry button is loading and ignores taps '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        _wrap(
          PPErrorState(
            title: "Couldn't load history",
            body: 'Check your connection and try again.',
            onRetry: () => retries++,
            retrying: true,
          ),
          dark: dark,
        ),
      );
      expect(
        Theme.of(tester.element(find.byType(PPButton))).brightness,
        dark ? Brightness.dark : Brightness.light,
      );
      expect(_retryButton(tester).loading, isTrue);
      expect(find.byType(PPSpinner), findsOneWidget);
      expect(find.text('Try again'), findsNothing);

      await tester.tap(find.byType(PPButton));
      await tester.pump();
      expect(retries, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('by default the retry button is not loading', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      _wrap(
        PPErrorState(
          title: "Couldn't load history",
          body: 'Check your connection and try again.',
          onRetry: () => retries++,
        ),
      ),
    );
    expect(_retryButton(tester).loading, isFalse);
    expect(find.byType(PPSpinner), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(retries, 1);
  });
}
