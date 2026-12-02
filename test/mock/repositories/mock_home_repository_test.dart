import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/domain/activity_aggregates.dart';
import 'package:pacepulse/mock/repositories/mock_home_repository.dart';
import 'package:pacepulse/mock/world/mock_world.dart';

void main() {
  final world = MockWorld.seed(
    anchor: MockWorld.galleryAnchor,
    latency: Duration.zero,
  );
  final repository = MockHomeRepository(world);

  test('summary derives from the world', () async {
    final summary = await repository.load();
    final week = ActivityAggregates.weekDistance(
      world.activities,
      world.anchor,
    );
    final streak = ActivityAggregates.streakDays(
      world.activities,
      world.anchor,
    );

    expect(summary.week?.distanceKm, week.km);
    expect(summary.week?.deltaPercent, week.deltaPercent);
    expect(summary.streak?.days, streak == 0 ? null : streak);
    expect(summary.displayName, world.self.firstName);
    expect(summary.initials, world.self.initials);
    expect(summary.date, world.anchor);
    expect(summary.rings, world.health.rings);
    expect(summary.restingHr, world.health.restingHr);
  });

  test('recent are the newest activities, newest first', () async {
    final summary = await repository.load();
    expect(
      summary.recent,
      world.activities.take(MockHomeRepository.recentLimit).toList(),
    );
  });
}
