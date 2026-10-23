import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../core/services/feed_refresh_signal.dart';
import '../../l10n/l10n.dart';
import '../../shared/theme/theme_context.dart';
import '../../shared/widgets/error_view.dart';
import '../batch/domain/entities/batch_entity.dart';
import '../feed/presentation/bloc/feed_bloc.dart';
import '../feed/presentation/widgets/feed_batch_item.dart';
import '../order/presentation/widgets/order_banners.dart';
import '../safety/blocked_cubit.dart';
import 'follow_cubit.dart';
import 'following_feed_cubit.dart';

/// "Subscriptions" tab: dishes of the sellers you follow. Without any
/// subscription it shows what is popular nearby (most liked first), so the
/// tab is never empty.
class FollowingFeedPage extends StatelessWidget {
  const FollowingFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final follows = context.watch<FollowCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.followingTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.manageFollowing,
            icon: const Icon(Icons.people_outline),
            onPressed: () => context.push('/following'),
          ),
        ],
      ),
      body: follows.isEmpty ? const _PopularNearby() : const _FollowedList(),
    );
  }
}

class _FollowedList extends StatefulWidget {
  const _FollowedList();

  @override
  State<_FollowedList> createState() => _FollowedListState();
}

class _FollowedListState extends State<_FollowedList> {
  late final FollowingFeedCubit _cubit = sl<FollowingFeedCubit>();

  @override
  void initState() {
    super.initState();
    _reload();
    feedRefreshSignal.addListener(_reload);
  }

  void _reload() {
    if (mounted) _cubit.load(context.read<FollowCubit>().followedIds);
  }

  @override
  void dispose() {
    feedRefreshSignal.removeListener(_reload);
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FollowCubit, List<FollowedSeller>>(
      listener: (_, _) => _reload(),
      child: BlocBuilder<FollowingFeedCubit, FollowingFeedState>(
        bloc: _cubit,
        builder: (context, state) {
          final blocked = context.watch<BlockedCubit>().ids;
          final items = state.batches
              .where((b) => !blocked.contains(b.sellerId))
              .toList();
          if (state.loading && items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.failed && items.isEmpty) {
            return ErrorView(
              message: context.l10n.errNetwork,
              onRetry: _reload,
            );
          }
          if (items.isEmpty) {
            return _Message(context.l10n.followingFeedEmpty);
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: _CardList(items: items),
          );
        },
      ),
    );
  }
}

/// No subscriptions: popular dishes nearby, with a hint on top.
class _PopularNearby extends StatelessWidget {
  const _PopularNearby();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FeedBloc>()..add(const FeedStarted()),
      child: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          final blocked = context.watch<BlockedCubit>().ids;
          final items =
              state.batches
                  .where(
                    (b) =>
                        !blocked.contains(b.sellerId) &&
                        (b.status == BatchStatus.planned ||
                            b.status == BatchStatus.cooking ||
                            b.status == BatchStatus.available),
                  )
                  .toList()
                ..sort((a, b) {
                  final byLikes = b.likesCount.compareTo(a.likesCount);
                  return byLikes != 0
                      ? byLikes
                      : b.createdAt.compareTo(a.createdAt);
                });
          if (state.isLoading && items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: () async =>
                context.read<FeedBloc>().add(const FeedRefreshed()),
            child: _CardList(
              items: items,
              userLat: state.userLat,
              userLng: state.userLng,
              header: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.cs.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(Icons.people_outline, color: context.cs.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(context.l10n.followingFeedHint)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardList extends StatelessWidget {
  final List<BatchEntity> items;
  final double? userLat;
  final double? userLng;
  final Widget? header;
  const _CardList({
    required this.items,
    this.userLat,
    this.userLng,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    final offset = header == null ? 0 : 1;
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      // Room for the floating bottom bar.
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 96,
      ),
      cacheExtent: 1200,
      itemCount: items.length + offset + 1,
      itemBuilder: (context, i) {
        if (i == 0 && header != null) return header!;
        if (i == items.length + offset) return const OrderBanners();
        return FeedBatchItem(
          batch: items[i - offset],
          userLat: userLat,
          userLng: userLng,
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.cs.onSurfaceVariant),
        ),
      ),
    );
  }
}
