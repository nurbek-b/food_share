import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import '../../../../shared/theme/theme_context.dart';

/// Pinned strip above the feed that shows the buyer's in-flight orders
/// (waiting for the seller, accepted, on the way). The buyer is free to keep
/// browsing while the seller answers; this is the one-tap way back.
///
/// Renders nothing when there is no active order, so it costs no space.
class ActiveOrdersBanner extends StatefulWidget {
  final String? userId;

  const ActiveOrdersBanner({super.key, required this.userId});

  @override
  State<ActiveOrdersBanner> createState() => _ActiveOrdersBannerState();
}

class _ActiveOrdersBannerState extends State<ActiveOrdersBanner> {
  Stream<Either<Failure, List<OrderEntity>>>? _stream;
  String? _streamUserId;

  void _bind() {
    final id = widget.userId;
    if (id == _streamUserId) return;
    _streamUserId = id;
    _stream = id == null ? null : sl<WatchBuyerOrders>()(id);
  }

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(covariant ActiveOrdersBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bind();
  }

  @override
  Widget build(BuildContext context) {
    final stream = _stream;
    if (stream == null) return const SizedBox.shrink();
    return StreamBuilder<Either<Failure, List<OrderEntity>>>(
      stream: stream,
      builder: (context, snapshot) {
        final orders =
            snapshot.data?.fold<List<OrderEntity>>((_) => const [], (o) => o) ??
            const <OrderEntity>[];
        final active = orders.where((o) => o.status.isActive).toList();
        if (active.isEmpty) return const SizedBox.shrink();

        // Orders that need the buyer first (accepted -> press "Иду"), then
        // on the way, then waiting. Within a group the newest comes first.
        int rank(OrderStatus s) => switch (s) {
          OrderStatus.accepted => 0,
          OrderStatus.onTheWay => 1,
          _ => 2,
        };
        active.sort((a, b) {
          final r = rank(a.status).compareTo(rank(b.status));
          return r != 0 ? r : b.createdAt.compareTo(a.createdAt);
        });
        final top = active.first;
        return _Banner(order: top, extra: active.length - 1);
      },
    );
  }
}

class _Banner extends StatelessWidget {
  final OrderEntity order;
  final int extra;

  const _Banner({required this.order, required this.extra});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (text, needsAction) = switch (order.status) {
      OrderStatus.accepted => (l10n.activeOrderAccepted, true),
      OrderStatus.onTheWay => (l10n.activeOrderOnTheWay, false),
      _ => (l10n.activeOrderPending, false),
    };
    final color = needsAction ? AppColors.accent : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: GlassSurface(
        radius: 18,
        tint: needsAction ? AppColors.accent : AppColors.primary,
        opacity: 0.35,
        blur: 16,
        shadow: false,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => context.push('/order/${order.id}'),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: order.batchImageUrl.isEmpty
                        ? Container(
                            width: 44,
                            height: 44,
                            color: context.cs.surfaceContainerLowest,
                            child: Icon(Icons.receipt_long, color: color),
                          )
                        : CachedNetworkImage(
                            imageUrl: order.batchImageUrl,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.batchTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: context.cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            // accent amber is "dark text only" in the design
                            // system, so the action line uses the primary text.
                            color: needsAction
                                ? context.cs.onSurface
                                : context.palette.brandText,
                            fontWeight: needsAction
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (extra > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.cs.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.activeOrdersMore(extra),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
