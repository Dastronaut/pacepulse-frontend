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

List<Widget> _boxes(int n) => [
  for (var i = 0; i < n; i++)
    const SizedBox(height: 60, child: SizedBox(width: 10)),
];

Widget _list({bool sticky = false, int bCount = 10, bool twoSections = true}) =>
    wrap(
      PPSectionedList(
        stickyHeaders: sticky,
        sections: [
          PPSection(title: 'A', children: _boxes(10)),
          if (twoSections) PPSection(title: 'B', children: _boxes(bCount)),
        ],
      ),
    );

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('renders sections in order with their headers', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      wrap(
        PPSectionedList(
          sections: [
            PPSection(title: 'A', children: _boxes(3)),
            PPSection(title: 'B', children: _boxes(3)),
          ],
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('A')).dy,
      lessThan(tester.getTopLeft(find.text('B')).dy),
    );
  });

  testWidgets('non-sticky header scrolls away', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_list());
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pump();
    expect(find.text('A').hitTestable(), findsNothing);
  });

  testWidgets('sticky header stays pinned while its section scrolls', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_list(sticky: true));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pump();
    expect(tester.getTopLeft(find.text('A')).dy, lessThan(24));
    expect(tester.getTopLeft(find.text('A')).dy, greaterThanOrEqualTo(0));
  });

  testWidgets("next section header pushes the previous one out", (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_list(sticky: true));
    // A: 10 x (60 + 12 gap) plus header; B's header reaches the top near here.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -760));
    await tester.pump();
    expect(tester.getTopLeft(find.text('B')).dy, lessThan(24));
    expect(tester.getTopLeft(find.text('B')).dy, greaterThanOrEqualTo(0));
    expect(find.text('A'), findsNothing);
  });

  testWidgets('short list with sticky headers: no exception', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      wrap(
        PPSectionedList(
          stickyHeaders: true,
          sections: [PPSection(title: 'A', children: _boxes(2))],
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets(
    'sticky list at the end of the scroll: no exception, one header',
    (tester) async {
      _phone(tester);
      await tester.pumpWidget(_list(sticky: true));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('B'), findsOneWidget);
    },
  );

  for (final dark in [true, false]) {
    testWidgets(
      'pinned header paints the canvas colour across the full width (${dark ? 'dark' : 'light'})',
      (tester) async {
        _phone(tester);
        await tester.pumpWidget(
          wrap(
            PPSectionedList(
              stickyHeaders: true,
              sections: [PPSection(title: 'A', children: _boxes(10))],
            ),
            dark: dark,
          ),
        );
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
        await tester.pump();
        final box = find
            .ancestor(of: find.text('A'), matching: find.byType(ColoredBox))
            .first;
        final ctx = tester.element(find.text('A'));
        expect(
          tester.widget<ColoredBox>(box).color,
          Theme.of(ctx).colorScheme.surface,
        );
        expect(tester.getSize(box).width, 360);
        expect(tester.getTopLeft(box).dx, 0);
      },
    );

    testWidgets(
      'non-sticky headers paint no canvas band (${dark ? 'dark' : 'light'})',
      (tester) async {
        _phone(tester);
        await tester.pumpWidget(
          wrap(
            PPSectionedList(
              sections: [
                PPSection(title: 'A', children: _boxes(3)),
                PPSection(title: 'B', children: _boxes(3)),
              ],
            ),
            dark: dark,
          ),
        );
        expect(find.text('A'), findsOneWidget);
        expect(find.text('B'), findsOneWidget);
        final surface = Theme.of(
          tester.element(find.text('A')),
        ).colorScheme.surface;
        expect(
          find.descendant(
            of: find.byType(PPSectionedList),
            matching: find.byWidgetPredicate(
              (w) => w is ColoredBox && w.color == surface,
            ),
          ),
          findsNothing,
        );
      },
    );
  }
}
