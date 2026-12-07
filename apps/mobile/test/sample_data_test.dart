import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/prototype/sample_data.dart';

void main() {
  test('sample references resolve', () {
    for (final c in SampleData.catches) {
      expect(() => SampleData.speciesById(c.speciesId), returnsNormally);
      expect(() => SampleData.spotById(c.spotId), returnsNormally);
    }
    for (final o in SampleData.offers) {
      expect(() => SampleData.shopById(o.shopId), returnsNormally);
    }
  });

  test('ids are unique', () {
    expect(
      SampleData.species.map((s) => s.id).toSet(),
      hasLength(SampleData.species.length),
    );
    expect(
      SampleData.spots.map((s) => s.id).toSet(),
      hasLength(SampleData.spots.length),
    );
  });

  test('every species has Malayalam and scientific names', () {
    for (final s in SampleData.species) {
      expect(s.malayalam, isNotEmpty);
      expect(s.scientific, contains(' '));
    }
  });
}
