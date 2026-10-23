import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/services/location_service.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../feed/domain/usecases/watch_nearby_batches.dart';

part 'map_event.dart';
part 'map_state.dart';

/// Same nearby-batches stream as [FeedBloc] but rendered as pins instead of
/// cards — this is the Airbnb-style "see it on a map" view. Deliberately
/// its own bloc rather than sharing FeedBloc's instance, since the map's
/// selected-pin state has nothing to do with the feed's category filters.
class MapBloc extends Bloc<MapEvent, MapState> {
  final WatchNearbyBatches watchNearbyBatches;
  final LocationService locationService;

  StreamSubscription? _batchesSub;

  MapBloc({required this.watchNearbyBatches, required this.locationService})
    : super(const MapState()) {
    on<MapStarted>(_onStarted);
    on<MapPinSelected>(
      (event, emit) => emit(state.copyWith(selectedBatchId: event.batchId)),
    );
    on<MapRadiusChanged>(_onRadiusChanged);
    on<MapSelectionCleared>(
      (event, emit) => emit(state.copyWith(clearSelection: true)),
    );
    on<_MapBatchesUpdated>(
      (event, emit) => emit(
        state.copyWith(
          isLoading: false,
          batches: event.batches,
          clearError: true,
        ),
      ),
    );
    on<_MapErrorReceived>(
      (event, emit) =>
          emit(state.copyWith(isLoading: false, errorMessage: event.message)),
    );
  }

  Future<void> _onStarted(MapStarted event, Emitter<MapState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final position = await locationService.getCurrentPosition();
      emit(
        state.copyWith(userLat: position.latitude, userLng: position.longitude),
      );
      _watch(position.latitude, position.longitude, state.radiusMeters);
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: ErrorMapper.userMessage(e),
        ),
      );
    }
  }

  void _watch(double lat, double lng, double radiusMeters) {
    _batchesSub?.cancel();
    _batchesSub =
        watchNearbyBatches(
          lat: lat,
          lng: lng,
          radiusMeters: radiusMeters,
        ).listen((result) {
          result.fold(
            (failure) => add(_MapErrorReceived(failure.message)),
            (batches) => add(_MapBatchesUpdated(batches)),
          );
        });
  }

  void _onRadiusChanged(MapRadiusChanged event, Emitter<MapState> emit) {
    emit(
      state.copyWith(radiusMeters: event.radiusMeters, clearSelection: true),
    );
    final lat = state.userLat;
    final lng = state.userLng;
    if (lat != null && lng != null) _watch(lat, lng, event.radiusMeters);
  }

  @override
  Future<void> close() {
    _batchesSub?.cancel();
    return super.close();
  }
}

class _MapBatchesUpdated extends MapEvent {
  final List<BatchEntity> batches;
  const _MapBatchesUpdated(this.batches);
  @override
  List<Object?> get props => [batches];
}

class _MapErrorReceived extends MapEvent {
  final String message;
  const _MapErrorReceived(this.message);
  @override
  List<Object?> get props => [message];
}
