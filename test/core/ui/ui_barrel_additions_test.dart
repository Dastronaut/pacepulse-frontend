import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/ui/ui.dart';

void main() {
  test('slice 2 kit additions are exported through ui.dart', () {
    expect(<Object>[
      PPChipVariant.hrZone,
      PPIcons.cloudOff,
      PPChip.hrZone,
      PPStatTileSurface.standalone,
      PPStatTone.loss,
      PPAvatarTone.self,
      PPAvatarSize.s72,
      PPIconButtonStyle.tonalAccent,
      PPToggle,
    ], isNotEmpty);
  });
}
