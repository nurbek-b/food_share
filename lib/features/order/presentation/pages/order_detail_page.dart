import 'package:flutter/material.dart';
import '../../../profile/presentation/widgets/payment_qr_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/countdown_text.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../reviews/review_service.dart';
import '../../../reviews/review_widgets.dart';
import '../../domain/entities/order_entity.dart';
import '../bloc/order_detail_bloc.dart';
import '../widgets/order_extras.dart';
import '../widgets/order_status_badge.dart';
import '../../../../shared/theme/theme_context.dart';

/// One order, seen by either side. The buyer and the seller get different
/// actions; the Cloud Functions enforce the same rules on the server.
class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthBloc>().state.user?.id;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.orderTitle)),
      body: BlocConsumer<OrderDetailBloc, OrderDetailState>(
        listenWhen: (p, c) =>
            c.errorMessage != null && c.errorMessage != p.errorMessage,
        listener: (context, state) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        },
        builder: (context, state) {
          final order = state.order;
          if (order == null) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return ErrorView(message: state.errorMessage ?? '');
          }
          final isBuyer = userId == order.buyerId;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: OrderStatusBadge(status: order.status),
              ),
              const SizedBox(height: 12),
              Text(
                order.batchTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.orderQuantityPrice(
                  order.quantity,
                  formatSom(order.totalPrice),
                ),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              OrderExtras(order: order),
              Text(
                isBuyer
                    ? context.l10n.sellerLabel(order.sellerName)
                    : context.l10n.buyerLabel(order.buyerName),
                style: TextStyle(color: context.cs.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.paymentOnPickup,
                style: TextStyle(color: context.cs.onSurfaceVariant),
              ),
              if (order.pickupStart != null && order.pickupEnd != null) ...[
                const SizedBox(height: 4),
                Text(
                  context.l10n.pickupWindow(
                    formatClock(order.pickupStart!),
                    formatClock(order.pickupEnd!),
                  ),
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 20),
              _StatusPanel(order: order, isBuyer: isBuyer),
              const SizedBox(height: 20),
              _Actions(order: order, isBuyer: isBuyer, state: state),
              if (isBuyer &&
                  order.status != OrderStatus.declined &&
                  order.status != OrderStatus.expired &&
                  order.status != OrderStatus.cancelled)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.qr_code_2_rounded),
                    label: Text(context.l10n.paymentQrPay),
                    onPressed: () =>
                        showSellerPaymentQr(context, order.sellerId),
                  ),
                ),
              if (order.status != OrderStatus.declined &&
                  order.status != OrderStatus.expired &&
                  order.status != OrderStatus.cancelled)
                OutlinedButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text(context.l10n.openChat),
                  onPressed: () => context.push('/chat/${order.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final Color background;
  final IconData icon;
  final Color iconColor;
  final Widget child;
  const _Panel({
    required this.background,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  final OrderEntity order;
  final bool isBuyer;
  const _StatusPanel({required this.order, required this.isBuyer});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    switch (order.status) {
      case OrderStatus.pending:
        final deadline = order.sellerResponseDeadline;
        return _Panel(
          background: context.palette.accentSoft,
          icon: Icons.hourglass_top_rounded,
          iconColor: context.cs.onSurface,
          child: deadline == null
              ? Text(l10n.waitingForSeller)
              : CountdownText(
                  deadline: deadline,
                  builder: (context, time, _) => Text(
                    isBuyer
                        ? '${l10n.waitingForSeller}\n${l10n.answerWithin(time)}'
                        : l10n.answerWithin(time),
                  ),
                ),
        );
      case OrderStatus.accepted:
        final deadline = order.goDeadline;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Panel(
              background: context.cs.primaryContainer,
              icon: Icons.check_circle_outline,
              iconColor: context.palette.brandText,
              child: deadline == null || !isBuyer
                  ? Text(l10n.orderStatusAccepted)
                  : CountdownText(
                      deadline: deadline,
                      builder: (context, time, _) =>
                          Text(l10n.acceptedPressGo(time)),
                    ),
            ),
            if (!order.isDelivery) ...[
              const SizedBox(height: 12),
              _PickupPlace(place: null),
            ],
          ],
        );
      case OrderStatus.onTheWay:
        return order.isDelivery
            ? const SizedBox.shrink()
            : _PickupPlace(place: order.pickupPlace);
      case OrderStatus.completed:
        return _Panel(
          background: context.palette.successSoft,
          icon: Icons.done_all_rounded,
          iconColor: context.palette.successText,
          child: Text(l10n.orderCompletedText),
        );
      case OrderStatus.declined:
        final reason = order.declineReason;
        return _Panel(
          background: context.palette.errorSoft,
          icon: Icons.close_rounded,
          iconColor: context.palette.errorText,
          child: Text(
            [
              l10n.orderDeclinedText,
              if (reason != null && reason.isNotEmpty)
                l10n.orderDeclinedReason(reason),
            ].join('\n'),
          ),
        );
      case OrderStatus.expired:
        return _Panel(
          background: context.palette.errorSoft,
          icon: Icons.timer_off_outlined,
          iconColor: context.palette.errorText,
          child: Text(
            order.endReason == 'buyerNoGo'
                ? l10n.orderExpiredBuyer
                : l10n.orderExpiredSeller,
          ),
        );
      case OrderStatus.noShow:
        return _Panel(
          background: context.palette.errorSoft,
          icon: Icons.person_off_outlined,
          iconColor: context.palette.errorText,
          child: Text(l10n.orderNoShowText),
        );
      case OrderStatus.cancelled:
        return _Panel(
          background: context.palette.cancelledBg,
          icon: Icons.block_rounded,
          iconColor: context.palette.cancelledFg,
          child: Text(l10n.orderCancelledText),
        );
    }
  }
}

class _PickupPlace extends StatelessWidget {
  final String? place;
  const _PickupPlace({required this.place});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final revealed = place != null && place!.isNotEmpty;
    return _Panel(
      background: context.cs.surfaceContainerLowest,
      icon: revealed ? Icons.place_outlined : Icons.lock_outline,
      iconColor: context.cs.onSurfaceVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.pickupPlaceLabel,
            style: TextStyle(color: context.cs.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            revealed ? place! : l10n.pickupPlaceHidden,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ReviewButton extends StatefulWidget {
  final String orderId;
  const _ReviewButton({required this.orderId});

  @override
  State<_ReviewButton> createState() => _ReviewButtonState();
}

class _ReviewButtonState extends State<_ReviewButton> {
  late Future<bool> _reviewed = sl<ReviewService>().hasReviewed(widget.orderId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _reviewed,
      builder: (context, snap) {
        if (snap.data != false) {
          return snap.data == true
              ? Text(
                  context.l10n.reviewThanks,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                )
              : const SizedBox.shrink();
        }
        return OutlinedButton.icon(
          icon: const Icon(Icons.star_outline_rounded),
          label: Text(context.l10n.reviewLeave),
          onPressed: () async {
            final sent = await showReviewSheet(context, widget.orderId);
            if (sent && mounted) {
              setState(
                () =>
                    _reviewed = sl<ReviewService>().hasReviewed(widget.orderId),
              );
            }
          },
        );
      },
    );
  }
}

class _Actions extends StatelessWidget {
  final OrderEntity order;
  final bool isBuyer;
  final OrderDetailState state;
  const _Actions({
    required this.order,
    required this.isBuyer,
    required this.state,
  });

  void _act(BuildContext context, OrderActionType type, {String? reason}) {
    context.read<OrderDetailBloc>().add(
      OrderDetailAction(type, reason: reason),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.actionCancelOrder),
        content: Text(l10n.cancelOrderWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keepOrder),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.actionCancelOrder,
              style: const TextStyle(color: AppColors.destructive),
            ),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) _act(context, OrderActionType.cancel);
  }

  Future<void> _askDecline(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.actionDecline),
        content: TextField(
          controller: controller,
          maxLength: 200,
          maxLines: 3,
          decoration: InputDecoration(hintText: l10n.declineReasonHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(
              l10n.actionDecline,
              style: const TextStyle(color: AppColors.destructive),
            ),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason != null && context.mounted) {
      _act(context, OrderActionType.decline, reason: reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = state.isActing;
    final children = <Widget>[];

    if (isBuyer) {
      switch (order.status) {
        case OrderStatus.accepted:
          children.add(
            AppPrimaryButton(
              label: l10n.actionGo,
              isLoading: busy,
              onPressed: () => _act(context, OrderActionType.onTheWay),
            ),
          );
        case OrderStatus.onTheWay:
          children.add(
            AppPrimaryButton(
              label: l10n.actionReceived,
              isLoading: busy,
              onPressed: () => _act(context, OrderActionType.received),
            ),
          );
        default:
      }
      if (order.status == OrderStatus.completed) {
        children.add(_ReviewButton(orderId: order.id));
      }
      if (order.status.isActive) {
        children.add(
          OutlinedButton(
            onPressed: busy ? null : () => _confirmCancel(context),
            child: Text(l10n.actionCancelOrder),
          ),
        );
      }
    } else {
      switch (order.status) {
        case OrderStatus.pending:
          children.add(
            AppPrimaryButton(
              label: l10n.actionAccept,
              isLoading: busy,
              onPressed: () => _act(context, OrderActionType.accept),
            ),
          );
          children.add(
            OutlinedButton(
              onPressed: busy ? null : () => _askDecline(context),
              child: Text(l10n.actionDecline),
            ),
          );
          if (!order.responseExtended) {
            children.add(
              TextButton(
                onPressed: busy
                    ? null
                    : () => _act(context, OrderActionType.extend),
                child: Text(l10n.actionExtend),
              ),
            );
          }
        case OrderStatus.onTheWay:
          children.add(
            OutlinedButton(
              onPressed: busy
                  ? null
                  : () => _act(context, OrderActionType.noShow),
              child: Text(l10n.actionNoShow),
            ),
          );
        default:
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in children) ...[w, const SizedBox(height: 12)],
      ],
    );
  }
}
