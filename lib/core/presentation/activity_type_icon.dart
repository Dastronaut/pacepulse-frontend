import 'package:flutter/widgets.dart';

import '../domain/activity.dart';
import '../ui/ui.dart';

IconData activityTypeIcon(ActivityType type) => switch (type) {
  ActivityType.run => PPIcons.route,
  ActivityType.ride => PPIcons.bike,
  ActivityType.walk => PPIcons.footprints,
  ActivityType.gym => PPIcons.dumbbell,
};
