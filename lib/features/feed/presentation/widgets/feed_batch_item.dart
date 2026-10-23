import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../batch/domain/usecases/batch_usecases.dart';
import '../../../batch/presentation/widgets/comments_sheet.dart';
import 'batch_feed_card.dart';

/// One full-width dish card wired to likes, comments, ordering and the seller
/// page. Shared by the main feed and the "Subscriptions" tab.
class FeedBatchItem extends StatelessWidget {
  final BatchEntity batch;
  final double? userLat;
  final double? userLng;
  const FeedBatchItem({
    super.key,
    required this.batch,
    this.userLat,
    this.userLng,
  });

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.user?.id;
    return StreamBuilder<bool>(
      stream: userId == null
          ? const Stream.empty()
          : sl<BatchRepositoryLikeWatcher>().watch(
              batchId: batch.id,
              userId: userId,
            ),
      builder: (context, likeSnapshot) {
        return BatchFeedCard(
          batch: batch,
          distanceMeters: userLat == null || userLng == null
              ? null
              : GeoUtils.haversineMeters(
                  lat1: userLat!,
                  lon1: userLng!,
                  lat2: batch.latitude,
                  lon2: batch.longitude,
                ),
          isLiked: likeSnapshot.data ?? false,
          isOwn: userId != null && batch.sellerId == userId,
          onTap: () => context.push('/batch/${batch.id}'),
          onBuyTap: () => context.push('/batch/${batch.id}'),
          onCommentsTap: () => showCommentsSheet(context, batch),
          onSellerTap: () => context.push('/seller/${batch.sellerId}'),
          onLikeTap: () {
            if (userId == null) return;
            sl<ToggleLike>()(batchId: batch.id, userId: userId);
          },
        );
      },
    );
  }
}
