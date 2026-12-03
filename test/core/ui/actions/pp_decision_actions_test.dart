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

PPDecisionActions _actions({
  PPDecisionState state = PPDecisionState.pending,
  String? declineLabel = 'Decline',
  VoidCallback? onAccept,
  VoidCallback? onDecline,
  String? acceptedCaption = 'Accepted',
  String? declinedCaption = 'Declined',
}) => PPDecisionActions(
  state: state,
  acceptLabel: 'Accept',
  declineLabel: declineLabel,
  onAccept: onAccept,
  onDecline: onDecline,
  acceptedCaption: acceptedCaption,
  declinedCaption: declinedCaption,
);

Finder _button(String label) =>
    find.byWidgetPredicate((w) => w is PPButton && w.label == label);

const _host = Key('host');

/// Start-aligned host (Challenges upcoming card, inbox): the actions sit
/// under a text line.
Widget _columnHost(PPDecisionState state) => SizedBox(
  key: _host,
  width: 320,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('Tuesday tempo · Thu 18:00'),
      _actions(state: state),
    ],
  ),
);

/// Trailing host (Add friend requests): avatar, text and the actions in a
/// vertically centring Row.
Widget _rowHost(PPDecisionState state) => SizedBox(
  key: _host,
  width: 320,
  child: Row(
    spacing: PPSpacing.s3,
    children: [
      const PPAvatar(initials: 'SP', size: PPAvatarSize.s44),
      const Expanded(child: Text('Sam P.')),
      PPDecisionActions(
        state: state,
        acceptLabel: 'Accept',
        onAccept: () {},
        onDecline: () {},
        acceptedCaption: 'Accepted',
        alignment: AlignmentDirectional.centerEnd,
      ),
    ],
  ),
);

/// Switches [host] from pending to accepted and returns the caption's rect
/// mid-fade and once the switch completes. The host is pinned to the top so
/// a shorter host does not re-centre inside wrap().
Future<(Rect, Rect)> _captionRects(
  WidgetTester tester,
  Widget Function(PPDecisionState) host, {
  TextDirection direction = TextDirection.ltr,
}) async {
  var state = PPDecisionState.pending;
  late StateSetter set;
  await tester.pumpWidget(
    wrap(
      Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return host(state);
            },
          ),
        ),
      ),
    ),
  );
  set(() => state = PPDecisionState.accepted);
  await tester.pump();
  await tester.pump(PPMotion.base ~/ 2);
  expect(find.byType(PPButton), findsWidgets);
  final mid = tester.getRect(find.text('Accepted'));
  await tester.pump(PPMotion.base);
  expect(find.byType(PPButton), findsNothing);
  return (mid, tester.getRect(find.text('Accepted')));
}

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
  testWidgets('pending shows Accept + Decline; taps call back', (tester) async {
    var a = 0, d = 0;
    await tester.pumpWidget(
      wrap(_actions(onAccept: () => a++, onDecline: () => d++)),
    );
    final accept = tester.widget<PPButton>(_button('Accept'));
    expect(accept.variant, PPButtonVariant.primary);
    expect(accept.size, PPButtonSize.sm);
    final decline = tester.widget<PPButton>(_button('Decline'));
    expect(decline.variant, PPButtonVariant.ghost);
    expect(decline.size, PPButtonSize.sm);
    await tester.tap(find.text('Accept'));
    await tester.tap(find.text('Decline'));
    expect(a, 1);
    expect(d, 1);
  });

  testWidgets('Accept keeps a 44px hit box in the row', (tester) async {
    var a = 0;
    await tester.pumpWidget(wrap(_actions(onAccept: () => a++)));
    final v = tester.getRect(
      find.descendant(
        of: _button('Accept'),
        matching: find.byKey(const Key('pp_button_box')),
      ),
    );
    expect(v.height, 36);
    await tester.tapAt(Offset(v.center.dx, v.bottom + 3));
    await tester.pump();
    expect(a, 1);
  });

  testWidgets('Decline label button keeps a 44px hit box', (tester) async {
    var d = 0;
    await tester.pumpWidget(wrap(_actions(onDecline: () => d++)));
    final v = tester.getRect(
      find.descendant(
        of: _button('Decline'),
        matching: find.byKey(const Key('pp_button_box')),
      ),
    );
    await tester.tapAt(Offset(v.center.dx, v.top - 3));
    await tester.pump();
    expect(d, 1);
  });

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    final pp = dark ? PPColors.dark : PPColors.light;
    final scheme = dark ? ppDarkColorScheme : ppLightColorScheme;

    testWidgets('icon decline is a 44px faint x with semantics ($mode)', (
      tester,
    ) async {
      var d = 0;
      await tester.pumpWidget(
        wrap(_actions(declineLabel: null, onDecline: () => d++), dark: dark),
      );
      final handle = tester.ensureSemantics();
      expect(find.byType(PPButton), findsOneWidget);
      expect(find.bySemanticsLabel('Decline'), findsOneWidget);
      final box = find.byKey(const Key('pp_decision_icon_decline'));
      expect(tester.getSize(box), const Size(44, 44));
      final icon = tester.widget<PPIcon>(
        find.descendant(of: box, matching: find.byType(PPIcon)),
      );
      expect(icon.icon, PPIcons.x);
      expect(icon.size, PPIconSize.s20);
      expect(icon.color, pp.onSurfaceFaint);
      await tester.tap(box);
      expect(d, 1);
      handle.dispose();
    });

    testWidgets('accepted shows the caption and no buttons ($mode)', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(_actions(state: PPDecisionState.accepted), dark: dark),
      );
      expect(find.byType(PPButton), findsNothing);
      final s = tester.widget<Text>(find.text('Accepted')).style!;
      expect(s.color, scheme.onSurfaceVariant);
      expect(s.fontSize, 12);
    });

    testWidgets('declined shows its caption ($mode)', (tester) async {
      await tester.pumpWidget(
        wrap(_actions(state: PPDecisionState.declined), dark: dark),
      );
      expect(find.text('Declined'), findsOneWidget);
      expect(find.byType(PPButton), findsNothing);
    });
  }

  testWidgets('null caption renders nothing', (tester) async {
    await tester.pumpWidget(
      wrap(_actions(state: PPDecisionState.accepted, acceptedCaption: null)),
    );
    expect(find.byType(PPButton), findsNothing);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('reduced motion: zero-duration switch', (tester) async {
    await tester.pumpWidget(wrap(_actions(), reducedMotion: true));
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
    await tester.pumpWidget(wrap(_actions()));
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      PPMotion.base,
    );
  });

  testWidgets('reduced motion: pending to accepted swaps at once', (
    tester,
  ) async {
    var state = PPDecisionState.pending;
    late StateSetter set;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return _actions(state: state);
          },
        ),
        reducedMotion: true,
      ),
    );
    set(() => state = PPDecisionState.accepted);
    await tester.pump();
    await tester.pump();
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.byType(PPButton), findsNothing);
  });

  testWidgets('no double fire while the buttons fade out', (tester) async {
    var n = 0;
    var state = PPDecisionState.pending;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => _actions(
            state: state,
            onAccept: () {
              n++;
              setState(() => state = PPDecisionState.accepted);
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Accept'));
    await tester.pump();
    await tester.pump(PPMotion.base ~/ 2);
    expect(find.text('Accept'), findsOneWidget);
    await tester.tap(find.text('Accept'), warnIfMissed: false);
    await tester.pump();
    expect(n, 1);
    await tester.pump(PPMotion.base);
  });

  testWidgets('caption does not jump in a start-aligned host (default)', (
    tester,
  ) async {
    final (mid, end) = await _captionRects(tester, _columnHost);
    expect(mid.topLeft, end.topLeft);
    expect(end.left, tester.getRect(find.byKey(_host)).left);
  });

  testWidgets('caption does not jump in a trailing Row host (centerEnd)', (
    tester,
  ) async {
    final (mid, end) = await _captionRects(tester, _rowHost);
    expect(mid.topLeft, end.topLeft);
    expect(end.right, tester.getRect(find.byKey(_host)).right);
  });

  testWidgets('RTL: caption sits at the host start (right) and does not jump', (
    tester,
  ) async {
    final (mid, end) = await _captionRects(
      tester,
      _columnHost,
      direction: TextDirection.rtl,
    );
    final host = tester.getRect(find.byKey(_host));
    expect(mid.right, host.right);
    expect(end.right, host.right);
    expect(mid.topLeft, end.topLeft);
  });

  testWidgets('outgoing buttons keep their State while they fade', (
    tester,
  ) async {
    var state = PPDecisionState.pending;
    late StateSetter set;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return _actions(state: state);
          },
        ),
      ),
    );
    final before = tester.state(_button('Accept'));
    set(() => state = PPDecisionState.accepted);
    await tester.pump();
    expect(find.text('Accepted'), findsOneWidget);
    expect(identical(tester.state(_button('Accept')), before), isTrue);
    expect(before.mounted, isTrue);
    await tester.pump(PPMotion.base);
  });

  testWidgets('toggling back and forth within one fade does not throw', (
    tester,
  ) async {
    var state = PPDecisionState.pending;
    late StateSetter set;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return _actions(state: state);
          },
        ),
      ),
    );
    for (final next in [
      PPDecisionState.accepted,
      PPDecisionState.pending,
      PPDecisionState.accepted,
      PPDecisionState.pending,
    ]) {
      set(() => state = next);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'switch to ${next.name}');
      await tester.pump(PPMotion.base ~/ 8);
    }
    await tester.pump(PPMotion.base);
    expect(tester.takeException(), isNull);
    expect(find.text('Accepted'), findsNothing);
    expect(find.text('Accept'), findsOneWidget);
  });

  for (final (name, actions) in [
    ('pending, label decline', _actions()),
    ('pending, icon decline', _actions(declineLabel: null)),
    ('accepted', _actions(state: PPDecisionState.accepted)),
    ('declined', _actions(state: PPDecisionState.declined)),
  ]) {
    testWidgets('does not grow under a bounded parent ($name)', (tester) async {
      final (bounded, list) = await _boundedAndListHeights(tester, actions);
      expect(bounded, list);
    });
  }
}
