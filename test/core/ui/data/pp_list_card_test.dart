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

const _box = Key('pp_list_card_box');
const _tile = Key('pp_list_card_tile');

BoxDecoration _deco(WidgetTester tester, Key key) =>
    tester.widget<Container>(find.byKey(key)).decoration! as BoxDecoration;

BoxDecoration _cardDeco(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(find.byKey(_box)).decoration!
        as BoxDecoration;

Rect _visual(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(PPButton),
    matching: find.byKey(const Key('pp_button_box')),
  ),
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
    final name = dark ? 'dark' : 'light';
    final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;
    final pp = dark ? PPColors.dark : PPColors.light;

    testWidgets(
      'card: surface, lg radius, 14/16 padding; light adds shadow1 ($name)',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            SizedBox(
              width: 360,
              child: PPListCard(icon: PPIcons.crown, title: 'Title'),
            ),
            dark: dark,
          ),
        );
        final d = _cardDeco(tester);
        expect(d.color, scheme.surfaceContainerLow);
        expect((d.borderRadius! as BorderRadius).topLeft.x, PPRadius.lg);
        expect(d.boxShadow, dark ? isNull : pp.shadow1);
        final box = tester.getRect(find.byKey(_box));
        final tile = tester.getRect(find.byKey(_tile));
        expect(tile.left - box.left, PPSpacing.s4);
        expect(tile.top - box.top, 14);
        expect(box.bottom - tile.bottom, 14);
      },
    );

    testWidgets('tile tones ($name)', (tester) async {
      final neutralFill = dark
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainer;
      Future<void> pump(PPListCardTone tone) => tester.pumpWidget(
        wrap(
          SizedBox(
            width: 360,
            child: PPListCard(
              icon: tone == PPListCardTone.placeholder ? null : PPIcons.crown,
              tone: tone,
              title: 'T',
            ),
          ),
          dark: dark,
        ),
      );

      await pump(PPListCardTone.accent);
      expect(_deco(tester, _tile).color, scheme.primaryContainer);
      expect(
        tester.widget<PPIcon>(find.byType(PPIcon)).color,
        scheme.onPrimaryContainer,
      );

      await pump(PPListCardTone.neutral);
      expect(_deco(tester, _tile).color, neutralFill);
      expect(tester.widget<PPIcon>(find.byType(PPIcon)).color, pp.accentText);

      await pump(PPListCardTone.placeholder);
      expect(_deco(tester, _tile).color, neutralFill);
      expect(find.byType(PPIcon), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(_tile),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'value trailing is mono-l w700 tabular; accentValue uses accentText ($name)',
      (tester) async {
        Future<TextStyle> style(bool accent) async {
          await tester.pumpWidget(
            wrap(
              SizedBox(
                width: 360,
                child: PPListCard(
                  icon: PPIcons.crown,
                  title: 'T',
                  value: '28:41',
                  accentValue: accent,
                ),
              ),
              dark: dark,
            ),
          );
          return tester.widget<Text>(find.text('28:41')).style!;
        }

        final plain = await style(false);
        expect(plain.fontSize, PPTextStyles.monoL.fontSize);
        expect(plain.fontWeight, FontWeight.w700);
        expect(plain.fontFeatures, ppTabularFigures);
        expect(plain.color, scheme.onSurface);
        expect((await style(true)).color, pp.accentText);
      },
    );
  }

  testWidgets('placeholder ring: 2 px stroke drawn as 3/3 dashes', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          width: 360,
          child: PPListCard(tone: PPListCardTone.placeholder, title: 'T'),
        ),
      ),
    );
    final ring = tester.renderObject(
      find.descendant(
        of: find.byKey(_tile),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(
      ring,
      paints..path(style: PaintingStyle.stroke, strokeWidth: PPBorders.strong),
    );
    // Circumference 2π × (20 − 2) / 2 ≈ 56.5 at a 6 px dash period: 10 dashes.
    expect(ring, paintsExactlyCountTimes(#drawPath, 10));
  });

  testWidgets('dense tile is 40', (tester) async {
    await tester.pumpWidget(
      wrap(
        SizedBox(
          width: 360,
          child: PPListCard(icon: PPIcons.crown, title: 'T', dense: true),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_tile)), const Size(40, 40));
    expect(tester.widget<PPIcon>(find.byType(PPIcon)).size, PPIconSize.s20);
  });

  testWidgets(
    'inline sm button in trailing keeps a 44px hit box inside the card row',
    (tester) async {
      var n = 0;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 360,
            child: PPListCard(
              icon: PPIcons.crown,
              title: 'Training load',
              trailing: PPButton(
                label: 'Go premium',
                size: PPButtonSize.sm,
                onPressed: () => n++,
              ),
            ),
          ),
        ),
      );
      final v = _visual(tester);
      await tester.tapAt(Offset(v.center.dx, v.bottom + 3));
      expect(n, 1);
    },
  );

  testWidgets('long title ellipsizes; trailing stays visible at 360dp x1.3', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        SizedBox(
          width: 360,
          child: PPListCard(
            icon: PPIcons.crown,
            title: List.filled(120, 'x').join(),
            trailing: const PPChip(label: 'Go'),
          ),
        ),
        textScale: 1.3,
      ),
    );
    expect(tester.takeException(), isNull);
    final card = tester.getRect(find.byKey(_box));
    final chip = tester.getRect(find.byType(PPChip));
    expect(
      card.contains(chip.topLeft) && card.contains(chip.bottomRight),
      isTrue,
    );
  });

  testWidgets(
    'tapping the trailing button fires only the trailing, not the card',
    (tester) async {
      var card = 0, button = 0;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 360,
            child: PPListCard(
              icon: PPIcons.crown,
              title: 'Training load',
              onTap: () => card++,
              trailing: PPButton(
                label: 'Go',
                size: PPButtonSize.sm,
                onPressed: () => button++,
              ),
            ),
          ),
        ),
      );
      final v = _visual(tester);
      await tester.tapAt(Offset(v.center.dx, v.bottom + 3));
      expect((card, button), (0, 1));
      await tester.tap(find.text('Training load'));
      expect((card, button), (1, 1));
    },
  );

  for (final detail in [false, true]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets(
        'skeleton height equals the real card height (detail: $detail, x$scale)',
        (tester) async {
          Future<double> h(Widget card) async {
            await tester.pumpWidget(
              wrap(SizedBox(width: 360, child: card), textScale: scale),
            );
            return tester.getSize(find.byKey(_box)).height;
          }

          final real = await h(
            PPListCard(
              icon: PPIcons.crown,
              title: 'Title',
              subtitle: 'Sub',
              detail: detail ? 'Detail' : null,
            ),
          );
          final skel = await h(PPListCard.skeleton(hasDetail: detail));
          expect(skel, real);
        },
      );
    }
  }

  testWidgets('past row keeps the skeleton height at 360dp x1.3', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final real = PPListCard(
      icon: PPIcons.crown,
      title: 'Tuesday tempo',
      subtitle: 'You placed 2nd of 5 · 9 Jun',
      showChevron: true,
      onTap: () {},
    );
    const skeleton = PPListCard.skeleton(hasSubtitle: true);
    // Text laid out before its GoogleFonts face loads keeps the fallback
    // metrics, so warm up; the padded host below inflates fresh text.
    await tester.pumpWidget(
      wrap(Column(children: [real, skeleton]), textScale: 1.3),
    );
    await tester.pump();
    Future<double> height(Widget card) async {
      await tester.pumpWidget(
        wrap(
          Padding(
            // The card sits inside the screen gutters: 320 px wide.
            padding: const EdgeInsets.symmetric(
              horizontal: PPSpacing.padScreen,
            ),
            child: card,
          ),
          textScale: 1.3,
        ),
      );
      expect(tester.takeException(), isNull);
      return tester.getSize(find.byKey(_box)).height;
    }

    final realHeight = await height(real);
    expect(await height(skeleton), realHeight);
  });

  testWidgets('RTL: skeleton title bar sits beside the tile', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(width: 360, child: PPListCard.skeleton()),
        ),
      ),
    );
    final bars = find.byType(PPSkeleton);
    final tile = tester.getRect(bars.at(0));
    final title = tester.getRect(bars.at(1));
    expect(tile.left - title.right, closeTo(PPSpacing.s3, 0.01));
  });

  testWidgets('tap fires onTap; chevron only when showChevron', (tester) async {
    var n = 0;
    Widget card({bool chevron = false}) => wrap(
      SizedBox(
        width: 360,
        child: PPListCard(
          title: 'T',
          icon: PPIcons.crown,
          showChevron: chevron,
          onTap: () => n++,
        ),
      ),
    );
    await tester.pumpWidget(card());
    expect(find.byIcon(PPIcons.chevronRight), findsNothing);
    await tester.tap(find.text('T'));
    expect(n, 1);
    await tester.pumpWidget(card(chevron: true));
    expect(find.byIcon(PPIcons.chevronRight), findsOneWidget);
  });

  for (final dark in [true, false]) {
    testWidgets(
      'pressed fill: high in dark, surfaceContainer in light (${dark ? 'dark' : 'light'})',
      (tester) async {
        final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;
        await tester.pumpWidget(
          wrap(
            SizedBox(
              width: 360,
              child: PPListCard(
                icon: PPIcons.crown,
                title: 'Pressable',
                onTap: () {},
              ),
            ),
            dark: dark,
          ),
        );
        expect(_cardDeco(tester).color, scheme.surfaceContainerLow);
        final g = await tester.startGesture(
          tester.getCenter(find.text('Pressable')),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          _cardDeco(tester).color,
          dark ? scheme.surfaceContainerHigh : scheme.surfaceContainer,
        );
        await g.up();
        await tester.pump(const Duration(milliseconds: 100));
        expect(_cardDeco(tester).color, scheme.surfaceContainerLow);
      },
    );
  }

  for (final withTap in [false, true]) {
    testWidgets(
      'trailing button stays a separate enabled tappable semantics node (onTap: $withTap)',
      (tester) async {
        final h = tester.ensureSemantics();
        await tester.pumpWidget(
          wrap(
            SizedBox(
              width: 360,
              child: PPListCard(
                icon: PPIcons.crown,
                title: 'Training load',
                onTap: withTap ? () {} : null,
                trailing: PPButton(
                  label: 'Go premium',
                  size: PPButtonSize.sm,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        );
        expect(
          // PPButton's outermost render object is its PPTapTarget, which owns
          // no node; Focus's Semantics box below it does.
          tester.getSemantics(find.descendant(
              of: find.byType(PPButton), matching: find.byType(Focus))),
          isSemantics(
            isButton: true,
            isEnabled: true,
            hasEnabledState: true,
            hasTapAction: true,
            isFocusable: true,
            hasFocusAction: true,
          ),
        );
        h.dispose();
      },
    );
  }

  for (final (name, card) in [
    (
      'plain',
      const PPListCard(icon: PPIcons.crown, title: 'Title', subtitle: 'Sub'),
    ),
    (
      'value',
      const PPListCard(
        icon: PPIcons.crown,
        title: '5K',
        subtitle: 'Today · Morning run',
        value: '28:41',
      ),
    ),
    (
      'chevron + onTap',
      PPListCard(
        icon: PPIcons.crown,
        title: 'Tuesday tempo',
        subtitle: 'You placed 2nd of 5 · 9 Jun',
        showChevron: true,
        onTap: () {},
      ),
    ),
    (
      'trailing',
      PPListCard(
        tone: PPListCardTone.placeholder,
        title: 'Health Connect',
        subtitle: 'Android only',
        trailing: PPButton(
          label: 'Connect',
          size: PPButtonSize.sm,
          onPressed: () {},
        ),
      ),
    ),
    (
      'dense',
      const PPListCard(
        icon: PPIcons.crown,
        dense: true,
        title: 'Jon cheered your morning run',
        subtitle: '1 h ago',
      ),
    ),
    ('skeleton', const PPListCard.skeleton()),
    ('skeleton + detail', const PPListCard.skeleton(hasDetail: true)),
    ('skeleton dense', const PPListCard.skeleton(dense: true)),
  ]) {
    testWidgets('does not grow under a bounded parent ($name)', (tester) async {
      final (bounded, list) = await _boundedAndListHeights(tester, card);
      expect(bounded, list);
    });
  }
}
