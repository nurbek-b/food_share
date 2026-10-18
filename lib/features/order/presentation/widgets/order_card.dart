import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/order_entity.dart';
import 'order_status_badge.dart';
import '../../../../shared/theme/theme_context.dart';

/// One row of an orders list (buyer history or seller sales).
class OrderCard extends StatelessWidget {
  final OrderEntity order;
  final String counterpartLabel;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.order,
    required this.counterpartLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: order.batchImageUrl.isEmpty
                    ? Container(
                        width: 56,
                        height: 56,
                        color: context.cs.primaryContainer,
                      )
                    : CachedNetworkImage(
                        imageUrl: order.batchImageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OrderStatusBadge(status: order.status),
                    const SizedBox(height: 6),
                    Text(
                      order.batchTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '$counterpartLabel · ${context.l10n.orderQuantityPrice(order.quantity, formatSom(order.totalPrice))}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: context.cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
