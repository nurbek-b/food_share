import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/stock_indicator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/batch_detail_bloc.dart';
import '../share_batch.dart';
import '../widgets/comment_tile.dart';
import '../widgets/batch_status_stepper.dart';
import '../widgets/delivery_chip.dart';
import '../widgets/dish_details_view.dart';
import '../widgets/image_carousel.dart';
import '../../../../shared/theme/theme_context.dart';

class BatchDetailPage extends StatefulWidget {
  final String batchId;

  const BatchDetailPage({super.key, required this.batchId});

  @override
  State<BatchDetailPage> createState() => _BatchDetailPageState();
}

class _BatchDetailPageState extends State<BatchDetailPage> {
  final _commentController = TextEditingController();
  final _commentsKey = GlobalKey();

  void _scrollToComments() {
    final ctx = _commentsKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  void initState() {
    super.initState();
    final userId = context.read<AuthBloc>().state.user?.id;
    context.read<BatchDetailBloc>().add(
      BatchDetailStarted(widget.batchId, currentUserId: userId),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthBloc>().state.user;

    return Scaffold(
      body: BlocBuilder<BatchDetailBloc, BatchDetailState>(
        builder: (context, state) {
          final batch = state.batch;
          if (batch == null) {
            if (state.errorMessage != null) {
              return Center(child: Text(state.errorMessage!));
            }
            return const Center(child: CircularProgressIndicator());
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 340,
                actions: [
                  if (currentUser?.id == batch.sellerId)
                    IconButton(
                      tooltip: context.l10n.editBatch,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          context.push('/batch/${batch.id}/edit', extra: batch),
                    ),
                  Builder(
                    builder: (btnContext) => IconButton(
                      tooltip: context.l10n.shareDish,
                      icon: const Icon(Icons.ios_share),
                      onPressed: () => shareBatch(btnContext, batch),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: ImageCarousel(
                    imageUrls: batch.imageUrls,
                    videoUrls: batch.videoUrls,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              batch.title,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => context.push('/seller/${batch.sellerId}'),
                        child: Text(
                          context.l10n.sellerBy(batch.sellerName),
                          style: TextStyle(
                            color: context.cs.onSurfaceVariant,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatSom(batch.price),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          StockIndicator(
                            remainingQuantity: batch.remainingQuantity,
                            totalQuantity: batch.totalQuantity,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      BatchStatusStepper(batch: batch),
                      if (currentUser?.id == batch.sellerId)
                        BatchStageControls(batch: batch),
                      const SizedBox(height: 12),
                      DeliveryChip(batch: batch),
                      const SizedBox(height: 16),
                      Text(batch.description),
                      const SizedBox(height: 16),
                      DishDetailsView(batch: batch),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              state.isLikedByMe
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: state.isLikedByMe ? AppColors.error : null,
                            ),
                            onPressed: currentUser == null
                                ? null
                                : () => context.read<BatchDetailBloc>().add(
                                    BatchLikeToggled(currentUser.id),
                                  ),
                          ),
                          Text('${batch.likesCount}'),
                          const SizedBox(width: 8),
                          // Count what is actually loaded (the stored counter
                          // can drift from the comments subcollection) and
                          // jump to the list on tap.
                          InkWell(
                            onTap: _scrollToComments,
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.mode_comment_outlined,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('${state.comments.length}'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppPrimaryButton(
                        label: batch.sellerId == currentUser?.id
                            ? context.l10n.ownDishLabel
                            : batch.isPreorderable
                            ? context.l10n.preOrder
                            : batch.isOrderable
                            ? context.l10n.orderNow
                            : batchUnavailableReason(context.l10n, batch)!,
                        onPressed:
                            batch.isOrderable &&
                                batch.sellerId != currentUser?.id
                            ? () => context.push('/cart', extra: batch)
                            : null,
                      ),
                      const Divider(height: 32),
                      Text(
                        context.l10n.comments,
                        key: _commentsKey,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (state.comments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            context.l10n.noCommentsYet,
                            style: TextStyle(
                              color: context.cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ...state.comments.map((c) => CommentTile(comment: c)),
                      const SizedBox(height: 12),
                      if (currentUser != null)
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _commentController,
                                decoration: InputDecoration(
                                  hintText: context.l10n.addComment,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.send),
                              onPressed: () {
                                final text = _commentController.text.trim();
                                if (text.isEmpty) return;
                                context.read<BatchDetailBloc>().add(
                                  BatchCommentSubmitted(
                                    text: text,
                                    authorId: currentUser.id,
                                    authorName:
                                        currentUser.name ??
                                        context.l10n.neighbour,
                                    authorPhotoUrl: currentUser.photoUrl,
                                  ),
                                );
                                _commentController.clear();
                              },
                            ),
                          ],
                        ),
                    ],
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
