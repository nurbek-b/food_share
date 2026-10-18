import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import '../widgets/order_card.dart';

/// "Продажи": orders placed on the signed-in seller's dishes. Pending ones
/// (needing an answer) are listed first.
class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthBloc>().state.user?.id;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.salesTitle)),
      body: userId == null
          ? Center(child: Text(context.l10n.signInForOrders))
          : StreamBuilder(
              stream: sl<WatchSellerOrders>()(userId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return snapshot.data!.fold(
                  (failure) =>
                      ErrorView(message: failure.message, kind: failure.kind),
                  (orders) {
                    if (orders.isEmpty) {
                      return Center(child: Text(context.l10n.noSales));
                    }
                    final sorted = [...orders]
                      ..sort((a, b) {
                        final ap = a.status == OrderStatus.pending ? 0 : 1;
                        final bp = b.status == OrderStatus.pending ? 0 : 1;
                        if (ap != bp) return ap - bp;
                        return b.createdAt.compareTo(a.createdAt);
                      });
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: sorted.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => OrderCard(
                        order: sorted[i],
                        counterpartLabel: context.l10n.buyerLabel(
                          sorted[i].buyerName,
                        ),
                        onTap: () => context.push('/order/${sorted[i].id}'),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
