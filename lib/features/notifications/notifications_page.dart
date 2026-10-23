import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import 'notifications_cubit.dart';
import '../../shared/theme/theme_context.dart';

String notificationText(BuildContext c, AppNotification n) {
  final l = c.l10n;
  final t = n.batchTitle;
  return switch (n.type) {
    'order_new' => l.notifOrderNew(t),
    'order_accepted' => l.notifOrderAccepted(t),
    'order_declined' => l.notifOrderDeclined(t),
    'order_extended' => l.notifOrderExtended(t),
    'order_on_the_way' => l.notifOrderOnTheWay(t),
    'order_cancelled' => l.notifOrderCancelled(t),
    'order_completed' => l.notifOrderCompleted(t),
    'order_no_show' => l.notifOrderNoShow(t),
    'order_expired' => l.notifOrderExpired(t),
    'batch_cooking' => l.notifBatchCooking(t),
    'batch_ready' => l.notifBatchReady(t),
    'batch_eta' => l.notifBatchEta(n.body, t),
    'batch_eta_due' => l.notifBatchEtaDue(t),
    'batch_delayed' => l.notifBatchDelayed(t),
    'new_follower' => l.notifNewFollower(n.body),
    'followed_new_dish' => l.notifFollowedNewDish(n.body, t),
    'chat_message' => l.notifChatMessage(n.body),
    _ => t,
  };
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationsCubit>().markAllRead(),
            child: Text(l10n.markAllRead),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, List<AppNotification>>(
        builder: (context, items) {
          if (items.isEmpty) {
            return Center(
              child: Text(
                l10n.noNotifications,
                style: TextStyle(color: context.cs.onSurfaceVariant),
              ),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final n = items[i];
              return ListTile(
                leading: Icon(
                  n.read ? Icons.notifications_none : Icons.notifications,
                  color: n.read
                      ? context.cs.onSurfaceVariant
                      : context.cs.primary,
                ),
                title: Text(
                  notificationText(context, n),
                  style: TextStyle(
                    fontWeight: n.read ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
                subtitle: n.createdAt == null
                    ? null
                    : Text(
                        '${MaterialLocalizations.of(context).formatShortDate(n.createdAt!)} · '
                        '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(n.createdAt!), alwaysUse24HourFormat: true)}',
                      ),
                onTap: () {
                  context.read<NotificationsCubit>().markRead(n.id);
                  if ((n.type == 'batch_eta_due' ||
                          n.type == 'followed_new_dish') &&
                      n.batchId.isNotEmpty) {
                    context.push('/batch/${n.batchId}');
                  } else if (n.type == 'new_follower' &&
                      n.followerId.isNotEmpty) {
                    context.push('/seller/${n.followerId}');
                  } else if (n.orderId.isNotEmpty) {
                    context.push(
                      n.type == 'chat_message'
                          ? '/chat/${n.orderId}'
                          : '/order/${n.orderId}',
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
