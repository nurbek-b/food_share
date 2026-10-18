import 'package:equatable/equatable.dart';

import '../../../batch/domain/entities/batch_entity.dart';

/// Where the next page starts: just after the last batch of the previous one
/// in `createdAt DESC, id DESC` order.
class FeedCursor extends Equatable {
  final DateTime createdAt;
  final String id;

  const FeedCursor({required this.createdAt, required this.id});

  @override
  List<Object?> get props => [createdAt, id];
}

/// One page of the nearby feed.
class FeedPage extends Equatable {
  /// Batches of this page that are within the requested radius (the server
  /// query returns whole geohash cells, so some raw results are dropped).
  final List<BatchEntity> batches;

  /// Cursor to pass for the next page.
  final FeedCursor? nextCursor;

  /// False once the server returned fewer documents than requested.
  final bool hasMore;

  const FeedPage({
    required this.batches,
    required this.nextCursor,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [batches, nextCursor, hasMore];
}
