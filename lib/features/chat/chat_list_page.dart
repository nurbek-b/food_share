import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../l10n/l10n.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../order/domain/entities/order_entity.dart';
import '../order/domain/usecases/order_usecases.dart';
import '../../shared/theme/theme_context.dart';

/// All the user's orders that can have a chat, newest activity first.
class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<AuthBloc>().state.user?.id;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatsTitle)),
      body: uid == null
          ? const SizedBox.shrink()
          : StreamBuilder(
              stream: sl<WatchBuyerOrders>()(uid),
              builder: (context, buyerSnap) => StreamBuilder(
                stream: sl<WatchSellerOrders>()(uid),
                builder: (context, sellerSnap) {
                  if (!buyerSnap.hasData && !sellerSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final orders =
                      <OrderEntity>[
                          ...?buyerSnap.data?.fold(
                            (_) => <OrderEntity>[],
                            (o) => o,
                          ),
                          ...?sellerSnap.data?.fold(
                            (_) => <OrderEntity>[],
                            (o) => o,
                          ),
                        ]
                        ..removeWhere(
                          (o) =>
                              o.status == OrderStatus.declined ||
                              o.status == OrderStatus.expired ||
                              o.status == OrderStatus.cancelled,
                        )
                        ..sort(
                          (a, b) => (b.lastMessageAt ?? b.createdAt).compareTo(
                            a.lastMessageAt ?? a.createdAt,
                          ),
                        );
                  if (orders.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.noChats,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.cs.onSurfaceVariant),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom + 96,
                    ),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final o = orders[i];
                      final other = o.buyerId == uid
                          ? o.sellerName
                          : o.buyerName;
                      return ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: Text(other),
                        subtitle: Text(
                          o.lastMessageText ?? o.batchTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: o.lastMessageAt == null
                            ? null
                            : Text(
                                MaterialLocalizations.of(
                                  context,
                                ).formatShortDate(o.lastMessageAt!),
                                style: TextStyle(
                                  color: context.cs.onSurfaceVariant,
                                ),
                              ),
                        onTap: () => context.push('/chat/${o.id}'),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
