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

const _probe = Key('probe');

/// [w]'s height under a bounded-but-loose parent, then in a ListView.
Future<(double, double)> _boundedAndListHeights(
  WidgetTester tester,
  Widget w,
) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final probe = SizedBox(key: _probe, width: 360, child: w);
  // Text first laid out before a GoogleFonts face loads keeps the fallback
  // metrics, so warm up; each measured host then inflates fresh text.
  await tester.pumpWidget(wrap(probe));
  await tester.pump();
  Future<double> heightIn(Widget host) async {
    await tester.pumpWidget(wrap(host));
    return tester.getSize(find.byKey(_probe)).height;
  }

  final bounded = await heightIn(
    Align(alignment: Alignment.bottomCenter, child: probe),
  );
  return (bounded, await heightIn(ListView(children: [probe])));
}

void main() {
  for (final dark in [true, false]) {
    testWidgets('label is labelMedium onSurfaceVariant (dark=$dark)', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const PPFieldLabel(text: 'Type'), dark: dark),
      );
      final ctx = tester.element(find.byType(PPFieldLabel));
      final theme = Theme.of(ctx);
      final style = tester.widget<Text>(find.text('Type')).style!;
      expect(style.fontSize, theme.textTheme.labelMedium!.fontSize);
      expect(style.color, theme.colorScheme.onSurfaceVariant);
    });
  }

  testWidgets('does not grow under a bounded parent', (tester) async {
    final (bounded, list) = await _boundedAndListHeights(
      tester,
      const PPFieldLabel(text: 'Type'),
    );
    expect(bounded, list);
  });
}
