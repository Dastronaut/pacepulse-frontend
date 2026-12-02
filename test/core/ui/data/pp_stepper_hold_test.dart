import 'package:flutter/gestures.dart';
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

const _plus = Key('pp_stepper_plus');

void main() {
  testWidgets('hold fires at long-press, then every 140 ms, stops on release',
      (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(PPStepper(
      valueLabel: '5.00',
      unit: ' km',
      holdToRepeat: true,
      onIncrement: () => n++,
    )));
    final g = await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    expect(n, 1);
    await tester.pump(PPMotion.fast * 3);
    expect(n, 4);
    await g.up();
    await tester.pump(PPMotion.fast * 3);
    expect(n, 4);
  });

  testWidgets('repeat stops when the callback turns null mid-hold',
      (tester) async {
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
    // One pump per tick: a single long pump fires every timer before the
    // rebuild that would hand _Circle its null callback.
    for (var i = 0; i < 6; i++) {
      await tester.pump(PPMotion.fast);
    }
    expect(n, 3);
    expect(tester.takeException(), isNull);
    await g.up();
    await tester.pump();
    expect(n, 3);
  });

  testWidgets('disposing mid-hold cancels the repeat', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(PPStepper(
      valueLabel: '5.00',
      unit: ' km',
      holdToRepeat: true,
      onIncrement: () => n++,
    )));
    await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    final atDispose = n;
    await tester.pumpWidget(wrap(const SizedBox()));
    await tester.pump(PPMotion.fast * 5);
    expect(n, atDispose);
    expect(tester.takeException(), isNull);
  });

  testWidgets('default stepper: a long hold is still one tap', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(PPStepper(
      valueLabel: '5.00',
      unit: ' km',
      onIncrement: () => n++,
    )));
    final g = await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout * 2);
    await g.up();
    await tester.pump();
    expect(n, 1);
  });

  testWidgets('pointer cancel mid-hold stops the repeat', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(PPStepper(
      valueLabel: '5.00',
      unit: ' km',
      holdToRepeat: true,
      onIncrement: () => n++,
    )));
    final g = await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    expect(n, 1);
    await g.cancel();
    await tester.pump(PPMotion.fast * 3);
    expect(n, 1);
  });

  testWidgets('holdToRepeat flipping false mid-hold stops the repeat',
      (tester) async {
    var n = 0;
    late StateSetter setState;
    var hold = true;
    await tester.pumpWidget(wrap(StatefulBuilder(builder: (context, s) {
      setState = s;
      return PPStepper(
        valueLabel: '5.00',
        unit: ' km',
        holdToRepeat: hold,
        onIncrement: () => n++,
      );
    })));
    await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    expect(n, 1);
    setState(() => hold = false);
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(PPMotion.fast);
    }
    expect(n, 1);
  });

  testWidgets('pushing a route mid-hold stops the repeat', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(PPStepper(
      valueLabel: '5.00',
      unit: ' km',
      holdToRepeat: true,
      onIncrement: () => n++,
    )));
    await tester.startGesture(tester.getCenter(find.byKey(_plus)));
    await tester.pump(kLongPressTimeout);
    expect(n, 1);
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(builder: (_) => const SizedBox()));
    await tester.pump();
    final atPush = n;
    await tester.pump(PPMotion.fast * 3);
    expect(n, atPush);
  });
}
