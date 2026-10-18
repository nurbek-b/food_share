import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../bloc/order_bloc.dart';
import '../../../../shared/theme/theme_context.dart';

/// Buyer picks a quantity and sends a request. Payment is on pickup, so
/// nothing is charged here. The seller then has 10 minutes to answer.
class CartPage extends StatefulWidget {
  final BatchEntity batch;
  const CartPage({super.key, required this.batch});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final batch = widget.batch;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkout)),
      body: BlocConsumer<OrderBloc, OrderState>(
        listenWhen: (p, c) => c.createdOrderId != null,
        // pushReplacement (not go): keeps the batch page / feed underneath so
        // the buyer can go back and keep browsing while the seller answers.
        listener: (context, state) =>
            context.pushReplacement('/order/${state.createdOrderId}'),
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  batch.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.priceEach(formatSom(batch.price)),
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 32,
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '$_quantity',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      iconSize: 32,
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: _quantity < batch.remainingQuantity
                          ? () => setState(() => _quantity++)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.total(formatSom(batch.price * _quantity)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.paymentOnPickup,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                ),
                const Spacer(),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 18,
                          color: context.palette.errorText,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: TextStyle(color: context.palette.errorText),
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  l10n.requestHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                AppPrimaryButton(
                  label: l10n.sendRequestToSeller,
                  isLoading: state.isSubmitting,
                  onPressed: () => context.read<OrderBloc>().add(
                    OrderRequested(batchId: batch.id, quantity: _quantity),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
