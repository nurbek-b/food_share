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

class MapSelectionCleared extends MapEvent {
  const MapSelectionCleared();
}
