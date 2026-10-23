import 'package:dartz/dartz.dart';

import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remote;

  OrderRepositoryImpl(this.remote);

  Failure _map(Object e) {
    return ErrorMapper.toFailure(e);
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(_map(e));
    }
  }

  Stream<Either<Failure, T>> _stream<T>(Stream<T> source) async* {
    try {
      await for (final value in source) {
        yield Right(value);
      }
    } catch (e) {
      yield Left(_map(e));
    }
  }

  @override
  Future<Either<Failure, String>> createOrder({
    required String batchId,
    required int quantity,
    List<OrderAddon> addons = const [],
    OrderDelivery? delivery,
  }) => _guard(
    () => remote.createOrder(
      batchId: batchId,
      quantity: quantity,
      addons: addons,
      delivery: delivery,
    ),
  );

  @override
  Future<Either<Failure, void>> acceptOrder(String orderId) =>
      _guard(() => remote.respond(orderId, accept: true));

  @override
  Future<Either<Failure, void>> declineOrder(
    String orderId, {
    String? reason,
  }) => _guard(() => remote.respond(orderId, accept: false, reason: reason));

  @override
  Future<Either<Failure, void>> extendResponse(String orderId) =>
      _guard(() => remote.extendResponse(orderId));

  @override
  Future<Either<Failure, void>> markOnTheWay(String orderId) =>
      _guard(() => remote.markOnTheWay(orderId));

  @override
  Future<Either<Failure, void>> cancelOrder(String orderId) =>
      _guard(() => remote.cancelOrder(orderId));

  @override
  Future<Either<Failure, void>> confirmReceived(String orderId) =>
      _guard(() => remote.confirmReceived(orderId));

  @override
  Future<Either<Failure, void>> reportNoShow(String orderId) =>
      _guard(() => remote.reportNoShow(orderId));

  @override
  Stream<Either<Failure, List<OrderEntity>>> watchBuyerOrders(String buyerId) =>
      _stream(remote.watchBuyerOrders(buyerId));

  @override
  Stream<Either<Failure, List<OrderEntity>>> watchSellerOrders(
    String sellerId,
  ) => _stream(remote.watchSellerOrders(sellerId));

  @override
  Stream<Either<Failure, OrderEntity>> watchOrder(String orderId) =>
      _stream(remote.watchOrder(orderId));
}
