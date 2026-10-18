/// Google API key for the *web-service* calls made from Dart by
/// the address picker (Places autocomplete + Geocoding). The native Maps
/// SDK keys live in AppDelegate.swift / AndroidManifest.xml.
///
/// Put it in `.env` (git-ignored, template: `.env.example`) and run with
///   flutter run --dart-define-from-file=.env
/// Never commit it.
/// The key must have "Places API (New)" and "Geocoding API" enabled.
class MapsConfig {
  MapsConfig._();

  static const apiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
  static bool get hasKey => apiKey.isNotEmpty;
}
