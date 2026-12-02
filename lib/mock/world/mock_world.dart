import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/domain/activity.dart';
import '../../features/home/domain/daily_rings.dart';
import '../../features/home/domain/home_summary.dart';
import '../../features/paywall/domain/entitlement.dart';

part 'mock_world.g.dart';

@Riverpod(keepAlive: true)
MockWorld mockWorld(Ref ref) => MockWorld.seed(anchor: DateTime.now());

class MockSelf {
  const MockSelf({required this.firstName, required this.lastName});

  final String firstName;
  final String lastName;

  String get initials => '${firstName[0]}${lastName[0]}';
}

class HealthSnapshot {
  const HealthSnapshot({required this.rings, this.restingHr});

  final DailyRings rings;
  final RestingHr? restingHr;
}

class MockWorld {
  MockWorld.seed({required this.anchor, this.latency = defaultLatency})
    : self = const MockSelf(firstName: 'Dana', lastName: 'Nguyen'),
      health = const HealthSnapshot(
        rings: DailyRings(moveKcal: 486, exerciseMin: 22, steps: 8214),
        restingHr: RestingHr(bpm: 54),
      ),
      activities = _seedActivities(anchor);

  static const defaultLatency = Duration(milliseconds: 700);
  static final galleryAnchor = DateTime(2026, 6, 11, 9, 41);

  final DateTime anchor;
  final Duration latency;
  final MockSelf self;
  final List<Activity> activities;
  final HealthSnapshot health;
  // Mutable: the mock purchase flips it for the rest of the session.
  Entitlement entitlement = Entitlement.free;

  // Offsets are measured from galleryAnchor, so every activity stays at or
  // before any anchor and the canon four land on their designed times at
  // galleryAnchor.
  static List<Activity> _seedActivities(DateTime anchor) {
    DateTime ago(Duration offset) => anchor.subtract(offset);

    final morningRun = Activity(
      id: 'run-morning',
      type: ActivityType.run,
      title: 'Morning run',
      startedAt: ago(const Duration(hours: 2, minutes: 39)),
      distanceM: 5210,
      durationS: 1721,
      avgPaceSPerKm: 331,
      calories: 486,
      isPr: true,
      syncedAt: ago(const Duration(hours: 2, minutes: 20)),
    );
    final gym = Activity(
      id: 'gym-session',
      type: ActivityType.gym,
      title: 'Gym session',
      startedAt: ago(const Duration(hours: 15, minutes: 31)),
      durationS: 2700,
      calories: 312,
      syncedAt: ago(const Duration(hours: 14, minutes: 40)),
    );
    final ride = Activity(
      id: 'ride-evening',
      type: ActivityType.ride,
      title: 'Evening ride',
      startedAt: ago(const Duration(days: 1, hours: 14, minutes: 17)),
      distanceM: 18400,
      durationS: 2468,
      syncedAt: ago(const Duration(days: 1, hours: 13, minutes: 30)),
    );
    final easyRun = Activity(
      id: 'run-easy',
      type: ActivityType.run,
      title: 'Easy run',
      startedAt: ago(const Duration(days: 4, hours: 1, minutes: 26)),
      distanceM: 8020,
      durationS: 2850,
      syncedAt: ago(const Duration(days: 4)),
    );
    final walks = [
      for (var i = 0; i < 8; i++)
        Activity(
          id: 'walk-$i',
          type: ActivityType.walk,
          title: 'Walk',
          startedAt: ago(Duration(days: 5 + i)),
          distanceM: 2400,
          durationS: 1800,
        ),
    ];

    return [morningRun, gym, ride, easyRun, ...walks]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }
}
