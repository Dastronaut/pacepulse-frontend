import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

const _items = [
  PPStatStripItem(label: 'Time', value: '12:24'),
  PPStatStripItem(label: 'Dist', value: '2.31'),
  PPStatStripItem(label: 'Pace', value: '5:08'),
  PPStatStripItem(label: 'Leader', value: '+0:04', accent: true),
];

const _cell = Key('pp_stat_strip_cell');
const _box = Key('pp_stat_strip_box');
final _divider = find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('pp_stat_strip_divider'),
);

TextStyle _style(WidgetTester t, String text) =>
    t.widget<Text>(find.text(text)).style!;

BoxDecoration _deco(WidgetTester t) =>
    t.widget<Container>(find.byKey(_box)).decoration! as BoxDecoration;

// Edge-inclusive containment; the epsilon absorbs FittedBox scale rounding.
bool _inside(Rect inner, Rect outer) =>
    inner.left >= outer.left - 0.01 &&
    inner.top >= outer.top - 0.01 &&
    inner.right <= outer.right + 0.01 &&
    inner.bottom <= outer.bottom + 0.01;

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

    testWidgets(
      'plain: label above value; value mono-m w700 tabular; accent item uses accentText ($mode)',
      (tester) async {
        await tester.pumpWidget(
          wrap(const PPStatStrip(items: _items), dark: dark),
        );
        expect(find.byKey(_box), findsNothing);

        final label = _style(tester, 'Time');
        expect(label.color, pp.onSurfaceFaint);
        expect(label.fontSize, 12);

        final value = _style(tester, '12:24');
        expect(value.fontSize, PPTextStyles.monoM.fontSize);
        expect(value.fontWeight, FontWeight.w700);
        expect(value.fontFeatures, ppTabularFigures);
        expect(value.color, scheme.onSurface);
        expect(_style(tester, '+0:04').color, pp.accentText);

        expect(
          tester.getBottomLeft(find.text('Time')).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.text('12:24')).dy),
        );
      },
    );

    testWidgets(
      'docked: high container in dark, surface + shadow2 in light; uppercase overline labels; trailing rendered last ($mode)',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            PPStatStrip(
              items: _items,
              style: PPStatStripStyle.docked,
              trailing: PPIconButton(
                icon: PPIcons.pause,
                style: PPIconButtonStyle.filled,
                onPressed: () {},
              ),
            ),
            dark: dark,
          ),
        );
        final deco = _deco(tester);
        expect(
          deco.color,
          dark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
        );
        expect(deco.boxShadow, dark ? isNull : pp.shadow2);
        expect(deco.borderRadius, BorderRadius.circular(PPRadius.lg));

        expect(find.text('Time'), findsNothing);
        final label = _style(tester, 'TIME');
        expect(label.fontSize, 11);
        expect(label.color, scheme.onSurfaceVariant);
        final value = _style(tester, '12:24');
        expect(value.fontWeight, FontWeight.w700);
        expect(value.fontFeatures, ppTabularFigures);

        final pause = tester.getTopLeft(find.byType(PPIconButton)).dx;
        for (final v in ['12:24', '2.31', '5:08', '+0:04']) {
          expect(tester.getTopLeft(find.text(v)).dx, lessThan(pause));
        }
      },
    );

    testWidgets(
      'profile: value above label; headlineSmall tabular; dividers between cells only (n-1) ($mode)',
      (tester) async {
        const items = [
          PPStatStripItem(label: 'workouts', value: '86'),
          PPStatStripItem(label: 'records', value: '6'),
          PPStatStripItem(label: 'friends', value: '12'),
        ];
        await tester.pumpWidget(
          wrap(
            const SizedBox(
              width: 320,
              child: PPStatStrip(items: items, style: PPStatStripStyle.profile),
            ),
            dark: dark,
          ),
        );
        final deco = _deco(tester);
        expect(deco.color, scheme.surfaceContainerLow);
        expect(deco.boxShadow, dark ? isNull : pp.shadow1);

        final value = _style(tester, '86');
        expect(value.fontSize, 22);
        expect(value.fontFeatures, ppTabularFigures);
        expect(_style(tester, 'workouts').color, pp.onSurfaceFaint);
        expect(
          tester.getBottomLeft(find.text('86')).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.text('workouts')).dy),
        );

        final dividers = _divider;
        expect(dividers, findsNWidgets(items.length - 1));
        final cellH = tester.getSize(find.byKey(_cell).first).height;
        for (final e in dividers.evaluate()) {
          final d = e.widget as Container;
          final fill = tester.widget<ColoredBox>(
            find.descendant(
              of: find.byWidget(d),
              matching: find.byType(ColoredBox),
            ),
          );
          expect(fill.color, scheme.outlineVariant);
          final size = tester.getSize(find.byWidget(d));
          expect(size.width, 1);
          expect(size.height, cellH);
        }
      },
    );
  }

  for (final style in PPStatStripStyle.values) {
    testWidgets('cells share width equally (${style.name})', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 360,
            child: PPStatStrip(
              items: _items,
              style: style,
              trailing: style == PPStatStripStyle.docked
                  ? PPIconButton(icon: PPIcons.pause, onPressed: () {})
                  : null,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final cells = find.byKey(_cell);
      expect(cells, findsNWidgets(_items.length));
      final w0 = tester.getSize(cells.first).width;
      for (var i = 1; i < _items.length; i++) {
        expect(tester.getSize(cells.at(i)).width, closeTo(w0, 0.01));
      }
    });
  }

  testWidgets('docked trailing sm button catches a tap 3 px below its visual', (
    tester,
  ) async {
    var n = 0;
    await tester.pumpWidget(
      wrap(
        SizedBox(
          width: 360,
          child: PPStatStrip(
            items: _items,
            style: PPStatStripStyle.docked,
            trailing: PPButton(
              label: 'Pause',
              size: PPButtonSize.sm,
              onPressed: () => n++,
            ),
          ),
        ),
      ),
    );
    final v = tester.getRect(
      find.descendant(
        of: find.byType(PPButton),
        matching: find.byKey(const Key('pp_button_box')),
      ),
    );
    await tester.tapAt(Offset(v.center.dx, v.bottom + 3));
    expect(n, 1);
  });

  testWidgets('docked values scale down inside 53 px cells at 360dp x1.3', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const values = ['1:02:24', '2.31', '5:08', '+0:04'];
    final strip = PPStatStrip(
      style: PPStatStripStyle.docked,
      items: const [
        PPStatStripItem(label: 'Time', value: '1:02:24'),
        PPStatStripItem(label: 'Dist', value: '2.31'),
        PPStatStripItem(label: 'Pace', value: '5:08'),
        PPStatStripItem(label: 'Leader', value: '+0:04', accent: true),
      ],
      trailing: PPIconButton(
        icon: PPIcons.pause,
        style: PPIconButtonStyle.filled,
        semanticLabel: 'Pause',
        onPressed: () {},
      ),
    );
    // Text laid out before its GoogleFonts face loads keeps the fallback
    // metrics, so warm up; the padded host below inflates fresh text.
    await tester.pumpWidget(wrap(strip, textScale: 1.3));
    await tester.pump();
    await tester.pumpWidget(
      wrap(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PPSpacing.padScreen),
          child: strip,
        ),
        textScale: 1.3,
      ),
    );
    expect(tester.takeException(), isNull);
    for (final v in values) {
      final text = find.text(v);
      final p = tester.renderObject<RenderParagraph>(text);
      expect(
        p.size.width,
        closeTo(p.getMaxIntrinsicWidth(double.infinity), 0.01),
        reason: '$v is laid out narrower than one full line (ellipsized)',
      );
      final cell = tester.getRect(
        find.ancestor(of: text, matching: find.byKey(_cell)),
      );
      expect(
        _inside(tester.getRect(text), cell),
        isTrue,
        reason: '$v ${tester.getRect(text)} is not inside its cell $cell',
      );
    }
  });

  for (final style in [PPStatStripStyle.docked, PPStatStripStyle.profile]) {
    testWidgets('each cell reads as one node: its label + value '
        '(${style.name})', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 360,
            child: PPStatStrip(items: _items, style: style),
          ),
        ),
      );
      final cells = find.byKey(_cell);
      final ids = <int>{};
      for (var i = 0; i < _items.length; i++) {
        final item = _items[i];
        final label = style == PPStatStripStyle.docked
            ? item.label.toUpperCase()
            : item.label;
        final node = tester.getSemantics(cells.at(i));
        expect(node.label, allOf(contains(label), contains(item.value)));
        ids.add(node.id);
      }
      expect(ids, hasLength(_items.length));
      handle.dispose();
    });
  }

  testWidgets('trailing on a non-docked style asserts', (tester) async {
    expect(
      () => PPStatStrip(
        items: _items,
        trailing: const SizedBox(),
        style: PPStatStripStyle.plain,
      ),
      throwsAssertionError,
    );
    expect(
      () => PPStatStrip(
        items: _items,
        trailing: const SizedBox(),
        style: PPStatStripStyle.profile,
      ),
      throwsAssertionError,
    );
  });

  for (final (name, strip) in [
    ('plain', const PPStatStrip(items: _items)),
    (
      'docked',
      const PPStatStrip(items: _items, style: PPStatStripStyle.docked),
    ),
    (
      'docked + trailing',
      PPStatStrip(
        items: _items,
        style: PPStatStripStyle.docked,
        trailing: PPIconButton(
          icon: PPIcons.pause,
          style: PPIconButtonStyle.filled,
          onPressed: () {},
        ),
      ),
    ),
    (
      'profile',
      const PPStatStrip(items: _items, style: PPStatStripStyle.profile),
    ),
  ]) {
    testWidgets('does not grow under a bounded parent ($name)', (tester) async {
      final (bounded, list) = await _boundedAndListHeights(tester, strip);
      expect(bounded, list);
    });
  }
}
