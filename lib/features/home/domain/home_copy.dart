import '../../../core/domain/common_copy.dart';
import '../../../core/domain/day_format.dart';

abstract final class HomeCopy {
  static const title = 'Home';
  static const welcome = 'Welcome';

  static const move = 'Move';
  static const exercise = 'Exercise';
  static const steps = 'Steps';
  static const kcal = CommonCopy.kcal;
  static const min = CommonCopy.min;

  static const thisWeek = 'This week';
  static const restingHr = 'Resting HR';
  static const km = CommonCopy.km;
  static const bpm = CommonCopy.bpm;
  static const vsLastWeek = 'vs last week';
  static const trendNoComparison = '– steady';
  static const hrSteady = '– steady';
  static const hrUp = '▲ trending up';
  static const hrDown = '▼ trending down';

  static const quickStart = 'Quick start';
  static const run = 'Run';
  static const ride = 'Ride';
  static const gym = 'Gym';

  static const recent = 'Recent';
  static const viewAll = 'View all';
  static const notSynced = 'not synced';

  static const offlineBanner = "You're offline — workouts will sync later";
  static const backOnline = 'Back online';

  static const emptyTitle = 'Ready when you are';
  static const emptyBody =
      'Your first workout starts your streak and fills these rings.';
  static const emptyAction = 'Start your first run';

  // ⚠ awaiting design sign-off — no artboard.
  static const noSteps = '—';
  static const connectHealth = 'Connect Health';
  static const errorTitle = "Couldn't load your day";
  static const errorBody = 'Check your connection and try again.';
  static const refreshFailed = "Couldn't refresh — showing saved data";
}

abstract final class HomeDateFormat {
  static String dayLine(DateTime date) => DayFormat.dayLine(date);

  static String syncedAgo(Duration age) {
    if (age.inMinutes < 1) return 'synced just now';
    if (age.inHours < 1) return 'synced ${age.inMinutes} min ago';
    if (age.inDays < 1) return 'synced ${age.inHours} h ago';
    return 'synced ${age.inDays} d ago';
  }

  static String relativeDay(DateTime at, DateTime now) =>
      DayFormat.relativeDay(at, now);
}
