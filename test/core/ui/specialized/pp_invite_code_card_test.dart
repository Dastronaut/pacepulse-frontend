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

const _box = Key('pp_invite_code_card_box');

BoxDecoration _deco(WidgetTester t) =>
    t.widget<Container>(find.byKey(_box)).decoration! as BoxDecoration;

PPInviteCodeCard _card({
  String? title,
  VoidCallback? onCopy,
  VoidCallback? onShare,
}) => PPInviteCodeCard(
  code: 'PACE-4821',
  title: title,
  onCopy: onCopy,
  shareLabel: 'Share invite link',
  onShare: onShare,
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
  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;
    final pp = dark ? PPColors.dark : PPColors.light;

    testWidgets('card surface, radius and light-only shadow ($mode)', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(_card(), dark: dark));
      final d = _deco(tester);
      expect(d.color, scheme.surfaceContainerLow);
      expect(d.borderRadius, BorderRadius.circular(PPRadius.lg));
      expect(d.boxShadow, dark ? isNull : pp.shadow1);
      expect(
        tester.widget<Container>(find.byKey(_box)).padding,
        const EdgeInsets.all(PPSpacing.s5),
      );
    });

    testWidgets('code is mono-l w700 tabular, tracked ($mode)', (tester) async {
      await tester.pumpWidget(wrap(_card(), dark: dark));
      final s = tester.widget<Text>(find.text('PACE-4821')).style!;
      expect(s.fontSize, PPTextStyles.monoL.fontSize);
      expect(s.fontWeight, FontWeight.w700);
      expect(s.fontFeatures, ppTabularFigures);
      expect(s.color, scheme.onSurface);
      expect(s.letterSpacing, 0.08 * PPTextStyles.monoL.fontSize!);
    });

    testWidgets('title is uppercased labelSmall onSurfaceVariant ($mode)', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(_card(title: 'Invite code'), dark: dark));
      expect(find.text('Invite code'), findsNothing);
      final s = tester.widget<Text>(find.text('INVITE CODE')).style!;
      expect(s.color, scheme.onSurfaceVariant);
      expect(s.fontSize, 11);
    });
  }

  testWidgets('title optional; copy button and tappable code only when '
      'onCopy', (tester) async {
    await tester.pumpWidget(wrap(_card()));
    expect(find.byType(PPIconButton), findsNothing);
    expect(
      find.ancestor(
        of: find.text('PACE-4821'),
        matching: find.byType(PPPressable),
      ),
      findsNothing,
    );
    expect(find.text('INVITE CODE'), findsNothing);

    await tester.pumpWidget(wrap(_card(onCopy: () {})));
    expect(find.byType(PPIconButton), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('PACE-4821'),
        matching: find.byType(PPPressable),
      ),
      findsOneWidget,
    );
    final b = tester.widget<PPIconButton>(find.byType(PPIconButton));
    expect(b.icon, PPIcons.copy);
    expect(b.style, PPIconButtonStyle.tonalAccent);
    expect(b.semanticLabel, 'Copy code');
  });

  testWidgets('tapping the code or the copy button calls onCopy', (
    tester,
  ) async {
    var n = 0;
    await tester.pumpWidget(wrap(_card(onCopy: () => n++)));
    await tester.tap(find.text('PACE-4821'));
    await tester.pump();
    await tester.tap(find.byType(PPIconButton));
    await tester.pump();
    expect(n, 2);
  });

  testWidgets('a tap just above the code glyphs still copies', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(_card(onCopy: () => n++)));
    final code = tester.getRect(find.text('PACE-4821'));
    final row = tester.getRect(
      find.ancestor(of: find.text('PACE-4821'), matching: find.byType(Row)),
    );
    final tap = Offset(code.center.dx, code.top - 4);
    expect(row.contains(tap), isTrue);
    await tester.tapAt(tap);
    await tester.pump();
    expect(n, 1);
  });

  testWidgets('code scales down at 360dp x2.0: no overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrap(
        Padding(
          // The card sits inside the screen gutters: 320 px wide.
          padding: const EdgeInsets.symmetric(horizontal: PPSpacing.padScreen),
          child: PPInviteCodeCard(
            code: 'PACE-4821',
            onCopy: () {},
            shareLabel: 'Share',
          ),
        ),
        textScale: 2.0,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('share is a full-width secondary button', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(_card(onShare: () => n++)));
    final b = tester.widget<PPButton>(find.byType(PPButton));
    expect(b.label, 'Share invite link');
    expect(b.variant, PPButtonVariant.secondary);
    expect(b.fullWidth, isTrue);
    await tester.tap(find.byType(PPButton));
    expect(n, 1);
  });

  for (final title in [null, 'Invite code']) {
    for (final copy in [false, true]) {
      testWidgets('does not grow under a bounded parent '
          '(title: ${title != null}, onCopy: $copy)', (tester) async {
        final (bounded, list) = await _boundedAndListHeights(
          tester,
          _card(title: title, onCopy: copy ? () {} : null),
        );
        expect(bounded, list);
      });
    }
  }
}
