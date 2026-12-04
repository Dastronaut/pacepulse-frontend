import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/ui/ui.dart';

class _Probe extends StatefulWidget {
  const _Probe({required this.label});
  final String label;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  static int created = 0;
  late final int id = ++created;

  @override
  Widget build(BuildContext context) => Text('${widget.label}#$id');
}

Widget _host(
  String which, {
  AlignmentGeometry alignment = Alignment.center,
  Widget Function(String which)? child,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        layoutBuilder: ppSwitcherLayout(alignment: alignment),
        child: KeyedSubtree(
          key: ValueKey(which),
          child: child?.call(which) ?? Text(which),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('outgoing child ignores pointers', (tester) async {
    var taps = 0;
    // Side by side, so the incoming child does not shadow the outgoing hit.
    Widget button(String w) => SizedBox(
      width: 200,
      child: Align(
        alignment: w == 'a' ? Alignment.centerLeft : Alignment.centerRight,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          child: SizedBox.square(dimension: 40, key: Key('btn_$w')),
        ),
      ),
    );
    await tester.pumpWidget(_host('a', child: button));
    await tester.pumpWidget(_host('b', child: button));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const Key('btn_a')), warnIfMissed: false);
    expect(taps, 0);
    await tester.tap(find.byKey(const Key('btn_b')));
    expect(taps, 1);
  });

  testWidgets('A→B→A→B within one fade does not throw', (tester) async {
    for (final w in ['a', 'b', 'a', 'b']) {
      await tester.pumpWidget(_host(w));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('outgoing child keeps its State on a normal switch', (
    tester,
  ) async {
    Widget probe(String w) => _Probe(label: w);
    await tester.pumpWidget(_host('a', child: probe));
    final before = tester.state<_ProbeState>(find.byType(_Probe));
    await tester.pumpWidget(_host('b', child: probe));
    await tester.pump(const Duration(milliseconds: 100));
    final states = tester.stateList<_ProbeState>(find.byType(_Probe));
    expect(states, contains(before));
    expect(states.length, 2);
  });

  testWidgets('alignment is honoured', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 100,
            child: AnimatedSwitcher(
              duration: Duration.zero,
              layoutBuilder: ppSwitcherLayout(alignment: Alignment.bottomRight),
              child: const SizedBox.square(key: ValueKey('x'), dimension: 20),
            ),
          ),
        ),
      ),
    );
    final r = tester.getRect(find.byKey(const ValueKey('x')));
    expect(r.bottomRight, const Offset(200, 100));
  });
}
