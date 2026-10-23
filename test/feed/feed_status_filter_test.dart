import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/features/batch/domain/entities/batch_entity.dart';
import 'package:food_share/features/feed/presentation/bloc/feed_bloc.dart';

BatchEntity _batch(
  String id, {
  BatchStatus status = BatchStatus.available,
  int remaining = 5,
  String category = 'second',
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
    latitude: 42.87,
    longitude: 74.59,
    geohash: 'xyz',
    createdAt: now,
  );
}

void main() {
  final planned = _batch('p', status: BatchStatus.planned);
  final cooking = _batch('c', status: BatchStatus.cooking);
  final ready = _batch('r');
  final soldOut = _batch('s', remaining: 0);
  final paused = _batch('x', status: BatchStatus.paused);
  final all = [planned, cooking, ready, soldOut, paused];

  test('stage of every status', () {
    expect(FeedState.stageOf(planned), 0);
    expect(FeedState.stageOf(cooking), 1);
    expect(FeedState.stageOf(ready), 2);
    expect(FeedState.stageOf(soldOut), 3);
    expect(FeedState.stageOf(paused), 4);
  });

  test('no status filter shows everything', () {
    expect(FeedState(batches: all).visibleBatches, all);
  });

  test('status filter keeps only that stage', () {
    for (var stage = 0; stage < 5; stage++) {
      final shown = FeedState(batches: all, statusFilter: stage).visibleBatches;
      expect(shown, [all[stage]], reason: 'stage $stage');
    }
  });

  test('status and dish type filters combine', () {
    final soup = _batch('soup', category: 'soup');
    final state = FeedState(
      batches: [...all, soup],
      statusFilter: 2,
      categoryFilter: 'soup',
    );
    expect(state.visibleBatches, [soup]);
  });

  test('clearStatusFilter resets it', () {
    final s = FeedState(statusFilter: 1).copyWith(clearStatusFilter: true);
    expect(s.statusFilter, isNull);
  });
}
