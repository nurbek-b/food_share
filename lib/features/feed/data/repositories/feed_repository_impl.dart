import 'package:dartz/dartz.dart';

import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../domain/entities/feed_page.dart';
import '../../domain/repositories/feed_repository.dart';
import '../../domain/services/feed_ranking_service.dart';
import '../datasources/feed_remote_data_source.dart';

class FeedRepositoryImpl implements FeedRepository {
  final FeedRemoteDataSource remoteDataSource;

  FeedRepositoryImpl(this.remoteDataSource);

  @override
  Stream<Either<Failure, List<BatchEntity>>> watchNearbyBatches({
    required double lat,
    required double lng,
    required double radiusMeters,
  }) async* {
    try {
      await for (final batches in remoteDataSource.watchNearbyBatches(
        lat: lat,
        lng: lng,
        radiusMeters: radiusMeters,
      )) {
        final ranked = FeedRankingService.rank(
          batches: batches,
          userLat: lat,
          userLng: lng,
        );
        yield Right(ranked);
      }
    } catch (e) {
      yield Left(ErrorMapper.toFailure(e, null, 'FeedRepository.watch'));
    }
  }

  @override
  Future<Either<Failure, FeedPage>> getNearbyBatchesPage({
    required double lat,
    required double lng,
    required double radiusMeters,
    required int pageSize,
    String? category,
    FeedCursor? cursor,
  }) async {
    try {
      final raw = await remoteDataSource.fetchNearbyBatchesPage(
        lat: lat,
        lng: lng,
        radiusMeters: radiusMeters,
        pageSize: pageSize,
        category: category,
        afterCreatedAt: cursor?.createdAt,
        afterId: cursor?.id,
      );
      // The query returns whole geohash cells (a square), so trim to the
      // exact circle the buyer asked for.
      final within = raw
          .where(
            (b) =>
                GeoUtils.haversineMeters(
                  lat1: lat,
                  lon1: lng,
                  lat2: b.latitude,
                  lon2: b.longitude,
                ) <=
                radiusMeters,
          )
          .toList();
      final last = raw.isEmpty ? null : raw.last;
      return Right(
        FeedPage(
          batches: within,
          nextCursor: last == null
              ? cursor
              : FeedCursor(createdAt: last.createdAt, id: last.id),
          hasMore: raw.length >= pageSize,
        ),
      );
    } catch (e) {
      return Left(ErrorMapper.toFailure(e, null, 'FeedRepository.page'));
    }
  }
}
