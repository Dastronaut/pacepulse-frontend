import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/domain/activity.dart';
import 'package:pacepulse/core/presentation/activity_type_icon.dart';
import 'package:pacepulse/core/ui/ui.dart';

void main() {
  test("maps each activity type to Home's icon", () {
    expect(activityTypeIcon(ActivityType.run), PPIcons.route);
    expect(activityTypeIcon(ActivityType.ride), PPIcons.bike);
    expect(activityTypeIcon(ActivityType.walk), PPIcons.footprints);
    expect(activityTypeIcon(ActivityType.gym), PPIcons.dumbbell);
  });
}
