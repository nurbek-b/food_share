import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/usecases/order_usecases.dart';
import '../widgets/order_card.dart';

/// The buyer's orders (active ones first come from the newest-first sort).
/// Read-only list, so a StreamBuilder over [WatchBuyerOrders] is enough.
class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthBloc>().state.user?.id;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.orderHistory)),
      body: userId == null
          ? Center(child: Text(context.l10n.signInForOrders))
          : StreamBuilder(
              stream: sl<WatchBuyerOrders>()(userId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return snapshot.data!.fold(
                  (failure) =>
                      ErrorView(message: failure.message, kind: failure.kind),
                  (orders) {
                    if (orders.isEmpty) {
                      return Center(child: Text(context.l10n.noOrders));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => OrderCard(
                        order: orders[i],
                        counterpartLabel: context.l10n.sellerLabel(
                          orders[i].sellerName,
                        ),
                        onTap: () => context.push('/order/${orders[i].id}'),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
