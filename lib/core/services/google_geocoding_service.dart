import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/maps_config.dart';
import '../utils/app_logger.dart';

/// Reverse geocoding through the Google Geocoding API (same key as the
/// address picker): coordinates -> a short street address.
class GoogleGeocodingService {
  GoogleGeocodingService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// "улица дом" for the point. Tries exact addresses first (street +
  /// house number), then streets, then anything. Returns null on failure
  /// (no key, offline, quota, nothing found).
  Future<String?> reverse(
    double lat,
    double lng, {
    String language = 'ru',
  }) async {
    if (!MapsConfig.hasKey) return null;
    for (final types in const [
      'street_address|premise|subpremise',
      'route',
      null,
    ]) {
      final json = await _fetch(lat, lng, language, types);
      if (json == null) return null; // hard failure: don't retry
      final line = parse(json);
      if (line != null) return line;
    }
    return null;
  }

  /// Decoded response, or null on a hard failure. ZERO_RESULTS is an empty
  /// (but valid) response.
  Future<Map<String, dynamic>?> _fetch(
    double lat,
    double lng,
    String language,
    String? resultType,
  ) async {
    final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'latlng': '$lat,$lng',
      'language': language,
      'result_type': ?resultType,
      'key': MapsConfig.apiKey,
    });
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final status = json['status'];
      if (status == 'OK' || status == 'ZERO_RESULTS') return json;
      AppLogger.error('Geocoding', '$status ${json['error_message'] ?? ''}');
      return null;
    } catch (e) {
      AppLogger.error('Geocoding', e);
      return null;
    }
  }

  /// Exposed for tests.
  static String? parse(Map<String, dynamic> json) {
    final results = (json['results'] as List?) ?? const [];
    if (results.isEmpty) return null;
    String? component(Map<String, dynamic> r, String type) {
      for (final c in (r['address_components'] as List? ?? const [])) {
        if ((c['types'] as List).contains(type)) {
          return c['long_name'] as String?;
        }
      }
      return null;
    }

    String? line(Map<String, dynamic> r, {required bool needNumber}) {
      final route = component(r, 'route');
      if (route == null || route.isEmpty) return null;
      final number = component(r, 'street_number');
      if (needNumber && (number == null || number.isEmpty)) return null;
      return [route, number].where((e) => e != null && e.isNotEmpty).join(' ');
    }

    // 1) a result with street AND house number, 2) any street, 3) fallback.
    for (final raw in results) {
      final l = line(raw as Map<String, dynamic>, needNumber: true);
      if (l != null) return l;
    }
    for (final raw in results) {
      final l = line(raw as Map<String, dynamic>, needNumber: false);
      if (l != null) return l;
    }
    return (results.first as Map<String, dynamic>)['formatted_address']
        as String?;
  }
}
