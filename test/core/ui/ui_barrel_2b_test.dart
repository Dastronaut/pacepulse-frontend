import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/ui/ui.dart';

/// Compile-time completeness for the Slice 2b composites; each task appends
/// its symbols.
void main() {
  test('every 2b kit symbol is exported through ui.dart', () {
    const types = [
      PPSectionHeader,
      PPSection,
      PPSectionedList,
      PPFieldLabel,
      PPBottomActionBlock,
      PPPinnedFooterLayout,
      PPListCard,
      PPListCardTone,
      PPPersonRow,
      PPStatStrip,
      PPStatStripItem,
      PPStatStripStyle,
      PPInviteCodeCard,
      PPDecisionActions,
      PPDecisionState,
    ];
    expect(types, isNotEmpty);
  });
}
