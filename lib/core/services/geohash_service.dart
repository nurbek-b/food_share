/// Standard base32 geohash encode/decode plus a radius-to-neighbor-cells
/// helper used by the feed's live nearby-batches query.
///
/// Firestore range queries can only filter on one field's lexicographic
/// range at a time, so "nearby" is implemented as: pick a geohash precision
/// whose cell width roughly matches the requested radius, geohash-encode a
/// 3x3 grid of cells centered on the user (up to 9 cells), then run one
/// `where(geohash >= cell && geohash < cell + '~')` range query per cell
/// and merge the results client-side. `~` sorts after every base32 digit,
/// so it's a safe "upper bound" character for a prefix range query.
class GeohashService {
  GeohashService._();

  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  static String encode(double lat, double lng, {int precision = 9}) {
    double latMin = -90, latMax = 90;
    double lngMin = -180, lngMax = 180;
    final buffer = StringBuffer();
    bool isEven = true;
    int bit = 0;
    int ch = 0;

    while (buffer.length < precision) {
      if (isEven) {
        final mid = (lngMin + lngMax) / 2;
        if (lng >= mid) {
          ch |= (1 << (4 - bit));
          lngMin = mid;
        } else {
          lngMax = mid;
        }
      } else {
        final mid = (latMin + latMax) / 2;
        if (lat >= mid) {
          ch |= (1 << (4 - bit));
          latMin = mid;
        } else {
          latMax = mid;
        }
      }
      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        buffer.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }
    return buffer.toString();
  }

  static _Bounds _decodeBounds(String geohash) {
    double latMin = -90, latMax = 90;
    double lngMin = -180, lngMax = 180;
    bool isEven = true;

    for (final char in geohash.split('')) {
      final idx = _base32.indexOf(char);
      if (idx == -1) continue;
      for (int n = 4; n >= 0; n--) {
        final bitN = (idx >> n) & 1;
        if (isEven) {
          final mid = (lngMin + lngMax) / 2;
          if (bitN == 1) {
            lngMin = mid;
          } else {
            lngMax = mid;
          }
        } else {
          final mid = (latMin + latMax) / 2;
          if (bitN == 1) {
            latMin = mid;
          } else {
            latMax = mid;
          }
        }
        isEven = !isEven;
      }
    }
    return _Bounds(
      latMin: latMin,
      latMax: latMax,
      lngMin: lngMin,
      lngMax: lngMax,
    );
  }

  /// Returns up to 9 geohash cell prefixes (the cell containing
  /// `(lat, lng)` plus its 8 neighbors) at a precision chosen so each
  /// cell's width is at least [radiusMeters] — guaranteeing the 3x3 grid
  /// fully covers the query circle for typical neighbourhood radii.
  ///
  /// [minPrecision]/[maxPrecision] clamp the chosen precision, e.g. the paged
  /// feed only stores prefixes for precisions in [feedPrefixLengths].
  static List<String> neighborsForRadius({
    required double lat,
    required double lng,
    required double radiusMeters,
    int minPrecision = 1,
    int maxPrecision = 9,
  }) {
    final precision = _precisionForRadius(
      radiusMeters,
    ).clamp(minPrecision, maxPrecision);
    final center = encode(lat, lng, precision: precision);
    final bounds = _decodeBounds(center);
    final latDelta = bounds.latMax - bounds.latMin;
    final lngDelta = bounds.lngMax - bounds.lngMin;

    final cells = <String>{};
    for (int dLat = -1; dLat <= 1; dLat++) {
      for (int dLng = -1; dLng <= 1; dLng++) {
        var neighborLat = lat + dLat * latDelta;
        var neighborLng = lng + dLng * lngDelta;
        neighborLat = neighborLat.clamp(-90.0, 90.0);
        if (neighborLng > 180) neighborLng -= 360;
        if (neighborLng < -180) neighborLng += 360;
        cells.add(encode(neighborLat, neighborLng, precision: precision));
      }
    }
    return cells.toList();
  }

  /// Geohash prefix lengths stored on every batch as `geoPrefixes`, so the
  /// paged feed can ask "batches in any of these cells" with a single
  /// `array-contains-any` query ordered by `createdAt` (a geohash range query
  /// can't be combined with another sort order).
  ///
  /// Precision 3 ≈ 156 km cells, 6 ≈ 1.2 km cells.
  static const List<int> feedPrefixLengths = [3, 4, 5, 6];

  /// The `geoPrefixes` value for a full-precision [geohash].
  static List<String> feedPrefixes(String geohash) => [
    for (final n in feedPrefixLengths)
      if (geohash.length >= n) geohash.substring(0, n),
  ];

  /// Approximate geohash cell width in meters by precision level (at the
  /// equator; good enough for choosing a precision, not for exact math).
  static int _precisionForRadius(double radiusMeters) {
    const cellWidths = <int, double>{
      1: 5000000,
      2: 1250000,
      3: 156000,
      4: 39100,
      5: 4890,
      6: 1220,
      7: 153,
      8: 38.2,
      9: 4.77,
    };
    var chosen = 1;
    for (final entry in cellWidths.entries) {
      if (entry.value >= radiusMeters) chosen = entry.key;
    }
    return chosen;
  }
}

class _Bounds {
  final double latMin, latMax, lngMin, lngMax;
  const _Bounds({
    required this.latMin,
    required this.latMax,
    required this.lngMin,
    required this.lngMax,
  });
}
