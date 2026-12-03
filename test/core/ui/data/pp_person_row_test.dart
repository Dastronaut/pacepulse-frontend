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

Widget _sized(Widget child) => SizedBox(width: 360, child: child);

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
    final label = dark ? 'dark' : 'light';
    final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;
    final pp = dark ? PPColors.dark : PPColors.light;

    testWidgets('carded row: card surface, 12/16 padding, light shadow1 '
        '($label)', (tester) async {
      await tester.pumpWidget(
        wrap(
          _sized(
            const PPPersonRow(name: 'Marta K.', initials: 'MK', carded: true),
          ),
          dark: dark,
        ),
      );
      final box = tester.widget<Container>(
        find.byKey(const Key('pp_person_row_box')),
      );
      final deco = box.decoration! as BoxDecoration;
      expect(deco.color, scheme.surfaceContainerLow);
      expect(deco.borderRadius, BorderRadius.circular(PPRadius.lg));
      expect(deco.boxShadow, dark ? isNull : pp.shadow1);
      expect(
        box.padding,
        const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      );
    });

    testWidgets('subtitle with flame icon: mono 11 tabular onSurfaceVariant; '
        'icon 13 accentText ($label)', (tester) async {
      await tester.pumpWidget(
        wrap(
          _sized(
            const PPPersonRow(
              name: 'Marta K.',
              initials: 'MK',
              subtitle: '21-day streak',
              subtitleIcon: PPIcons.flame,
            ),
          ),
          dark: dark,
        ),
      );
      final t = tester.widget<Text>(find.text('21-day streak'));
      expect(t.style!.fontSize, 11);
      expect(t.style!.fontFeatures, ppTabularFigures);
      expect(t.style!.color, scheme.onSurfaceVariant);
      expect(
        tester.getSize(find.byKey(const Key('pp_person_row_sub_icon'))),
        const Size.square(13),
      );
      expect(tester.widget<PPIcon>(find.byType(PPIcon)).color, pp.accentText);
    });

    testWidgets('name colour is onSurface ($label)', (tester) async {
      await tester.pumpWidget(
        wrap(
          _sized(const PPPersonRow(name: 'Marta K.', initials: 'MK')),
          dark: dark,
        ),
      );
      expect(
        tester.widget<Text>(find.text('Marta K.')).style!.color,
        scheme.onSurface,
      );
    });
  }

  testWidgets('bare row is 56 tall with a 36 avatar', (tester) async {
    await tester.pumpWidget(
      wrap(
        _sized(
          const PPPersonRow(
            name: 'You',
            initials: 'YO',
            avatarSize: PPAvatarSize.s36,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(PPPersonRow)).height, 56);
  });

  testWidgets('name weight follows strongName', (tester) async {
    await tester.pumpWidget(
      wrap(
        _sized(
          const Column(
            children: [
              PPPersonRow(name: 'Strong', initials: 'ST'),
              PPPersonRow(name: 'Plain', initials: 'PL', strongName: false),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Strong')).style!.fontWeight,
      FontWeight.w600,
    );
    expect(
      tester.widget<Text>(find.text('Plain')).style!.fontWeight,
      FontWeight.w400,
    );
  });

  testWidgets('zap trailing (tonalAccent) taps once', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        _sized(
          PPPersonRow(
            name: 'Marta K.',
            initials: 'MK',
            carded: true,
            trailing: PPIconButton(
              icon: PPIcons.zap,
              style: PPIconButtonStyle.tonalAccent,
              semanticLabel: 'Nudge',
              onPressed: () => taps++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(PPIconButton));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('sm Add button trailing keeps a 44px hit box in the row', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        _sized(
          PPPersonRow(
            name: 'Sam P.',
            initials: 'SP',
            carded: true,
            trailing: PPButton(
              label: 'Add',
              size: PPButtonSize.sm,
              variant: PPButtonVariant.secondary,
              onPressed: () => taps++,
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
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('long name ellipsizes; trailing fully visible at 360dp x1.3', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        _sized(
          PPPersonRow(
            name:
                'A very long display name that cannot possibly fit on one line',
            initials: 'AV',
            subtitle:
                'an equally long subtitle that cannot possibly fit either',
            subtitleIcon: PPIcons.flame,
            nameTag: const PPChip(label: 'You', variant: PPChipVariant.neutral),
            carded: true,
            trailing: PPButton(
              label: 'Add',
              size: PPButtonSize.sm,
              variant: PPButtonVariant.secondary,
              onPressed: () {},
            ),
          ),
        ),
        textScale: 1.3,
      ),
    );
    expect(tester.takeException(), isNull);
    final name = tester.widget<Text>(find.textContaining('A very long'));
    expect(name.overflow, TextOverflow.ellipsis);
    expect(name.maxLines, 1);
    final row = tester.getRect(find.byType(PPPersonRow));
    final button = tester.getRect(find.byType(PPButton));
    expect(button.right, lessThanOrEqualTo(row.right - 16));
    expect(button.left, greaterThan(row.left));
  });

  testWidgets('tapping the trailing fires only the trailing, not the row', (
    tester,
  ) async {
    var zap = 0;
    var row = 0;
    await tester.pumpWidget(
      wrap(
        _sized(
          PPPersonRow(
            name: 'Marta K.',
            initials: 'MK',
            carded: true,
            onTap: () => row++,
            trailing: PPIconButton(
              icon: PPIcons.zap,
              style: PPIconButtonStyle.tonalAccent,
              semanticLabel: 'Nudge',
              onPressed: () => zap++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(PPIconButton));
    await tester.pump();
    expect((zap, row), (1, 0));
    await tester.tap(find.text('Marta K.'));
    await tester.pump();
    expect((zap, row), (1, 1));
  });

  testWidgets('row without onTap adds no pressable around the trailing', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        _sized(
          PPPersonRow(
            name: 'Marta K.',
            initials: 'MK',
            trailing: PPIconButton(
              icon: PPIcons.zap,
              semanticLabel: 'Nudge',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    expect(
      find.ancestor(
        of: find.byType(PPIconButton),
        matching: find.byType(PPPressable),
      ),
      findsNothing,
    );
  });

  for (final scale in [1.0, 2.0]) {
    for (final carded in [true, false]) {
      testWidgets('skeleton height equals real row height '
          '(carded: $carded, x$scale)', (tester) async {
        Future<double> heightOf(Widget row) async {
          await tester.pumpWidget(wrap(_sized(row), textScale: scale));
          return tester.getSize(find.byType(PPPersonRow)).height;
        }

        final real = await heightOf(
          PPPersonRow(
            name: 'Marta K.',
            initials: 'MK',
            subtitle: '21-day streak',
            carded: carded,
          ),
        );
        final skeleton = await heightOf(PPPersonRow.skeleton(carded: carded));
        expect(skeleton, real);
      });
    }
  }

  for (final tappable in [true, false]) {
    testWidgets('avatar initials are not announced (onTap: $tappable)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrap(
          _sized(
            PPPersonRow(
              name: 'Marta K.',
              initials: 'MK',
              subtitle: '21-day streak',
              carded: true,
              onTap: tappable ? () {} : null,
            ),
          ),
        ),
      );
      expect(find.semantics.byLabel(RegExp('Marta K')), findsAny);
      expect(find.semantics.byLabel(RegExp('MK')), findsNothing);
      handle.dispose();
    });
  }

  testWidgets('RTL: skeleton name bar sits beside the avatar', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 360,
            child: PPPersonRow.skeleton(carded: true),
          ),
        ),
      ),
    );
    final bars = find.byType(PPSkeleton);
    final avatar = tester.getRect(bars.at(0));
    final name = tester.getRect(bars.at(1));
    expect(avatar.left - name.right, closeTo(PPSpacing.s3, 0.01));
  });

  for (final (name, row) in [
    (
      'carded',
      const PPPersonRow(
        name: 'Marta K.',
        initials: 'MK',
        subtitle: '21-day streak',
        carded: true,
      ),
    ),
    (
      'carded + trailing',
      PPPersonRow(
        name: 'Marta K.',
        initials: 'MK',
        subtitle: '21-day streak',
        carded: true,
        trailing: PPIconButton(
          icon: PPIcons.zap,
          style: PPIconButtonStyle.tonalAccent,
          semanticLabel: 'Nudge',
          onPressed: () {},
        ),
      ),
    ),
    (
      'bare',
      const PPPersonRow(
        name: 'Alex L.',
        initials: 'AL',
        avatarSize: PPAvatarSize.s36,
      ),
    ),
    (
      'bare + trailing',
      const PPPersonRow(
        name: 'You',
        initials: 'YO',
        avatarSize: PPAvatarSize.s36,
        trailing: PPChip(label: 'Ready', variant: PPChipVariant.success),
      ),
    ),
    ('skeleton carded', const PPPersonRow.skeleton(carded: true)),
    ('skeleton bare', const PPPersonRow.skeleton()),
  ]) {
    testWidgets('does not grow under a bounded parent ($name)', (tester) async {
      final (bounded, list) = await _boundedAndListHeights(tester, row);
      expect(bounded, list);
    });
  }
}
