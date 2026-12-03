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

Widget _layout({double bodyHeight = 100}) => wrap(
  SizedBox(
    width: 360,
    height: 640,
    child: PPPinnedFooterLayout(
      body: SizedBox(key: const Key('body'), height: bodyHeight),
      footer: const SizedBox(key: Key('footer'), height: 48),
    ),
  ),
);

void main() {
  testWidgets('footer is pinned with 28px bottom pad', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_layout());
    expect(tester.getBottomLeft(find.byKey(const Key('footer'))).dy, 640 - 28);
  });

  testWidgets('tall body scrolls; footer stays put', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_layout(bodyHeight: 2000));
    final footerBefore = tester.getTopLeft(find.byKey(const Key('footer')));
    final bodyBefore = tester.getTopLeft(find.byKey(const Key('body'))).dy;
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const Key('body'))).dy,
      lessThan(bodyBefore),
    );
    expect(tester.getTopLeft(find.byKey(const Key('footer'))), footerBefore);
    expect(tester.getBottomLeft(find.byKey(const Key('footer'))).dy, 640 - 28);
    expect(tester.takeException(), isNull);
  });

  testWidgets('side and top footer padding are 20/16', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_layout());
    final footer = find.byKey(const Key('footer'));
    expect(tester.getTopLeft(footer).dx, PPSpacing.s5);
    expect(tester.getTopRight(footer).dx, 360 - PPSpacing.s5);
    final scrollBottom = tester
        .getBottomLeft(find.byType(SingleChildScrollView))
        .dy;
    expect(tester.getTopLeft(footer).dy - scrollBottom, PPSpacing.s4);
  });

  testWidgets('body has top 12 and side 20 padding', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_layout());
    final body = tester.getTopLeft(find.byKey(const Key('body')));
    expect(body.dx, PPSpacing.s5);
    expect(body.dy, PPSpacing.s3);
  });
}
