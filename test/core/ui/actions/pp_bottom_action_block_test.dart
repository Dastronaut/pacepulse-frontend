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

Widget _block({
  VoidCallback? onPrimary,
  String? caption,
  Widget? secondary,
  PPButtonSize size = PPButtonSize.lg,
  bool dark = true,
}) => wrap(
  SizedBox(
    width: 320,
    child: PPBottomActionBlock(
      key: const Key('block'),
      primaryLabel: 'Start run',
      onPrimary: onPrimary,
      primarySize: size,
      caption: caption,
      secondary: secondary,
    ),
  ),
  dark: dark,
);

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
  testWidgets('primary is a full-width lg button', (tester) async {
    await tester.pumpWidget(_block(onPrimary: () {}));
    final visual = find.descendant(
      of: find.byType(PPButton),
      matching: find.byKey(const Key('pp_button_box')),
    );
    expect(tester.getSize(visual).height, PPButtonSize.lg.height);
    expect(
      tester.getSize(find.byType(PPButton)).width,
      tester.getSize(find.byKey(const Key('block'))).width,
    );
  });

  testWidgets('primarySize md gives a 44 px visual', (tester) async {
    await tester.pumpWidget(_block(onPrimary: () {}, size: PPButtonSize.md));
    expect(
      tester.getSize(find.byKey(const Key('pp_button_box'))).height,
      PPButtonSize.md.height,
    );
  });

  for (final dark in [true, false]) {
    testWidgets('caption is centred faint labelMedium (dark=$dark)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _block(onPrimary: () {}, caption: 'Starts soon', dark: dark),
      );
      final t = tester.widget<Text>(find.text('Starts soon'));
      final ctx = tester.element(find.text('Starts soon'));
      expect(t.textAlign, TextAlign.center);
      expect(t.style!.fontSize, Theme.of(ctx).textTheme.labelMedium!.fontSize);
      expect(
        t.style!.color,
        (dark ? PPColors.dark : PPColors.light).onSurfaceFaint,
      );
    });
  }

  testWidgets('caption sits PPSpacing.s2 below the primary', (tester) async {
    await tester.pumpWidget(_block(onPrimary: () {}, caption: 'Starts soon'));
    final gap =
        tester.getTopLeft(find.text('Starts soon')).dy -
        tester.getBottomLeft(find.byType(PPButton)).dy;
    expect(gap, PPSpacing.s2);
  });

  testWidgets('secondary renders below the primary', (tester) async {
    await tester.pumpWidget(
      _block(
        onPrimary: () {},
        secondary: const SizedBox(key: Key('sec'), height: 20),
      ),
    );
    final secTop = tester.getTopLeft(find.byKey(const Key('sec'))).dy;
    final primaryBottom = tester.getBottomLeft(find.byType(PPButton)).dy;
    expect(secTop, primaryBottom + PPSpacing.s2);
  });

  testWidgets('null onPrimary disables the primary', (tester) async {
    await tester.pumpWidget(_block());
    await tester.tap(find.text('Start run'), warnIfMissed: false);
    await tester.pump();
    expect(tester.widget<PPButton>(find.byType(PPButton)).onPressed, isNull);
  });

  testWidgets('tap fires onPrimary', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_block(onPrimary: () => taps++));
    await tester.tap(find.text('Start run'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  for (final (name, block) in [
    (
      'caption',
      PPBottomActionBlock(
        primaryLabel: 'Start run',
        onPrimary: () {},
        caption: 'Starts with a 3-2-1 countdown',
      ),
    ),
    (
      'secondary',
      PPBottomActionBlock(
        primaryLabel: 'Apply filters',
        primarySize: PPButtonSize.md,
        onPrimary: () {},
        secondary: PPButton(
          label: 'Reset',
          variant: PPButtonVariant.ghost,
          onPressed: () {},
          fullWidth: true,
        ),
      ),
    ),
  ]) {
    testWidgets('does not grow under a bounded parent ($name)', (tester) async {
      final (bounded, list) = await _boundedAndListHeights(tester, block);
      expect(bounded, list);
    });
  }
}
