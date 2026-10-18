import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../entities/feed_page.dart';

abstract class FeedRepository {
  Stream<Either<Failure, List<BatchEntity>>> watchNearbyBatches({
    required double lat,
    required double lng,
    required double radiusMeters,
  });

  /// One page of batches around the user, newest first (cursor pagination).
  Future<Either<Failure, FeedPage>> getNearbyBatchesPage({
    required double lat,
    required double lng,
    required double radiusMeters,
    required int pageSize,
    String? category,
    FeedCursor? cursor,
  });
}
