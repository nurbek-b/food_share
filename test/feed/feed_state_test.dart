import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/constants/app_constants.dart';
import 'package:food_share/features/batch/domain/entities/batch_entity.dart';
import 'package:food_share/features/feed/presentation/bloc/feed_bloc.dart';

BatchEntity _batch(
  String id, {
  double lat = 42.87,
  double lng = 74.59,
  int remaining = 5,
  BatchStatus status = BatchStatus.available,
  String category = 'main',
}) {
  final now = DateTime(2026, 10, 16, 12);
  return BatchEntity(
    id: id,
    sellerId: 's-$id',
    sellerName: 'Seller $id',
    title: 'Dish $id',
    description: '',
    imageUrls: const [],
    price: 250,
    totalQuantity: 10,
    remainingQuantity: remaining,
    reservedQuantity: 0,
    soldQuantity: 0,
    status: status,
    category: category,
    cookedAt: now,
    availabilityTime: now,
    latitude: lat,
    longitude: lng,
    geohash: 'xyz',
    createdAt: now,
  );
}

void main() {
  const userLat = 42.87;
  const userLng = 74.59;

  group('FeedState.visibleBatches', () {
    test('keeps unavailable dishes (sold out and paused) in the list', () {
      final state = FeedState(
        userLat: userLat,
        userLng: userLng,
        batches: [
          _batch('ok'),
          _batch('sold', remaining: 0),
          _batch('paused', status: BatchStatus.paused),
        ],
      );
      expect(state.visibleBatches.map((b) => b.id).toSet(), {
        'ok',
        'sold',
        'paused',
      });
    });

    test('keeps the server order (newest first) instead of re-sorting', () {
      final state = FeedState(
        userLat: userLat,
        userLng: userLng,
        batches: [
          _batch('sold-new', remaining: 0, lat: 42.95),
          _batch('ok-far', lat: 42.99),
          _batch('ok-near', lat: 42.871),
        ],
      );
      expect(state.visibleBatches.map((b) => b.id), [
        'sold-new',
        'ok-far',
        'ok-near',
      ]);
    });

    test('"available only" hides sold out and paused dishes', () {
      final state = FeedState(
        userLat: userLat,
        userLng: userLng,
        availableOnly: true,
        batches: [
          _batch('ok'),
          _batch('sold', remaining: 0),
          _batch('paused', status: BatchStatus.paused),
        ],
      );
      expect(state.visibleBatches.map((b) => b.id), ['ok']);
    });

    test('category filter still applies', () {
      final state = FeedState(
        categoryFilter: 'dessert',
        batches: [
          _batch('a'),
          _batch('b', category: 'dessert'),
        ],
      );
      expect(state.visibleBatches.map((b) => b.id), ['b']);
    });
  });

  group('radius defaults', () {
    test('default radius means "any distance" and is offered as an option', () {
      expect(
        AppConstants.defaultFeedRadiusMeters,
        AppConstants.allRadiusMeters,
      );
      expect(
        AppConstants.feedRadiusOptionsMeters,
        contains(AppConstants.defaultFeedRadiusMeters),
      );
      expect(const FeedState().radiusMeters, AppConstants.allRadiusMeters);
    });

    test('radius options are ascending', () {
      final options = AppConstants.feedRadiusOptionsMeters;
      for (var i = 1; i < options.length; i++) {
        expect(options[i], greaterThan(options[i - 1]));
      }
    });
  });
}
