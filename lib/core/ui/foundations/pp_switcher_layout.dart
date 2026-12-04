import 'package:flutter/widgets.dart';

/// [AnimatedSwitcher.layoutBuilder] for keyed children that may flip back
/// and forth within one fade.
AnimatedSwitcherLayoutBuilder ppSwitcherLayout({
  AlignmentGeometry alignment = Alignment.center,
}) {
  // Outgoing children must not stay tappable while they fade. Every slot
  // is an IgnorePointer keyed like its entry, so a child that starts
  // fading out is updated in place rather than re-inflated. Toggling
  // back and forth within one fade repeats an entry key; only the newest
  // entry keeps it, so sibling keys stay unique.
  return (current, previous) {
    final newest = <Key?, Widget>{
      for (final w in [...previous, ?current]) w.key: w,
    };
    return Stack(
      alignment: alignment,
      children: [
        for (final p in previous)
          IgnorePointer(
            key: identical(newest[p.key], p) ? p.key : null,
            child: p,
          ),
        if (current != null)
          IgnorePointer(key: current.key, ignoring: false, child: current),
      ],
    );
  };
}
