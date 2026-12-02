import '../../features/paywall/domain/paywall_source.dart';
import '../domain/activity.dart';

/// Paths of the designed Flow 2–7 screens. Shipped screens keep theirs on
/// their own classes.
abstract final class Routes {
  static const workoutStartPath = '/workout/start/:type';
  static String workoutStart(ActivityType type) =>
      workoutStartPath.replaceFirst(':type', type.name);

  static const workoutLivePath = '/workout/live/:type';
  static String workoutLive(ActivityType type) =>
      workoutLivePath.replaceFirst(':type', type.name);

  static const workoutSummaryPath = '/workout/summary/:id';
  static String workoutSummary(String activityId) =>
      _withId(workoutSummaryPath, activityId);

  static const activityDetailPath = '/activity/:id';
  static String activityDetail(String id) => _withId(activityDetailPath, id);

  static const stats = '/stats';
  static const records = '/records';

  static const challengeCreatePath = '/challenge/create';
  static String challengeCreate({String? friendId}) => friendId == null
      ? challengeCreatePath
      : '$challengeCreatePath?friend=${Uri.encodeComponent(friendId)}';

  static const challengeLobbyPath = '/challenge/:id/lobby';
  static String challengeLobby(String id) => _withId(challengeLobbyPath, id);

  static const challengeLivePath = '/challenge/:id/live';
  static String challengeLive(String id) => _withId(challengeLivePath, id);

  static const challengeResultsPath = '/challenge/:id/results';
  static String challengeResults(String id) =>
      _withId(challengeResultsPath, id);

  static const paywallPath = '/paywall';
  static String paywall(PaywallSource source) =>
      '$paywallPath?source=${source.name}';

  static const subscription = '/subscription';
  static const settings = '/settings';
  static const settingsNotifications = '/settings/notifications';
  static const settingsUnits = '/settings/units';
  static const settingsHealth = '/settings/health';
  static const settingsDevices = '/settings/devices';

  static const deviceDetailPath = '/settings/devices/:id';
  static String deviceDetail(String id) => _withId(deviceDetailPath, id);

  static const settingsAbout = '/settings/about';
  static const friends = '/friends';
  static const addFriend = '/friends/add';
  static const feed = '/feed';
  static const inbox = '/inbox';

  static String _withId(String pattern, String id) =>
      pattern.replaceFirst(':id', Uri.encodeComponent(id));
}
