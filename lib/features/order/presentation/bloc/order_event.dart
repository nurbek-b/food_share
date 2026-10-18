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
  const OrderRequested({required this.batchId, required this.quantity});
  @override
  List<Object?> get props => [batchId, quantity];
}
