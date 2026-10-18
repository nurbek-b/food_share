import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';

/// Uber-Eats-style urgency chip — "3 left" reads more actionable than a
/// generic "Available" label, and disappears into "Sold out" once gone.
class StockIndicator extends StatelessWidget {
  final int remainingQuantity;
  final int totalQuantity;

  const StockIndicator({
    super.key,
    required this.remainingQuantity,
    required this.totalQuantity,
  });

  @override
  Widget build(BuildContext context) {
    if (remainingQuantity <= 0) {
      return Text(
        context.l10n.soldOut,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    final isLow =
        totalQuantity > 0 && remainingQuantity / totalQuantity <= 0.25;
    return Text(
      context.l10n.stockRemaining(remainingQuantity),
      style: TextStyle(
        color: isLow ? AppColors.warning : Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
