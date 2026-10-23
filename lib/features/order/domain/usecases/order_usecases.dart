import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class CreateOrder {
  final OrderRepository repository;
  CreateOrder(this.repository);
  Future<Either<Failure, String>> call({
    required String batchId,
    required int quantity,
    List<OrderAddon> addons = const [],
    OrderDelivery? delivery,
  }) => repository.createOrder(
    batchId: batchId,
    quantity: quantity,
    addons: addons,
    delivery: delivery,
  );
}

class AcceptOrder {
  final OrderRepository repository;
  AcceptOrder(this.repository);
  Future<Either<Failure, void>> call(String orderId) =>
      repository.acceptOrder(orderId);
}

class DeclineOrder {
  final OrderRepository repository;
  DeclineOrder(this.repository);
  Future<Either<Failure, void>> call(String orderId, {String? reason}) =>
      repository.declineOrder(orderId, reason: reason);
}

class ExtendOrderResponse {
  final OrderRepository repository;
  ExtendOrderResponse(this.repository);
  Future<Either<Failure, void>> call(String orderId) =>
      repository.extendResponse(orderId);
}

class MarkOnTheWay {
  final OrderRepository repository;
  MarkOnTheWay(this.repository);
  Future<Either<Failure, void>> call(String orderId) =>
      repository.markOnTheWay(orderId);
}

class CancelOrder {
  final OrderRepository repository;
  CancelOrder(this.repository);
  Future<Either<Failure, void>> call(String orderId) =>
      repository.cancelOrder(orderId);
}

class ConfirmReceived {
  final OrderRepository repository;
  ConfirmReceived(this.repository);
  Future<Either<Failure, void>> call(String orderId) =>
      repository.confirmReceived(orderId);
}

class ReportNoShow {
  final OrderRepository repository;
  ReportNoShow(this.repository);
  Future<Either<Failure, void>> call(String orderId) =>
      repository.reportNoShow(orderId);
}

class WatchBuyerOrders {
  final OrderRepository repository;
  WatchBuyerOrders(this.repository);
  Stream<Either<Failure, List<OrderEntity>>> call(String buyerId) =>
      repository.watchBuyerOrders(buyerId);
}

class WatchSellerOrders {
  final OrderRepository repository;
  WatchSellerOrders(this.repository);
  Stream<Either<Failure, List<OrderEntity>>> call(String sellerId) =>
      repository.watchSellerOrders(sellerId);
}

class WatchOrder {
  final OrderRepository repository;
  WatchOrder(this.repository);
  Stream<Either<Failure, OrderEntity>> call(String orderId) =>
      repository.watchOrder(orderId);
}
