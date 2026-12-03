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
    final name = dark ? 'dark' : 'light';
    final faint = dark
        ? PPColors.dark.onSurfaceFaint
        : PPColors.light.onSurfaceFaint;

    testWidgets('title is uppercased overline in faint ($name)', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const PPSectionHeader(title: 'June 2026'), dark: dark),
      );
      final t = tester.widget<Text>(find.text('JUNE 2026'));
      final ctx = tester.element(find.text('JUNE 2026'));
      expect(t.style!.fontSize, Theme.of(ctx).textTheme.labelSmall!.fontSize);
      expect(t.style!.color, faint);
    });

    testWidgets('trailing is mono 11 tabular faint, right-aligned ($name)', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 300,
            child: PPSectionHeader(
              title: 'June 2026',
              trailing: '9 workouts · 64.2 km',
            ),
          ),
          dark: dark,
        ),
      );
      final t = tester.widget<Text>(find.text('9 workouts · 64.2 km'));
      expect(t.style!.fontSize, 11);
      expect(
        t.style!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(t.style!.color, faint);
      expect(
        tester.getTopRight(find.text('9 workouts · 64.2 km')).dx,
        tester.getTopRight(find.byType(PPSectionHeader)).dx,
      );
    });

    testWidgets('busy shows a 14px faint spinner after the title ($name)', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const PPSectionHeader(title: 'Found nearby', busy: true),
          dark: dark,
        ),
      );
      expect(tester.getSize(find.byType(PPSpinner)), const Size(14, 14));
      expect(tester.widget<PPSpinner>(find.byType(PPSpinner)).color, faint);
      expect(
        tester.getTopLeft(find.byType(PPSpinner)).dx,
        closeTo(
          tester.getTopRight(find.text('FOUND NEARBY')).dx + PPSpacing.s2,
          0.5,
        ),
      );
    });
  }

  testWidgets('no spinner or trailing by default', (tester) async {
    await tester.pumpWidget(wrap(const PPSectionHeader(title: 'Requests')));
    expect(find.byType(PPSpinner), findsNothing);
  });

  for (final (name, header) in [
    ('title only', const PPSectionHeader(title: 'Requests · 1')),
    (
      'trailing',
      const PPSectionHeader(
        title: 'June 2026',
        trailing: '9 workouts · 64.2 km',
      ),
    ),
    ('busy', const PPSectionHeader(title: 'Found nearby', busy: true)),
  ]) {
    testWidgets('does not grow under a bounded parent ($name)', (tester) async {
      final (bounded, list) = await _boundedAndListHeights(tester, header);
      expect(bounded, list);
    });
  }
}
