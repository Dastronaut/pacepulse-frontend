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

void main() {
  testWidgets('long-press start then end fire in order', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(wrap(PPPressable(
      onPressed: () => log.add('tap'),
      onLongPressStart: () => log.add('start'),
      onLongPressEnd: () => log.add('end'),
      child: const SizedBox(width: 44, height: 44),
    )));
    final g =
        await tester.startGesture(tester.getCenter(find.byType(PPPressable)));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await g.up();
    expect(log, ['start', 'end']);
  });

  testWidgets('disabled pressable ignores long-press callbacks',
      (tester) async {
    final log = <String>[];
    await tester.pumpWidget(wrap(PPPressable(
      enabled: false,
      onPressed: () => log.add('tap'),
      onLongPressStart: () => log.add('start'),
      onLongPressEnd: () => log.add('end'),
      child: const SizedBox(width: 44, height: 44),
    )));
    final g =
        await tester.startGesture(tester.getCenter(find.byType(PPPressable)));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await g.up();
    expect(log, isEmpty);
  });

  testWidgets('cancel after acceptance fires onLongPressCancel, not end',
      (tester) async {
    final log = <String>[];
    await tester.pumpWidget(wrap(PPPressable(
      onPressed: () => log.add('tap'),
      onLongPressStart: () => log.add('start'),
      onLongPressEnd: () => log.add('end'),
      onLongPressCancel: () => log.add('cancel'),
      child: const SizedBox(width: 44, height: 44),
    )));
    final g =
        await tester.startGesture(tester.getCenter(find.byType(PPPressable)));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await g.cancel();
    expect(log, ['start', 'cancel']);
  });

  testWidgets('disabled pressable ignores onLongPressCancel', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(wrap(PPPressable(
      enabled: false,
      onPressed: () {},
      onLongPressCancel: () => log.add('cancel'),
      child: const SizedBox(width: 44, height: 44),
    )));
    final g =
        await tester.startGesture(tester.getCenter(find.byType(PPPressable)));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await g.cancel();
    expect(log, isEmpty);
  });
}
