import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/maps_config.dart';
import '../utils/app_logger.dart';

/// One autocomplete suggestion.
class PlaceSuggestion {
  final String placeId;
  final String title;
  final String subtitle;
  const PlaceSuggestion({
    required this.placeId,
    required this.title,
    required this.subtitle,
  });
}

/// A resolved place: where it is, and Google's own address string.
class PlaceLocation {
  final double latitude;
  final double longitude;
  final String? address;
  const PlaceLocation(this.latitude, this.longitude, this.address);
}

/// Address search through Google Places API (New): autocomplete + details.
/// Uses the same key as the Geocoding service (`GOOGLE_MAPS_API_KEY`).
class GooglePlacesService {
  GooglePlacesService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<PlaceSuggestion>> autocomplete(
    String query, {
    double? biasLat,
    double? biasLng,
    String language = 'ru',

    /// Only street addresses / streets / buildings (for the address field).
    bool addressOnly = false,
  }) async {
    if (!MapsConfig.hasKey || query.trim().length < 2) return const [];
    final body = <String, dynamic>{
      'input': query.trim(),
      'languageCode': language,
      'includedRegionCodes': ['kg'],
      if (addressOnly)
        'includedPrimaryTypes': ['street_address', 'route', 'premise'],
      if (biasLat != null && biasLng != null)
        'locationBias': {
          'circle': {
            'center': {'latitude': biasLat, 'longitude': biasLng},
            'radius': 30000.0,
          },
        },
    };
    try {
      final res = await _client
          .post(
            Uri.https('places.googleapis.com', '/v1/places:autocomplete'),
            headers: {
              'Content-Type': 'application/json',
              'X-Goog-Api-Key': MapsConfig.apiKey,
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        AppLogger.error('Places.autocomplete', '${res.statusCode} ${res.body}');
        return const [];
      }
      return parseSuggestions(jsonDecode(res.body) as Map<String, dynamic>);
    } catch (e) {
      AppLogger.error('Places.autocomplete', e);
      return const [];
    }
  }

  Future<PlaceLocation?> details(
    String placeId, {
    String language = 'ru',
  }) async {
    if (!MapsConfig.hasKey) return null;
    try {
      final res = await _client
          .get(
            Uri.https('places.googleapis.com', '/v1/places/$placeId', {
              'languageCode': language,
            }),
            headers: {
              'X-Goog-Api-Key': MapsConfig.apiKey,
              'X-Goog-FieldMask': 'location,formattedAddress',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        AppLogger.error('Places.details', '${res.statusCode} ${res.body}');
        return null;
      }
      return parseDetails(jsonDecode(res.body) as Map<String, dynamic>);
    } catch (e) {
      AppLogger.error('Places.details', e);
      return null;
    }
  }

  /// Exposed for tests.
  static List<PlaceSuggestion> parseSuggestions(Map<String, dynamic> json) {
    final out = <PlaceSuggestion>[];
    for (final s in (json['suggestions'] as List? ?? const [])) {
      final p = (s as Map<String, dynamic>)['placePrediction'];
      if (p is! Map<String, dynamic>) continue; // skip query predictions
      final id = p['placeId'] as String?;
      if (id == null) continue;
      final fmt = p['structuredFormat'] as Map<String, dynamic>?;
      final main = (fmt?['mainText'] as Map?)?['text'] as String?;
      final secondary = (fmt?['secondaryText'] as Map?)?['text'] as String?;
      final full = (p['text'] as Map?)?['text'] as String? ?? '';
      out.add(
        PlaceSuggestion(
          placeId: id,
          title: main ?? full,
          subtitle: secondary ?? '',
        ),
      );
    }
    return out;
  }

  static PlaceLocation? parseDetails(Map<String, dynamic> json) {
    final loc = json['location'] as Map<String, dynamic>?;
    if (loc == null) return null;
    return PlaceLocation(
      (loc['latitude'] as num).toDouble(),
      (loc['longitude'] as num).toDouble(),
      json['formattedAddress'] as String?,
    );
  }
}
