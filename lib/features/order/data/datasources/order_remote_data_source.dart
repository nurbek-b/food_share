import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/order_entity.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<String> createOrder({
    required String batchId,
    required int quantity,
    List<OrderAddon> addons = const [],
    OrderDelivery? delivery,
  });
  Future<void> respond(String orderId, {required bool accept, String? reason});
  Future<void> extendResponse(String orderId);
  Future<void> markOnTheWay(String orderId);
  Future<void> cancelOrder(String orderId);
  Future<void> confirmReceived(String orderId);
  Future<void> reportNoShow(String orderId);
  Stream<List<OrderModel>> watchBuyerOrders(String buyerId);
  Stream<List<OrderModel>> watchSellerOrders(String sellerId);
  Stream<OrderModel> watchOrder(String orderId);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final FirebaseFunctions functions;
  final FirestoreService firestoreService;

  OrderRemoteDataSourceImpl({
    required this.functions,
    required this.firestoreService,
  });

  CollectionReference<Map<String, dynamic>> get _orders =>
      firestoreService.collection(FirestorePaths.orders);

  Future<Map<String, dynamic>> _call(
    String name,
    Map<String, dynamic> payload,
  ) async {
    try {
      AppLogger.api('CloudFunctions.call', {'function': name, ...payload});
      final result = await functions
          .httpsCallable(name)
          .call<Map<Object?, Object?>>(payload);
      AppLogger.apiResult('CloudFunctions.call $name', result.data);
      return Map<String, dynamic>.from(result.data);
    } on FirebaseFunctionsException catch (e) {
      AppLogger.error('CloudFunctions.call $name', '${e.code}: ${e.message}');
      switch (e.code) {
        case 'failed-precondition':
          // createOrder uses this for "not enough stock"; the other
          // functions use it for "state changed" — the message tells them
          // apart, but both are safe to surface as a plain failure.
          if ((e.message ?? '').contains('stock')) {
            throw const InsufficientStockException();
          }
          rethrow;
        case 'deadline-exceeded':
          throw const ReservationExpiredException();
        default:
          // Keep the original so ErrorMapper can tell network / permission /
          // session problems apart.
          rethrow;
      }
    }
  }

  @override
  Future<String> createOrder({
    required String batchId,
    required int quantity,
    List<OrderAddon> addons = const [],
    OrderDelivery? delivery,
  }) async {
    final data = await _call('createOrder', {
      'batchId': batchId,
      'quantity': quantity,
      'addons': [
        for (final a in addons) {'name': a.name, 'count': a.count},
      ],
      'fulfillment': delivery == null ? 'pickup' : 'delivery',
      if (delivery != null)
        'delivery': {
          'lat': delivery.latitude,
          'lng': delivery.longitude,
          'text': delivery.text,
        },
    });
    return data['orderId'] as String;
  }

  @override
  Future<void> respond(
    String orderId, {
    required bool accept,
    String? reason,
  }) async {
    await _call('respondToOrder', {
      'orderId': orderId,
      'action': accept ? 'accept' : 'decline',
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
  }

  @override
  Future<void> extendResponse(String orderId) =>
      _call('extendOrderResponse', {'orderId': orderId});

  @override
  Future<void> markOnTheWay(String orderId) =>
      _call('markOnTheWay', {'orderId': orderId});

  @override
  Future<void> cancelOrder(String orderId) =>
      _call('cancelOrder', {'orderId': orderId});

  @override
  Future<void> confirmReceived(String orderId) =>
      _call('confirmReceived', {'orderId': orderId});

  @override
  Future<void> reportNoShow(String orderId) =>
      _call('reportNoShow', {'orderId': orderId});

  Stream<List<OrderModel>> _watchList(String field, String userId) {
    AppLogger.api('Firestore.snapshots', {'path': 'orders', field: userId});
    return _orders
        .where(field, isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => OrderModel.fromJson(d.data(), d.id))
              .toList(),
        );
  }

  @override
  Stream<List<OrderModel>> watchBuyerOrders(String buyerId) =>
      _watchList('buyerId', buyerId);

  @override
  Stream<List<OrderModel>> watchSellerOrders(String sellerId) =>
      _watchList('sellerId', sellerId);

  @override
  Stream<OrderModel> watchOrder(String orderId) {
    AppLogger.api('Firestore.snapshots', {'path': 'orders/$orderId'});
    return _orders.doc(orderId).snapshots().map((snap) {
      final data = snap.data();
      if (!snap.exists || data == null) {
        throw const ServerException('Order not found');
      }
      return OrderModel.fromJson(data, snap.id);
    });
  }
}
