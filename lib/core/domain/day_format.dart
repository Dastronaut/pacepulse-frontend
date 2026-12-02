import 'common_copy.dart';

abstract final class DayFormat {
  static String dayLine(DateTime date) =>
      '${CommonCopy.weekdays[date.weekday - 1]} ${date.day} '
      '${CommonCopy.months[date.month - 1]}';

  static String relativeDay(DateTime at, DateTime now) {
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(at.year, at.month, at.day)).inDays;
    if (days == 0) return CommonCopy.today;
    if (days == 1) return CommonCopy.yesterday;
    if (days < 7) return CommonCopy.weekdays[at.weekday - 1];
    return dayLine(at);
  }
}
