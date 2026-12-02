import '../../../core/domain/activity.dart';
import '../../../core/domain/common_copy.dart';
import '../../../core/domain/value_format.dart';
import 'home_copy.dart';

abstract final class ActivityFormat {
  static String stats(Activity activity) {
    final parts = <String>[];
    final distanceM = activity.distanceM;
    final durationS = activity.durationS;
    final pace = activity.avgPaceSPerKm;
    final calories = activity.calories;

    if (distanceM != null) {
      parts.add(ValueFormat.distance(distanceM));
    }
    if (durationS != null) {
      parts.add(distanceM == null
          ? ValueFormat.minutes(durationS)
          : ValueFormat.clock(durationS));
    }
    if (pace != null) parts.add(ValueFormat.pace(pace));
    if (calories != null && distanceM == null) {
      parts.add('$calories ${CommonCopy.kcal}');
    }
    return parts.join(' · ');
  }

  static String meta(Activity activity, DateTime now) => activity.isSynced
      ? HomeDateFormat.relativeDay(activity.startedAt, now)
      : HomeCopy.notSynced;

  static String clock(int seconds) => ValueFormat.clock(seconds);
}
