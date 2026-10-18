import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/services/google_geocoding_service.dart';

void main() {
  Map<String, dynamic> result(
    List<Map<String, dynamic>> comps, [
    String f = 'Full',
  ]) => {'address_components': comps, 'formatted_address': f};
  Map<String, dynamic> c(String name, String type) => {
    'long_name': name,
    'types': [type],
  };

  test('street + number', () {
    final json = {
      'results': [
        result([c('12', 'street_number'), c('Токтогула', 'route')]),
      ],
    };
    expect(GoogleGeocodingService.parse(json), 'Токтогула 12');
  });

  test('street without number', () {
    final json = {
      'results': [
        result([c('Токтогула', 'route')]),
      ],
    };
    expect(GoogleGeocodingService.parse(json), 'Токтогула');
  });

  test('falls back to formatted address, null on empty', () {
    expect(
      GoogleGeocodingService.parse({
        'results': [
          result([c('Бишкек', 'locality')], 'Бишкек, Кыргызстан'),
        ],
      }),
      'Бишкек, Кыргызстан',
    );
    expect(GoogleGeocodingService.parse({'results': []}), isNull);
  });

  test(
    'prefers a result that has a house number over a street-only first one',
    () {
      final json = {
        'results': [
          result([c('Токтогула', 'route')]),
          result([c('12', 'street_number'), c('Токтогула', 'route')]),
        ],
      };
      expect(GoogleGeocodingService.parse(json), 'Токтогула 12');
    },
  );
}
