import 'dart:math' as math;

enum DistanceTier { sameBuilding, walkable, nearby, far }

extension DistanceTierX on DistanceTier {
  String get label => switch (this) {
    DistanceTier.sameBuilding => 'Same building',
    DistanceTier.walkable => 'Walking distance',
    DistanceTier.nearby => 'Nearby',
    DistanceTier.far => 'A bit further',
  };
}

class GeoUtils {
  GeoUtils._();

  static const double _earthRadiusMeters = 6371000;

  /// Great-circle distance between two points, in meters.
  static double haversineMeters({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  static double _degToRad(double deg) => deg * (math.pi / 180);

  /// Airbnb-style locality tiers — same building beats "300m away" as a
  /// trust signal, so this is shown instead of a raw distance number.
  static DistanceTier classifyTier(double distanceMeters) {
    if (distanceMeters < 50) return DistanceTier.sameBuilding;
    if (distanceMeters < 500) return DistanceTier.walkable;
    if (distanceMeters < 2000) return DistanceTier.nearby;
    return DistanceTier.far;
  }
}
