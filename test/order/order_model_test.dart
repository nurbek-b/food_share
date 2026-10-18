import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/features/order/data/models/order_model.dart';
import 'package:food_share/features/order/domain/entities/order_entity.dart';

void main() {
  group('OrderStatus', () {
    test('fromString parses every status and falls back to pending', () {
      for (final s in OrderStatus.values) {
        expect(OrderStatusX.fromString(s.name), s);
      }
      expect(OrderStatusX.fromString('weird'), OrderStatus.pending);
    });

    test('only pending, accepted and onTheWay are active', () {
      final active = OrderStatus.values.where((s) => s.isActive).toSet();
      expect(active, {
        OrderStatus.pending,
        OrderStatus.accepted,
        OrderStatus.onTheWay,
      });
    });
  });

  group('OrderModel.fromJson', () {
    test('keeps pickupPlace null until the buyer is on the way', () {
      final order = OrderModel.fromJson({
        'batchId': 'b1',
        'batchTitle': 'Плов',
        'buyerId': 'u1',
        'sellerId': 'u2',
        'quantity': 2,
        'unitPrice': 250,
        'totalPrice': 500,
        'status': 'accepted',
        'pickupPlace': null,
        'createdAt': Timestamp.fromDate(DateTime(2026, 10, 15)),
      }, 'o1');

      expect(order.id, 'o1');
      expect(order.status, OrderStatus.accepted);
      expect(order.pickupPlace, isNull);
      expect(order.totalPrice, 500);
    });
  });
}
