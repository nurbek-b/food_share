import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/geohash_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../batch/data/models/batch_model.dart';

abstract class FeedRemoteDataSource {
  Stream<List<BatchModel>> watchNearbyBatches({
    required double lat,
    required double lng,
    required double radiusMeters,
  });

  /// One page of batches in the geohash cells around the user, newest first.
  /// Pass [afterCreatedAt] + [afterId] of the previous page's last batch to
  /// continue after it.
  Future<List<BatchModel>> fetchNearbyBatchesPage({
    required double lat,
    required double lng,
    required double radiusMeters,
    required int pageSize,
    String? category,
    DateTime? afterCreatedAt,
    String? afterId,
  });
}

/// Merges the (max 9) geohash-cell range queries needed to cover a radius
/// into a single live stream of candidate batches, then refines with exact
/// haversine distance so results are a true circle, not a lumpy 3x3 grid.
///
/// Query cost: O(9) live listeners regardless of collection size, each
/// backed by a Firestore composite index on `geohash` (see
/// firestore.indexes.json) so each listener's *server-side* cost is
/// O(log n + k) — never a full collection scan.
class FeedRemoteDataSourceImpl implements FeedRemoteDataSource {
  final FirestoreService firestoreService;

  FeedRemoteDataSourceImpl({required this.firestoreService});

  CollectionReference<Map<String, dynamic>> get _batches =>
      firestoreService.collection(FirestorePaths.batches);

  @override
  Stream<List<BatchModel>> watchNearbyBatches({
    required double lat,
    required double lng,
    required double radiusMeters,
  }) {
    final cells = GeohashService.neighborsForRadius(
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
    );
    AppLogger.api('Firestore.snapshots', {
      'path': 'batches',
      'cells': cells.length,
      'radiusMeters': radiusMeters,
    });

    late final StreamController<List<BatchModel>> controller;
    final latestByCell = <String, List<BatchModel>>{};
    final subs = <StreamSubscription>[];

    void emitMerged() {
      final merged = <String, BatchModel>{};
      for (final list in latestByCell.values) {
        for (final batch in list) {
          merged[batch.id] = batch;
        }
      }
      final withinRadius = merged.values.where((batch) {
        final distance = GeoUtils.haversineMeters(
          lat1: lat,
          lon1: lng,
          lat2: batch.latitude,
          lon2: batch.longitude,
        );
        return distance <= radiusMeters;
      }).toList();
      AppLogger.apiResult(
        'Firestore.snapshots batches',
        '${withinRadius.length} within radius',
      );
      controller.add(withinRadius);
    }

    controller = StreamController<List<BatchModel>>.broadcast(
      onListen: () {
        for (final cell in cells) {
          final sub = _batches
              .where('geohash', isGreaterThanOrEqualTo: cell)
              .where('geohash', isLessThan: '$cell~')
              .snapshots()
              .listen((snap) {
                latestByCell[cell] = snap.docs
                    .map((d) => BatchModel.fromJson(d.data(), d.id))
                    .toList();
                emitMerged();
              }, onError: controller.addError);
          subs.add(sub);
        }
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );

    return controller.stream;
  }

  @override
  Future<List<BatchModel>> fetchNearbyBatchesPage({
    required double lat,
    required double lng,
    required double radiusMeters,
    required int pageSize,
    String? category,
    DateTime? afterCreatedAt,
    String? afterId,
  }) async {
    // Every batch stores its geohash prefixes (precisions 3..6) in
    // `geoPrefixes`; one array-contains-any over the (up to 9) cells around
    // the user replaces the live per-cell range queries, and unlike those it
    // can be ordered by createdAt and paged with a cursor.
    final cells = GeohashService.neighborsForRadius(
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
      minPrecision: GeohashService.feedPrefixLengths.first,
      maxPrecision: GeohashService.feedPrefixLengths.last,
    );
    AppLogger.api('Firestore.get page', {
      'path': 'batches',
      'cells': cells.length,
      'radiusMeters': radiusMeters,
      'category': category,
      'after': afterId,
    });

    Query<Map<String, dynamic>> query = _batches.where(
      'geoPrefixes',
      arrayContainsAny: cells,
    );
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    query = query
        .orderBy('createdAt', descending: true)
        .orderBy(FieldPath.documentId, descending: true)
        .limit(pageSize);
    if (afterCreatedAt != null && afterId != null) {
      query = query.startAfter([Timestamp.fromDate(afterCreatedAt), afterId]);
    }

    final snap = await query.get();
    final batches = snap.docs
        .map((d) => BatchModel.fromJson(d.data(), d.id))
        .toList();
    AppLogger.apiResult(
      'Firestore.get page',
      '${batches.length} docs (limit $pageSize)',
    );
    return batches;
  }
}
