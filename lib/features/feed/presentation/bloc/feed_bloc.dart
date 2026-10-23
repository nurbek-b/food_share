import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../domain/entities/feed_page.dart';
import '../../domain/usecases/get_nearby_batches_page.dart';

part 'feed_event.dart';
part 'feed_state.dart';

/// Drives the endless nearby feed.
///
/// The user's location is read once; after that the feed is loaded one page at
/// a time (newest first, `pageSize` dishes per request) and [FeedLoadMore]
/// fetches the next page when the list is scrolled near its end. Changing the
/// category or radius starts again from the first page.
///
/// A server page can contain dishes that the client then hides (outside the
/// exact radius, or sold out while "only available" is on), so a request keeps
/// fetching up to [_maxPagesPerRequest] pages until enough new dishes are
/// visible — otherwise a sparse page would leave the list looking finished
/// while more results exist.
class FeedBloc extends Bloc<FeedEvent, FeedState> {
  static const int pageSize = 12;
  static const int _minNewVisible = 6;
  static const int _maxPagesPerRequest = 4;

  final GetNearbyBatchesPage getNearbyBatchesPage;
  final LocationService locationService;

  /// Bumped whenever the list is reset, so a slow response that belongs to an
  /// older filter/radius can never be appended to the new list.
  int _generation = 0;

  FeedBloc({required this.getNearbyBatchesPage, required this.locationService})
    : super(const FeedState()) {
    on<FeedStarted>(_onStarted, transformer: restartable());
    on<FeedRefreshed>(_onStarted, transformer: restartable());
    on<FeedCategoryFilterChanged>(
      _onCategoryChanged,
      transformer: restartable(),
    );
    on<FeedRadiusChanged>(_onRadiusChanged, transformer: restartable());
    on<FeedFiltersReset>(_onFiltersReset, transformer: restartable());
    on<FeedAvailableOnlyToggled>(_onAvailableOnlyToggled);
    on<FeedStatusFilterChanged>(_onStatusChanged);
    on<FeedLoadMore>(_onLoadMore, transformer: droppable());
  }

  Future<void> _onStarted(FeedEvent event, Emitter<FeedState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final position = await locationService.getCurrentPosition();
      emit(
        state.copyWith(userLat: position.latitude, userLng: position.longitude),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: ErrorMapper.userMessage(e),
        ),
      );
      return;
    }
    await _fetch(emit, reset: true);
  }

  Future<void> _onCategoryChanged(
    FeedCategoryFilterChanged event,
    Emitter<FeedState> emit,
  ) async {
    Analytics.event(AnalyticsEvents.feedCategoryChanged, {
      'category': event.category?.toString() ?? 'all',
    });
    emit(
      event.category == null
          ? state.copyWith(clearCategoryFilter: true)
          : state.copyWith(categoryFilter: event.category),
    );
    await _fetch(emit, reset: true);
  }

  Future<void> _onRadiusChanged(
    FeedRadiusChanged event,
    Emitter<FeedState> emit,
  ) async {
    Analytics.event(AnalyticsEvents.feedRadiusChanged, {
      'meters': event.radiusMeters,
    });
    emit(state.copyWith(radiusMeters: event.radiusMeters));
    await _fetch(emit, reset: true);
  }

  Future<void> _onFiltersReset(
    FeedFiltersReset event,
    Emitter<FeedState> emit,
  ) async {
    emit(
      state.copyWith(
        clearCategoryFilter: true,
        availableOnly: false,
        clearStatusFilter: true,
        radiusMeters: AppConstants.defaultFeedRadiusMeters,
      ),
    );
    await _fetch(emit, reset: true);
  }

  void _onAvailableOnlyToggled(
    FeedAvailableOnlyToggled event,
    Emitter<FeedState> emit,
  ) {
    emit(state.copyWith(availableOnly: event.availableOnly));
    // Turning the filter on can leave the loaded part of the list nearly empty.
    if (state.hasMore && state.visibleBatches.length < _minNewVisible) {
      add(const FeedLoadMore());
    }
  }

  void _onStatusChanged(
    FeedStatusFilterChanged event,
    Emitter<FeedState> emit,
  ) {
    emit(
      state.copyWith(
        statusFilter: event.status,
        clearStatusFilter: event.status == null,
      ),
    );
    if (state.hasMore && state.visibleBatches.length < _minNewVisible) {
      add(const FeedLoadMore());
    }
  }

  Future<void> _onLoadMore(FeedLoadMore event, Emitter<FeedState> emit) async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    await _fetch(emit, reset: false);
  }

  /// Fetches the first page ([reset]) or the following one(s).
  Future<void> _fetch(Emitter<FeedState> emit, {required bool reset}) async {
    final lat = state.userLat;
    final lng = state.userLng;
    if (lat == null || lng == null) return;

    final generation = reset ? ++_generation : _generation;
    if (reset) {
      emit(
        state.copyWith(
          isLoading: true,
          isLoadingMore: false,
          batches: const [],
          hasMore: true,
          clearCursor: true,
          clearError: true,
        ),
      );
    } else {
      emit(state.copyWith(isLoadingMore: true, clearError: true));
    }

    var cursor = reset ? null : state.cursor;
    var loaded = List<BatchEntity>.of(reset ? const [] : state.batches);
    var hasMore = true;
    var newVisible = 0;

    for (var pages = 0; pages < _maxPagesPerRequest && hasMore; pages++) {
      final result = await getNearbyBatchesPage(
        lat: lat,
        lng: lng,
        radiusMeters: state.radiusMeters,
        pageSize: pageSize,
        category: state.categoryFilter,
        cursor: cursor,
      );
      if (generation != _generation) return; // superseded by a newer reset

      final page = result.fold<FeedPage?>((_) => null, (p) => p);
      if (page == null) {
        final message = result.fold<String>((f) => f.message, (_) => '');
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            batches: loaded,
            cursor: cursor,
            hasMore: hasMore,
            errorMessage: message,
          ),
        );
        return;
      }

      final known = loaded.map((b) => b.id).toSet();
      final fresh = page.batches.where((b) => !known.contains(b.id)).toList();
      loaded = [...loaded, ...fresh];
      newVisible += fresh
          .where((b) => !state.availableOnly || b.isOrderable)
          .length;
      cursor = page.nextCursor;
      hasMore = page.hasMore;

      // Show what we have as soon as there is something to look at.
      emit(
        state.copyWith(
          isLoading: false,
          batches: loaded,
          cursor: cursor,
          hasMore: hasMore,
        ),
      );
      if (newVisible >= _minNewVisible) break;
    }

    if (generation != _generation) return;
    emit(state.copyWith(isLoading: false, isLoadingMore: false));
  }
}
