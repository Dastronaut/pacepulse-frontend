import 'common_copy.dart';
import 'unit_system.dart';

abstract final class ValueFormat {
  static const metersPerMile = 1609.344;

  static String distanceUnit(UnitSystem units) =>
      units == UnitSystem.metric ? CommonCopy.km : CommonCopy.mi;

  static String distanceValue(
    double meters, {
    UnitSystem units = UnitSystem.metric,
    int fractionDigits = 2,
  }) {
    final value = units == UnitSystem.metric
        ? meters / 1000
        : meters / metersPerMile;
    return value.toStringAsFixed(fractionDigits);
  }

  static String distance(
    double meters, {
    UnitSystem units = UnitSystem.metric,
    int fractionDigits = 2,
  }) =>
      '${distanceValue(meters, units: units, fractionDigits: fractionDigits)} '
      '${distanceUnit(units)}';

  static String clock(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    final mm = h > 0 ? m.toString().padLeft(2, '0') : m.toString();
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  static String minutes(int seconds) =>
      '${(seconds / 60).round()} ${CommonCopy.min}';

  static String pace(
    double secondsPerKm, {
    UnitSystem units = UnitSystem.metric,
  }) {
    if (units == UnitSystem.metric) {
      return '${clock(secondsPerKm.round())} ${CommonCopy.perKm}';
    }
    final perMile = secondsPerKm * metersPerMile / 1000;
    return '${clock(perMile.round())} ${CommonCopy.perMi}';
  }

  static String speed(
    double metersPerSecond, {
    UnitSystem units = UnitSystem.metric,
  }) {
    if (units == UnitSystem.metric) {
      return '${(metersPerSecond * 3.6).toStringAsFixed(1)} ${CommonCopy.kmPerHour}';
    }
    final mph = metersPerSecond * 3600 / metersPerMile;
    return '${mph.toStringAsFixed(1)} ${CommonCopy.mph}';
  }
}
