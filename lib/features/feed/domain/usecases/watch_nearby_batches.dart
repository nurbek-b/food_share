import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../repositories/feed_repository.dart';

class WatchNearbyBatches {
  final FeedRepository repository;
  WatchNearbyBatches(this.repository);

  Stream<Either<Failure, List<BatchEntity>>> call({
    required double lat,
    required double lng,
    required double radiusMeters,
  }) {
    return repository.watchNearbyBatches(
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
    );
  }
}
