import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/services/google_places_service.dart';

void main() {
  test('parses place predictions, skips query predictions', () {
    final res = GooglePlacesService.parseSuggestions({
      'suggestions': [
        {
          'placePrediction': {
            'placeId': 'abc',
            'text': {'text': 'Токтогула 12, Бишкек'},
            'structuredFormat': {
              'mainText': {'text': 'Токтогула 12'},
              'secondaryText': {'text': 'Бишкек'},
            },
          },
        },
        {
          'queryPrediction': {
            'text': {'text': 'кафе'},
          },
        },
      ],
    });
    expect(res, hasLength(1));
    expect(res.first.placeId, 'abc');
    expect(res.first.title, 'Токтогула 12');
    expect(res.first.subtitle, 'Бишкек');
  });

  test('parses place details', () {
    final p = GooglePlacesService.parseDetails({
      'location': {'latitude': 42.87, 'longitude': 74.57},
      'formattedAddress': 'Бишкек',
    });
    expect(p!.latitude, 42.87);
    expect(p.longitude, 74.57);
    expect(p.address, 'Бишкек');
    expect(GooglePlacesService.parseDetails({}), isNull);
  });
}
