import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../domain/entities/order_entity.dart';

/// Status pill. Status is never conveyed by colour alone: every state has
/// its own icon and a text label.
class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;
  const OrderStatusBadge({super.key, required this.status});

  (Color bg, Color fg, IconData icon) _style(BuildContext context) {
    final p = context.palette;
    final cs = context.cs;
    return switch (status) {
      OrderStatus.pending => (
        p.accentSoft,
        p.onAccentSoft,
        Icons.hourglass_top_rounded,
      ),
      OrderStatus.accepted => (
        cs.primaryContainer,
        p.brandText,
        Icons.check_rounded,
      ),
      OrderStatus.onTheWay => (
        p.infoSoft,
        p.infoText,
        Icons.directions_walk_rounded,
      ),
      OrderStatus.completed => (
        p.successSoft,
        p.successText,
        Icons.done_all_rounded,
      ),
      OrderStatus.declined => (p.errorSoft, p.errorText, Icons.close_rounded),
      OrderStatus.expired => (
        p.errorSoft,
        p.errorText,
        Icons.timer_off_outlined,
      ),
      OrderStatus.noShow => (
        p.errorSoft,
        p.errorText,
        Icons.person_off_outlined,
      ),
      OrderStatus.cancelled => (
        p.cancelledBg,
        p.cancelledFg,
        Icons.block_rounded,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _style(context);
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.localizedLabel(context.l10n),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
