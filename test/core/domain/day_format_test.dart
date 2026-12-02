import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/domain/day_format.dart';

void main() {
  test('dayLine', () {
    expect(DayFormat.dayLine(DateTime(2026, 6, 11)), 'Thursday 11 June');
  });

  test('relativeDay', () {
    final now = DateTime(2026, 6, 12, 9, 41);
    expect(DayFormat.relativeDay(DateTime(2026, 6, 12, 7), now), 'today');
    expect(DayFormat.relativeDay(DateTime(2026, 6, 11, 7), now), 'yesterday');
    expect(DayFormat.relativeDay(DateTime(2026, 6, 8, 7), now), 'Monday');
    expect(
      DayFormat.relativeDay(DateTime(2026, 6, 1, 7), now),
      'Monday 1 June',
    );
  });
}
