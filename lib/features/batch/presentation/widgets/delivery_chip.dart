import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../domain/entities/batch_entity.dart';

/// "Доставка до N км · 50 сом" / "Самовывоз" label for a dish.
class DeliveryChip extends StatelessWidget {
  const DeliveryChip({super.key, required this.batch, this.onDark = false});

  final BatchEntity batch;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final delivery = batch.deliveryAvailable && batch.deliveryRadiusKm != null;
    final text = delivery
        ? '${l10n.deliveryUpTo(formatDistance(l10n, batch.deliveryRadiusKm! * 1000))}'
              ' · ${batch.deliveryFee > 0 ? formatSom(batch.deliveryFee) : l10n.deliveryFree}'
        : l10n.deliveryPickupOnly;
    final color = onDark ? Colors.white : context.cs.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          delivery ? Icons.delivery_dining_outlined : Icons.directions_walk,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
