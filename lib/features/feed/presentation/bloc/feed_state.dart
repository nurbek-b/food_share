part of 'feed_bloc.dart';

class FeedState extends Equatable {
  /// Everything loaded so far, in server order (newest first), already
  /// trimmed to the selected radius.
  final List<BatchEntity> batches;

  /// First page of a (re)started list is loading.
  final bool isLoading;

  /// A following page is loading.
  final bool isLoadingMore;

  /// The server may have more pages.
  final bool hasMore;
  final FeedCursor? cursor;

  final String? errorMessage;
  final double? userLat;
  final double? userLng;
  final String? categoryFilter;
  final bool availableOnly;

  /// Dish stage filter: 0 planned, 1 cooking, 2 ready, 3 sold out, 4 paused.
  /// null = any status.
  final int? statusFilter;
  final double radiusMeters;

  const FeedState({
    this.batches = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.cursor,
    this.errorMessage,
    this.userLat,
    this.userLng,
    this.categoryFilter,
    this.availableOnly = false,
    this.statusFilter,
    this.radiusMeters = AppConstants.defaultFeedRadiusMeters,
  });

  /// Stage a dish is on: 0 planned, 1 cooking, 2 ready, 3 sold out, 4 paused.
  static int stageOf(BatchEntity b) {
    if (b.isSoldOut) return 3;
    return switch (b.status) {
      BatchStatus.planned => 0,
      BatchStatus.cooking => 1,
      BatchStatus.available => 2,
      BatchStatus.soldOut => 3,
      BatchStatus.paused => 4,
    };
  }

  /// What the list shows. The category is filtered on the server, so only
  /// "available only" is applied here. Unavailable dishes (sold out / paused)
  /// stay in the list, marked as such. Order is the server's (newest first):
  /// re-sorting loaded items would make them jump around as pages arrive.
  List<BatchEntity> get visibleBatches {
    return batches.where((b) {
      if (categoryFilter != null && b.category != categoryFilter) return false;
      if (availableOnly && !b.isOrderable) return false;
      if (statusFilter != null && stageOf(b) != statusFilter) return false;
      return true;
    }).toList();
  }

  FeedState copyWith({
    List<BatchEntity>? batches,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    FeedCursor? cursor,
    String? errorMessage,
    double? userLat,
    double? userLng,
    String? categoryFilter,
    bool? availableOnly,
    int? statusFilter,
    bool clearStatusFilter = false,
    double? radiusMeters,
    bool clearError = false,
    bool clearCategoryFilter = false,
    bool clearCursor = false,
  }) {
    return FeedState(
      batches: batches ?? this.batches,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      cursor: clearCursor ? null : (cursor ?? this.cursor),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      categoryFilter: clearCategoryFilter
          ? null
          : (categoryFilter ?? this.categoryFilter),
      availableOnly: availableOnly ?? this.availableOnly,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      radiusMeters: radiusMeters ?? this.radiusMeters,
    );
  }

  @override
  List<Object?> get props => [
    batches,
    isLoading,
    isLoadingMore,
    hasMore,
    cursor,
    errorMessage,
    userLat,
    userLng,
    categoryFilter,
    availableOnly,
    statusFilter,
    radiusMeters,
  ];
}
