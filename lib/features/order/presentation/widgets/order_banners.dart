import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import 'active_orders_banner.dart';
import 'incoming_orders_banner.dart';

/// Everything order-related that must stay visible while browsing: requests
/// waiting for the seller's answer (seller mode) and the buyer's own orders
/// in flight. Shown above the feed and over the map.
class OrderBanners extends StatelessWidget {
  const OrderBanners({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    if (user == null) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (user.isSellerMode) IncomingOrdersBanner(sellerId: user.id),
        ActiveOrdersBanner(userId: user.id),
      ],
    );
  }
}
