import '../../core/domain/activity.dart';
import '../../core/domain/activity_aggregates.dart';
import '../../features/home/domain/home_repository.dart';
import '../../features/home/domain/home_summary.dart';
import '../world/mock_world.dart';

class MockHomeRepository implements HomeRepository {
  MockHomeRepository(this.world);

  static const recentLimit = 2;

  final MockWorld world;

  @override
  Future<HomeSummary> load() async {
    await Future<void>.delayed(world.latency);
    final now = world.anchor;
    final activities = [...world.activities]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final week = ActivityAggregates.weekDistance(activities, now);
    return HomeSummary(
      displayName: world.self.firstName,
      initials: world.self.initials,
      date: now,
      rings: world.health.rings,
      restingHr: world.health.restingHr,
      recent: activities.take(recentLimit).toList(),
      week: WeekTrend(distanceKm: week.km, deltaPercent: week.deltaPercent),
      streak: StreakInfo.fromDays(
        ActivityAggregates.streakDays(activities, now),
      ),
      lastSyncedAt: _latestSync(activities),
    );
  }

  static DateTime? _latestSync(Iterable<Activity> activities) {
    DateTime? latest;
    for (final a in activities) {
      final s = a.syncedAt;
      if (s != null && (latest == null || s.isAfter(latest))) latest = s;
    }
    return latest;
  }
}
