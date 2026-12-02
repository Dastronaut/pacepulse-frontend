import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/domain/unit_system.dart';
import 'package:pacepulse/core/domain/value_format.dart';

void main() {
  test('distance in metric and imperial', () {
    expect(ValueFormat.distance(5210), '5.21 km');
    expect(ValueFormat.distance(5210, units: UnitSystem.imperial), '3.24 mi');
    expect(ValueFormat.distanceValue(32600, fractionDigits: 1), '32.6');
  });

  test('clock', () {
    expect(ValueFormat.clock(1721), '28:41');
    expect(ValueFormat.clock(3723), '1:02:03');
    expect(ValueFormat.clock(59), '0:59');
  });

  test('minutes rounds to whole minutes', () {
    expect(ValueFormat.minutes(2700), '45 min');
    expect(ValueFormat.minutes(89), '1 min');
  });

  test('pace in metric and imperial', () {
    expect(ValueFormat.pace(331), '5:31 /km');
    expect(ValueFormat.pace(331, units: UnitSystem.imperial), '8:53 /mi');
  });

  test('speed in metric and imperial', () {
    expect(ValueFormat.speed(26.8 / 3.6), '26.8 km/h');
    expect(
      ValueFormat.speed(26.8 / 3.6, units: UnitSystem.imperial),
      '16.7 mph',
    );
  });
}
