import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';

Widget wrap(Widget child) {
  return MaterialApp(
    theme: ppLightTheme(),
    darkTheme: ppDarkTheme(),
    themeMode: ThemeMode.dark,
    home: Scaffold(body: Center(child: child)),
  );
}

BoxDecoration _decoOf(WidgetTester tester) {
  final box = tester.widget<AnimatedContainer>(
      find.byKey(const Key('pp_button_box')));
  return box.decoration! as BoxDecoration;
}

const _plus = Key('pp_stepper_plus');

double _scaleIn(WidgetTester tester, Finder owner) => tester
    .widget<AnimatedScale>(
        find.descendant(of: owner, matching: find.byType(AnimatedScale)))
    .scale;

double _plusScale(WidgetTester tester) => _scaleIn(tester, find.byKey(_plus));

Widget _holdStepper() => PPStepper(
      valueLabel: '5.00',
      unit: ' km',
      holdToRepeat: true,
      onIncrement: () {},
    );

void main() {
  testWidgets('the press scale holds past hold acceptance', (tester) async {
    await tester.pumpWidget(wrap(_holdStepper()));
    final g = await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    await tester.pump(PPMotion.fast);

    expect(_plusScale(tester), 0.97);
    await g.up();
  });

  testWidgets('release ends the hold scale', (tester) async {
    await tester.pumpWidget(wrap(_holdStepper()));
    final g = await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    await tester.pump(PPMotion.fast);
    await g.up();
    await tester.pump();

    expect(_plusScale(tester), 1.0);
  });

  testWidgets('a pointer cancel mid-hold ends the hold scale', (tester) async {
    await tester.pumpWidget(wrap(_holdStepper()));
    final g = await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    await tester.pump(PPMotion.fast);
    await g.cancel();
    await tester.pump();

    expect(_plusScale(tester), 1.0);
  });

  testWidgets('reaching a bound mid-hold releases the scale', (tester) async {
    var n = 0;
    late StateSetter setState;
    await tester.pumpWidget(wrap(StatefulBuilder(builder: (context, s) {
      setState = s;
      return PPStepper(
        valueLabel: '$n',
        unit: ' km',
        holdToRepeat: true,
        onIncrement: n < 3 ? () => setState(() => n++) : null,
      );
    })));
    final g = await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    // One pump per tick, so the rebuild with the null callback lands
    // between timer fires.
    for (var i = 0; i < 6 && n < 3; i++) {
      await tester.pump(PPMotion.fast);
    }
    await tester.pump();

    expect(n, 3);
    expect(_plusScale(tester), 1.0);
    expect(tester.takeException(), isNull);
    await g.up();
  });

  testWidgets('a hold-start-only caller releases on up', (tester) async {
    await tester.pumpWidget(wrap(PPPressable(
      onPressed: () {},
      onLongPressStart: () {},
      child: const SizedBox.square(dimension: 44),
    )));
    final g =
        await tester.startGesture(tester.getCenter(find.byType(PPPressable)));
    await tester.pump(kLongPressTimeout);
    await tester.pump();
    expect(_scaleIn(tester, find.byType(PPPressable)), 0.97);

    await g.up();
    await tester.pump();

    expect(_scaleIn(tester, find.byType(PPPressable)), 1.0);
  });

  testWidgets('a button turned loading mid-press releases cleanly',
      (tester) async {
    var loading = false;
    late StateSetter setState;
    await tester.pumpWidget(wrap(StatefulBuilder(builder: (context, s) {
      setState = s;
      return PPButton(
        label: 'Retry',
        variant: PPButtonVariant.secondary,
        loading: loading,
        onPressed: () {},
      );
    })));
    final g = await tester.startGesture(tester.getCenter(find.byType(PPButton)));
    await tester.pump();
    setState(() => loading = true);
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_scaleIn(tester, find.byType(PPButton)), 1.0);
    expect(_decoOf(tester).color, isNull);
    await g.up();
  });
}
