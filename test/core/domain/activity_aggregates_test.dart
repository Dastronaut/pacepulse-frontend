import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/domain/activity.dart';
import 'package:pacepulse/core/domain/activity_aggregates.dart';

Activity _run(DateTime at, [double? distanceM]) => Activity(
  id: at.toIso8601String(),
  type: ActivityType.run,
  title: 'Run',
  startedAt: at,
  distanceM: distanceM,
);

void main() {
  final now = DateTime(2026, 6, 11, 9, 41);

  group('weekDistance', () {
    test(
      'week sums this week up to now and compares the same span last week',
      () {
        final result = ActivityAggregates.weekDistance([
          _run(DateTime(2026, 6, 8, 7), 5000),
          _run(DateTime(2026, 6, 11, 7, 12), 5210),
          _run(DateTime(2026, 6, 1, 7), 4000),
          _run(DateTime(2026, 6, 4, 8), 6000),
          _run(DateTime(2026, 6, 4, 10), 3000),
        ], now);
        expect(result.km, closeTo(10.21, 1e-9));
        expect(result.deltaPercent, 2);
      },
    );

    test('no distance in the previous span gives no percentage', () {
      final result = ActivityAggregates.weekDistance([
        _run(DateTime(2026, 6, 9, 7), 5000),
        _run(DateTime(2026, 6, 2, 7)),
      ], now);
      expect(result.km, 5.0);
      expect(result.deltaPercent, isNull);
    });

    test('Monday just after midnight', () {
      final result = ActivityAggregates.weekDistance([
        _run(DateTime(2026, 6, 8), 3000),
        _run(DateTime(2026, 6, 7, 23, 59), 5000),
      ], DateTime(2026, 6, 8, 0, 5));
      expect(result.km, 3.0);
      expect(result.deltaPercent, isNull);
    });

    test('activities after now are ignored', () {
      final base = [_run(DateTime(2026, 6, 9, 7), 5000)];
      final withFuture = [...base, _run(DateTime(2026, 6, 11, 12), 8000)];
      final a = ActivityAggregates.weekDistance(base, now);
      final b = ActivityAggregates.weekDistance(withFuture, now);
      expect(b.km, a.km);
      expect(b.deltaPercent, a.deltaPercent);
      expect(
        ActivityAggregates.streakDays(withFuture, now),
        ActivityAggregates.streakDays(base, now),
      );
    });

    test('no activities', () {
      final result = ActivityAggregates.weekDistance(const [], now);
      expect(result.km, 0);
      expect(result.deltaPercent, isNull);
      expect(ActivityAggregates.streakDays(const [], now), 0);
    });
  });

  group('streakDays', () {
    test('streak counts back from today', () {
      expect(
        ActivityAggregates.streakDays([
          _run(DateTime(2026, 6, 9, 7)),
          _run(DateTime(2026, 6, 10, 7)),
          _run(DateTime(2026, 6, 10, 18)),
          _run(DateTime(2026, 6, 11, 7)),
        ], now),
        3,
      );
    });

    test('streak counts from yesterday when today has none yet', () {
      expect(
        ActivityAggregates.streakDays([
          _run(DateTime(2026, 6, 9, 7)),
          _run(DateTime(2026, 6, 10, 7)),
        ], now),
        2,
      );
    });

    test('a gap ends the streak', () {
      expect(
        ActivityAggregates.streakDays([
          _run(DateTime(2026, 6, 7, 7)),
          _run(DateTime(2026, 6, 9, 7)),
          _run(DateTime(2026, 6, 10, 7)),
          _run(DateTime(2026, 6, 11, 7)),
        ], now),
        3,
      );
    });
  });
}
