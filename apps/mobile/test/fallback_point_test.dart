import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';

void main() {
  test('a phone on UAE time falls back to the UAE', () {
    expect(fallbackPointFor(const Duration(hours: 4)), uaeConditionsPoint);
  });

  test('India time and any other clock fall back to Kochi', () {
    expect(
      fallbackPointFor(const Duration(hours: 5, minutes: 30)),
      defaultConditionsPoint,
    );
    expect(fallbackPointFor(Duration.zero), defaultConditionsPoint);
  });
}
