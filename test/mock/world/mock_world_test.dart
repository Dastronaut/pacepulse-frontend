import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/mock/world/mock_world.dart';

void main() {
  test('activities start at or before the anchor', () {
    for (final anchor in [
      MockWorld.galleryAnchor,
      DateTime(2026, 6, 11, 0, 30),
    ]) {
      final world = MockWorld.seed(anchor: anchor);
      for (final a in world.activities) {
        expect(a.startedAt.isAfter(anchor), isFalse, reason: a.id);
      }
    }
  });

  test('activity ids are unique', () {
    final ids = MockWorld.seed(
      anchor: MockWorld.galleryAnchor,
    ).activities.map((a) => a.id);
    expect(ids.toSet().length, ids.length);
  });

  test('activities are newest first', () {
    final times = MockWorld.seed(
      anchor: MockWorld.galleryAnchor,
    ).activities.map((a) => a.startedAt).toList();
    for (var i = 1; i < times.length; i++) {
      expect(times[i].isAfter(times[i - 1]), isFalse);
    }
  });

  test('initials derive from the name', () {
    final self = MockWorld.seed(anchor: MockWorld.galleryAnchor).self;
    expect(self.initials, '${self.firstName[0]}${self.lastName[0]}');
  });
}
