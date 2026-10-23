import '../../../../core/utils/formatters.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/cached_avatar.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../reviews/review_widgets.dart';
import '../../../safety/blocked_cubit.dart';
import '../../../follow/follow_cubit.dart';
import '../../../safety/report_sheet.dart';
import '../../../batch/domain/usecases/batch_usecases.dart';
import '../../../../shared/theme/theme_context.dart';

/// Public, read-only seller page (Airbnb-host-page style): kitchen photos,
/// bio, contact info, and their currently published batches. Pure one-shot
/// fetch — no bloc, matching the established convention for read-only
/// screens (OrderHistoryPage, MyBatchesPage's stream variant).
class SellerProfilePage extends StatefulWidget {
  final String sellerId;
  const SellerProfilePage({super.key, required this.sellerId});

  @override
  State<SellerProfilePage> createState() => _SellerProfilePageState();
}

class _SellerProfilePageState extends State<SellerProfilePage> {
  late final Future<(UserEntity?, List<BatchEntity>)> _future;
  String? _name;
  late final Future<(int, bool)> _followers = sl<FollowCubit>().followersInfo(
    widget.sellerId,
  );

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(UserEntity?, List<BatchEntity>)> _load() async {
    final getUserProfile = sl<GetUserProfile>();
    final getBatchesBySeller = sl<GetBatchesBySeller>();

    final userResult = await getUserProfile(widget.sellerId);
    final batchesResult = await getBatchesBySeller(widget.sellerId);

    final user = userResult.fold((_) => null, (u) => u);
    _name = user?.name;
    final batches = batchesResult.fold((_) => <BatchEntity>[], (b) => b);
    return (user, batches);
  }

  Future<void> _onMenu(BuildContext context, String action) async {
    final me = context.read<AuthBloc>().state.user;
    if (me == null) return;
    if (action == 'report') {
      await showReportSheet(
        context,
        reporterId: me.id,
        targetType: 'user',
        targetId: widget.sellerId,
      );
      return;
    }
    final name = _name ?? context.l10n.neighbourhoodCook;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.blockUserQuestion(name)),
        content: Text(context.l10n.blockUserDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.blockUser),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<BlockedCubit>().block(widget.sellerId, name);
      if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.sellerProfile),
        actions: [
          if (context.read<AuthBloc>().state.user?.id != widget.sellerId)
            PopupMenuButton<String>(
              onSelected: (v) => _onMenu(context, v),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'report',
                  child: Text(context.l10n.reportTitle),
                ),
                PopupMenuItem(
                  value: 'block',
                  child: Text(context.l10n.blockUser),
                ),
              ],
            ),
        ],
      ),
      body: FutureBuilder<(UserEntity?, List<BatchEntity>)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          final user = data?.$1;
          if (user == null) {
            return ErrorView(message: context.l10n.sellerNotFound);
          }
          final batches = data!.$2;
          final activeBatches = batches
              .where(
                (b) =>
                    b.status != BatchStatus.soldOut &&
                    b.status != BatchStatus.paused,
              )
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CachedAvatar(imageUrl: user.photoUrl, radius: 36),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name ?? context.l10n.neighbourhoodCook,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        _FollowRow(
                          sellerId: widget.sellerId,
                          sellerName: user.name ?? '',
                          followers: _followers,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (user.bio != null && user.bio!.trim().isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(user.bio!, style: const TextStyle(height: 1.4)),
              ],
              SellerReviewsSection(sellerId: widget.sellerId),
              if (user.kitchenPhotoUrls.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  context.l10n.kitchen,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: user.kitchenPhotoUrls.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: user.kitchenPhotoUrls[i],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                context.l10n.availableNow,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (activeBatches.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    context.l10n.nothingPublished,
                    style: TextStyle(color: context.cs.onSurfaceVariant),
                  ),
                )
              else
                ...activeBatches.map(
                  (batch) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: batch.imageUrls.isEmpty
                            ? Container(
                                width: 48,
                                height: 48,
                                color: context.cs.surfaceContainerHighest,
                              )
                            : CachedNetworkImage(
                                imageUrl: batch.imageUrls.first,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                      ),
                      title: Text(batch.title),
                      subtitle: Text(
                        context.l10n.batchRemainingPrice(
                          batch.remainingQuantity,
                          formatSom(batch.price),
                        ),
                      ),
                      onTap: () => context.push('/batch/${batch.id}'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "12 подписчиков" + the follow button (hidden on your own profile).
class _FollowRow extends StatelessWidget {
  final String sellerId;
  final String sellerName;
  final Future<(int, bool)> followers;
  const _FollowRow({
    required this.sellerId,
    required this.sellerName,
    required this.followers,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isMe = context.read<AuthBloc>().state.user?.id == sellerId;
    return FutureBuilder<(int, bool)>(
      future: followers,
      builder: (context, snap) {
        final (total, wasMine) = snap.data ?? (0, false);
        return BlocBuilder<FollowCubit, List<FollowedSeller>>(
          builder: (context, _) {
            final following = context.read<FollowCubit>().isFollowing(sellerId);
            final count = total - (wasMine ? 1 : 0) + (following ? 1 : 0);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (snap.hasData)
                  Text(
                    l10n.followersCount(count),
                    style: TextStyle(color: context.cs.onSurfaceVariant),
                  ),
                if (!isMe) ...[
                  const SizedBox(height: 8),
                  following
                      ? OutlinedButton(
                          onPressed: () => context.read<FollowCubit>().toggle(
                            sellerId,
                            sellerName,
                          ),
                          child: Text(l10n.followingBtn),
                        )
                      : FilledButton(
                          onPressed: () => context.read<FollowCubit>().toggle(
                            sellerId,
                            sellerName,
                          ),
                          child: Text(l10n.follow),
                        ),
                ],
              ],
            );
          },
        );
      },
    );
  }
}
