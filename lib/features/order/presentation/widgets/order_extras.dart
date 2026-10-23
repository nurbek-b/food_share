import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../domain/entities/order_entity.dart';

/// Fulfilment (pickup / delivery address) and selected add-ons of an order.
class OrderExtras extends StatelessWidget {
  const OrderExtras({super.key, required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = TextStyle(color: context.cs.onSurfaceVariant);
    final hasAddons = order.addons.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                order.isDelivery
                    ? Icons.delivery_dining_outlined
                    : Icons.directions_walk,
                size: 18,
                color: context.cs.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  order.isDelivery
                      ? '${l10n.orderDeliveryTo}: ${order.deliveryAddress ?? ''}'
                      : l10n.orderPickupLabel,
                  style: muted,
                ),
              ),
            ],
          ),
          if (order.isDelivery)
            Text(
              order.deliveryFee > 0
                  ? '${l10n.deliveryFeeLabel}: ${formatSom(order.deliveryFee)}'
                  : '${l10n.deliveryFeeLabel}: ${l10n.deliveryFree}',
              style: muted,
            ),
          if (hasAddons) ...[
            const SizedBox(height: 4),
            Text('${l10n.orderAddonsTotal}:', style: muted),
            for (final a in order.addons)
              Text(
                '${a.name} × ${a.count} — ${formatSom(a.price * a.count)}',
                style: muted,
              ),
          ],
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
