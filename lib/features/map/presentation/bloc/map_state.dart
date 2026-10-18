part of 'map_bloc.dart';

class MapState extends Equatable {
  final List<BatchEntity> batches;
  final bool isLoading;
  final String? errorMessage;
  final double? userLat;
  final double? userLng;
  final String? selectedBatchId;

  const MapState({
    this.batches = const [],
    this.isLoading = false,
    this.errorMessage,
    this.userLat,
    this.userLng,
    this.selectedBatchId,
  });

  BatchEntity? get selectedBatch {
    if (selectedBatchId == null) return null;
    for (final b in batches) {
      if (b.id == selectedBatchId) return b;
    }
    return null;
  }

  MapState copyWith({
    List<BatchEntity>? batches,
    bool? isLoading,
    String? errorMessage,
    double? userLat,
    double? userLng,
    String? selectedBatchId,
    bool clearError = false,
    bool clearSelection = false,
  }) {
    return MapState(
      batches: batches ?? this.batches,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      selectedBatchId: clearSelection
          ? null
          : (selectedBatchId ?? this.selectedBatchId),
    );
  }

  @override
  List<Object?> get props => [
    batches,
    isLoading,
    errorMessage,
    userLat,
    userLng,
    selectedBatchId,
  ];
}
