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

/// Strip for sellers: orders waiting for their answer ("pending"). The seller
/// has 10 minutes to respond, so this must be visible without digging into
/// Profile → Sales (and does not depend on push notifications working).
class IncomingOrdersBanner extends StatefulWidget {
  final String? sellerId;

  const IncomingOrdersBanner({super.key, required this.sellerId});

  @override
  State<IncomingOrdersBanner> createState() => _IncomingOrdersBannerState();
}

class _IncomingOrdersBannerState extends State<IncomingOrdersBanner> {
  Stream<Either<Failure, List<OrderEntity>>>? _stream;
  String? _streamSellerId;

  void _bind() {
    final id = widget.sellerId;
    if (id == _streamSellerId) return;
    _streamSellerId = id;
    _stream = id == null ? null : sl<WatchSellerOrders>()(id);
  }

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(covariant IncomingOrdersBanner oldWidget) {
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
        final pending =
            orders.where((o) => o.status == OrderStatus.pending).toList()..sort(
              (a, b) => a.createdAt.compareTo(b.createdAt),
            ); // oldest first
        if (pending.isEmpty) return const SizedBox.shrink();

        final l10n = context.l10n;
        final first = pending.first;
        final many = pending.length > 1;
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: GlassSurface(
            radius: 18,
            tint: AppColors.accent,
            opacity: 0.35,
            blur: 16,
            shadow: false,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                // One request -> straight to it; several -> the sales list.
                onTap: () =>
                    context.push(many ? '/sales' : '/order/${first.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_active_outlined,
                        color: context.cs.onSurface,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              many
                                  ? l10n.incomingOrdersMany(pending.length)
                                  : l10n.incomingOrderOne,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: context.cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.incomingOrderLine(
                                first.buyerName,
                                first.batchTitle,
                                first.quantity,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: context.cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: context.cs.onSurface),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
