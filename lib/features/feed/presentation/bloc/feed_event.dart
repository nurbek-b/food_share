part of 'feed_bloc.dart';

sealed class FeedEvent extends Equatable {
  const FeedEvent();
  @override
  List<Object?> get props => [];
}

/// First load: reads the user's location, then fetches page one.
class FeedStarted extends FeedEvent {
  const FeedStarted();
}

/// Pull-to-refresh: same as [FeedStarted].
class FeedRefreshed extends FeedEvent {
  const FeedRefreshed();
}

/// The list was scrolled near its end — fetch the next page.
class FeedLoadMore extends FeedEvent {
  const FeedLoadMore();
}

class FeedCategoryFilterChanged extends FeedEvent {
  final String? category; // null = all
  const FeedCategoryFilterChanged(this.category);
  @override
  List<Object?> get props => [category];
}

class FeedAvailableOnlyToggled extends FeedEvent {
  final bool availableOnly;
  const FeedAvailableOnlyToggled(this.availableOnly);
  @override
  List<Object?> get props => [availableOnly];
}

class FeedStatusFilterChanged extends FeedEvent {
  final int? status; // null = any, see FeedState.stageOf
  const FeedStatusFilterChanged(this.status);
  @override
  List<Object?> get props => [status];
}

/// Clears category, availability and radius back to defaults.
class FeedFiltersReset extends FeedEvent {
  const FeedFiltersReset();
}

class FeedRadiusChanged extends FeedEvent {
  final double radiusMeters;
  const FeedRadiusChanged(this.radiusMeters);
  @override
  List<Object?> get props => [radiusMeters];
}
