part of 'map_bloc.dart';

sealed class MapEvent extends Equatable {
  const MapEvent();
  @override
  List<Object?> get props => [];
}

class MapStarted extends MapEvent {
  const MapStarted();
}

class MapPinSelected extends MapEvent {
  final String batchId;
  const MapPinSelected(this.batchId);
  @override
  List<Object?> get props => [batchId];
}

class MapRadiusChanged extends MapEvent {
  final double radiusMeters;
  const MapRadiusChanged(this.radiusMeters);
  @override
  List<Object?> get props => [radiusMeters];
}

class MapSelectionCleared extends MapEvent {
  const MapSelectionCleared();
}
