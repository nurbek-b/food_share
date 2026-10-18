import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/errors/failures.dart';
import 'package:food_share/core/services/location_service.dart';
import 'package:food_share/features/batch/domain/entities/batch_entity.dart';
import 'package:food_share/features/feed/domain/entities/feed_page.dart';
import 'package:food_share/features/feed/domain/usecases/get_nearby_batches_page.dart';
import 'package:food_share/features/feed/presentation/bloc/feed_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPage extends Mock implements GetNearbyBatchesPage {}

class _MockLocation extends Mock implements LocationService {}

BatchEntity _batch(String id, {int remaining = 5}) {
  final now = DateTime(2026, 10, 16, 12);
  return BatchEntity(
    id: id,
    sellerId: 's',
    sellerName: 'Seller',
    title: 'Dish $id',
    description: '',
    imageUrls: const [],
    price: 100,
    totalQuantity: 10,
    remainingQuantity: remaining,
    reservedQuantity: 0,
    soldQuantity: 0,
    status: BatchStatus.available,
    category: 'main',
    cookedAt: now,
    availabilityTime: now,
    latitude: 42.87,
    longitude: 74.59,
    geohash: 'txt5bvkem',
    createdAt: now,
  );
}

List<BatchEntity> _batches(String prefix, int count) => [
  for (var i = 0; i < count; i++) _batch('$prefix$i'),
];

FeedPage _page(List<BatchEntity> batches, {required bool hasMore}) => FeedPage(
  batches: batches,
  nextCursor: batches.isEmpty
      ? null
      : FeedCursor(createdAt: batches.last.createdAt, id: batches.last.id),
  hasMore: hasMore,
);

void main() {
  late _MockGetPage getPage;
  late _MockLocation location;

  setUpAll(() {
    registerFallbackValue(
      FeedCursor(createdAt: DateTime(2026), id: 'fallback'),
    );
  });

  setUp(() {
    getPage = _MockGetPage();
    location = _MockLocation();
    when(() => location.getCurrentPosition()).thenAnswer(
      (_) async => Position(
        latitude: 42.87,
        longitude: 74.59,
        timestamp: DateTime(2026, 10, 16),
        accuracy: 1,
        altitude: 0,
        altitudeAccuracy: 1,
        heading: 0,
        headingAccuracy: 1,
        speed: 0,
        speedAccuracy: 1,
      ),
    );
  });

  void stubPage(Either<Failure, FeedPage> Function(FeedCursor? cursor) answer) {
    when(
      () => getPage(
        lat: any(named: 'lat'),
        lng: any(named: 'lng'),
        radiusMeters: any(named: 'radiusMeters'),
        pageSize: any(named: 'pageSize'),
        category: any(named: 'category'),
        cursor: any(named: 'cursor'),
      ),
    ).thenAnswer(
      (inv) async => answer(inv.namedArguments[#cursor] as FeedCursor?),
    );
  }

  FeedBloc build() =>
      FeedBloc(getNearbyBatchesPage: getPage, locationService: location);

  test('loads the first page on start', () async {
    stubPage((_) => Right(_page(_batches('a', 12), hasMore: true)));
    final bloc = build()..add(const FeedStarted());
    await pumpEventQueue();

    expect(bloc.state.batches.length, 12);
    expect(bloc.state.hasMore, isTrue);
    expect(bloc.state.isLoading, isFalse);
    expect(bloc.state.isLoadingMore, isFalse);
    await bloc.close();
  });

  test('FeedLoadMore appends the next page using the cursor', () async {
    final seen = <FeedCursor?>[];
    stubPage((cursor) {
      seen.add(cursor);
      return cursor == null
          ? Right(_page(_batches('a', 12), hasMore: true))
          : Right(_page(_batches('b', 5), hasMore: false));
    });
    final bloc = build()..add(const FeedStarted());
    await pumpEventQueue();
    bloc.add(const FeedLoadMore());
    await pumpEventQueue();

    expect(bloc.state.batches.length, 17);
    expect(bloc.state.hasMore, isFalse);
    expect(seen.first, isNull);
    expect(seen.last?.id, 'a11');
    await bloc.close();
  });

  test('does nothing once there are no more pages', () async {
    stubPage((_) => Right(_page(_batches('a', 3), hasMore: false)));
    final bloc = build()..add(const FeedStarted());
    await pumpEventQueue();
    clearInteractions(getPage);

    bloc.add(const FeedLoadMore());
    await pumpEventQueue();

    verifyNever(
      () => getPage(
        lat: any(named: 'lat'),
        lng: any(named: 'lng'),
        radiusMeters: any(named: 'radiusMeters'),
        pageSize: any(named: 'pageSize'),
        category: any(named: 'category'),
        cursor: any(named: 'cursor'),
      ),
    );
    expect(bloc.state.batches.length, 3);
    await bloc.close();
  });

  test('keeps fetching while a sparse page shows too few dishes', () async {
    var call = 0;
    stubPage((_) {
      call++;
      // Two dishes per page survive the radius trim; the server still has more.
      return Right(_page(_batches('p$call-', 2), hasMore: call < 3));
    });
    final bloc = build()..add(const FeedStarted());
    await pumpEventQueue();

    expect(call, 3);
    expect(bloc.state.batches.length, 6);
    expect(bloc.state.hasMore, isFalse);
    await bloc.close();
  });

  test('changing the radius restarts from the first page', () async {
    final cursors = <FeedCursor?>[];
    stubPage((cursor) {
      cursors.add(cursor);
      return Right(_page(_batches('a', 12), hasMore: true));
    });
    final bloc = build()..add(const FeedStarted());
    await pumpEventQueue();
    bloc.add(const FeedRadiusChanged(3000));
    await pumpEventQueue();

    expect(bloc.state.radiusMeters, 3000);
    expect(bloc.state.batches.length, 12); // replaced, not appended
    expect(cursors.last, isNull);
    await bloc.close();
  });

  test('a failed first page surfaces the error', () async {
    stubPage((_) => const Left(ServerFailure('boom')));
    final bloc = build()..add(const FeedStarted());
    await pumpEventQueue();

    expect(bloc.state.errorMessage, 'boom');
    expect(bloc.state.batches, isEmpty);
    expect(bloc.state.isLoading, isFalse);
    await bloc.close();
  });

  test('does not duplicate dishes that appear on two pages', () async {
    stubPage((cursor) {
      return cursor == null
          ? Right(_page(_batches('a', 12), hasMore: true))
          : Right(_page([_batch('a11'), _batch('new')], hasMore: false));
    });
    final bloc = build()..add(const FeedStarted());
    await pumpEventQueue();
    bloc.add(const FeedLoadMore());
    await pumpEventQueue();

    expect(bloc.state.batches.length, 13);
    expect(bloc.state.batches.where((b) => b.id == 'a11').length, 1);
    await bloc.close();
  });
}
