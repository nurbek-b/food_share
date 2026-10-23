import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';

/// Every state change goes through a Cloud Function (never a client write):
/// see functions/src/index.ts. Reads are plain Firestore listeners.
abstract class OrderRepository {
  /// Buyer asks for [quantity] portions; returns the new order id.
  Future<Either<Failure, String>> createOrder({
    required String batchId,
    required int quantity,
    List<OrderAddon> addons = const [],
    OrderDelivery? delivery,
  });

  Future<Either<Failure, void>> acceptOrder(String orderId);

  /// [reason] is optional (product decision).
  Future<Either<Failure, void>> declineOrder(String orderId, {String? reason});

  /// Seller asks for one extra 10 minutes (allowed once).
  Future<Either<Failure, void>> extendResponse(String orderId);

  /// Buyer presses "Иду" — reveals the exact pickup place.
  Future<Either<Failure, void>> markOnTheWay(String orderId);

  Future<Either<Failure, void>> cancelOrder(String orderId);

  /// Buyer taps "Я получил заказ".
  Future<Either<Failure, void>> confirmReceived(String orderId);

  /// Seller decides the buyer did not come.
  Future<Either<Failure, void>> reportNoShow(String orderId);

  Stream<Either<Failure, List<OrderEntity>>> watchBuyerOrders(String buyerId);
  Stream<Either<Failure, List<OrderEntity>>> watchSellerOrders(String sellerId);
  Stream<Either<Failure, OrderEntity>> watchOrder(String orderId);
}
