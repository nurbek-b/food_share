import '../../../../core/utils/geo_utils.dart';
import '../../../batch/domain/entities/batch_entity.dart';

/// Instagram-style feed ranking: freshness and locality matter more than
/// pure recency of posting. A batch cooked 10 minutes ago two doors down
/// should outrank one posted an hour ago three neighbourhoods over.
///
/// Score = freshnessScore (0-100, decays with age since cookedAt)
///       + proximityScore (0-100, decays with distance)
///       + a small likes bonus (social proof, capped so it can't dominate).
class FeedRankingService {
  FeedRankingService._();

  static List<BatchEntity> rank({
    required List<BatchEntity> batches,
    required double userLat,
    required double userLng,
  }) {
    final scored = batches.map((batch) {
      final score = _score(batch, userLat, userLng);
      return MapEntry(batch, score);
    }).toList();

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }

  static double _score(BatchEntity batch, double userLat, double userLng) {
    if (batch.isSoldOut) return -1; // sold-out batches sink to the bottom

    final ageMinutes = DateTime.now()
        .difference(batch.cookedAt)
        .inMinutes
        .abs();
    final freshnessScore = (100 - ageMinutes / 4.8).clamp(0, 100); // ~0 by 8h

    final distanceMeters = GeoUtils.haversineMeters(
      lat1: userLat,
      lon1: userLng,
      lat2: batch.latitude,
      lon2: batch.longitude,
    );
    final proximityScore = (100 - distanceMeters / 30).clamp(
      0,
      100,
    ); // ~0 by 3km

    final likesBonus = (batch.likesCount).clamp(0, 20).toDouble();

    return freshnessScore + proximityScore + likesBonus;
  }
}
