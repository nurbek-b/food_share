part of 'order_bloc.dart';

sealed class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object?> get props => [];
}

/// Buyer sends a purchase request for [quantity] portions of [batchId].
class OrderRequested extends OrderEvent {
  final String batchId;
  final int quantity;
  final List<OrderAddon> addons;
  final OrderDelivery? delivery;
  const OrderRequested({
    required this.batchId,
    required this.quantity,
    this.addons = const [],
    this.delivery,
  });
  @override
  List<Object?> get props => [batchId, quantity, addons, delivery];
}
