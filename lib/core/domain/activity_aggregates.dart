import 'activity.dart';

typedef WeekDistance = ({double km, int? deltaPercent});

abstract final class ActivityAggregates {
  static WeekDistance weekDistance(
    Iterable<Activity> activities,
    DateTime now,
  ) {
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final lastMonday = DateTime(monday.year, monday.month, monday.day - 7);
    final lastEnd = DateTime(
      now.year,
      now.month,
      now.day - 7,
      now.hour,
      now.minute,
      now.second,
      now.millisecond,
      now.microsecond,
    );

    final thisM = _sumM(activities, monday, now);
    final lastM = _sumM(activities, lastMonday, lastEnd);
    return (
      km: thisM / 1000,
      deltaPercent: lastM == 0 ? null : ((thisM - lastM) / lastM * 100).round(),
    );
  }

  static int streakDays(Iterable<Activity> activities, DateTime now) {
    final days = {
      for (final a in activities)
        if (!a.startedAt.isAfter(now))
          DateTime(a.startedAt.year, a.startedAt.month, a.startedAt.day),
    };
    var day = DateTime(now.year, now.month, now.day);
    if (!days.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (days.contains(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  static double _sumM(
    Iterable<Activity> activities,
    DateTime start,
    DateTime end,
  ) {
    var total = 0.0;
    for (final a in activities) {
      final t = a.startedAt;
      if (!t.isBefore(start) && !t.isAfter(end)) total += a.distanceM ?? 0;
    }
    return total;
  }
}
