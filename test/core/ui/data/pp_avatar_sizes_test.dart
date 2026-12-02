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

BoxDecoration _deco(WidgetTester tester, String initials) =>
    tester.widget<Container>(find.byKey(Key('pp_avatar_$initials'))).decoration!
        as BoxDecoration;

void main() {
  testWidgets('new sizes render at 72 / 44 / 36', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PPAvatar(initials: 'DN', size: PPAvatarSize.s72),
            PPAvatar(initials: 'MK', size: PPAvatarSize.s44),
            PPAvatar(initials: 'AL', size: PPAvatarSize.s36),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('pp_avatar_DN'))),
      const Size(72, 72),
    );
    expect(
      tester.getSize(find.byKey(const Key('pp_avatar_MK'))),
      const Size(44, 44),
    );
    expect(
      tester.getSize(find.byKey(const Key('pp_avatar_AL'))),
      const Size(36, 36),
    );
  });

  testWidgets('initials style follows size', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PPAvatar(initials: 'DN', size: PPAvatarSize.s72),
            PPAvatar(initials: 'MK', size: PPAvatarSize.s44),
            PPAvatar(initials: 'AL', size: PPAvatarSize.s36),
          ],
        ),
      ),
    );
    final tt = ppDarkTheme().textTheme;
    expect(
      tester.widget<Text>(find.text('DN')).style!.fontSize,
      tt.headlineSmall!.fontSize,
    );
    expect(
      tester.widget<Text>(find.text('MK')).style!.fontSize,
      tt.bodySmall!.fontSize,
    );
    expect(
      tester.widget<Text>(find.text('AL')).style!.fontSize,
      tt.labelMedium!.fontSize,
    );
  });

  for (final dark in [true, false]) {
    final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;
    final mode = dark ? 'dark' : 'light';

    testWidgets(
      'self tone ($mode): primaryContainer, onPrimaryContainer w700, no hairline',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const PPAvatar(
              initials: 'DN',
              size: PPAvatarSize.s36,
              tone: PPAvatarTone.self,
            ),
            dark: dark,
          ),
        );
        final d = _deco(tester, 'DN');
        expect([d.color, d.border], [scheme.primaryContainer, null]);
        final s = tester.widget<Text>(find.text('DN')).style!;
        expect(
          [s.color, s.fontWeight],
          [scheme.onPrimaryContainer, FontWeight.w700],
        );
      },
    );

    testWidgets('self + premium ($mode) keeps the 2px primary ring', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const PPAvatar(
            initials: 'DN',
            tone: PPAvatarTone.self,
            premium: true,
          ),
          dark: dark,
        ),
      );
      final d = _deco(tester, 'DN');
      expect(d.color, scheme.primaryContainer);
      expect(
        (d.border! as Border).top,
        BorderSide(color: scheme.primary, width: PPBorders.strong),
      );
    });
  }
}
