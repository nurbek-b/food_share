import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/feed_page.dart';
import '../repositories/feed_repository.dart';

/// Loads one page of the endless nearby feed (newest first).
class GetNearbyBatchesPage {
  final FeedRepository repository;
  GetNearbyBatchesPage(this.repository);

  Future<Either<Failure, FeedPage>> call({
    required double lat,
    required double lng,
    required double radiusMeters,
    required int pageSize,
    String? category,
    FeedCursor? cursor,
  }) {
    return repository.getNearbyBatchesPage(
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
      pageSize: pageSize,
      category: category,
      cursor: cursor,
    );
  }
}
