import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.batchId,
    required super.batchTitle,
    required super.batchImageUrl,
    required super.buyerId,
    required super.buyerName,
    required super.sellerId,
    required super.sellerName,
    required super.quantity,
    required super.unitPrice,
    required super.totalPrice,
    required super.status,
    required super.createdAt,
    super.sellerResponseDeadline,
    super.responseExtended,
    super.goDeadline,
    super.pickupStart,
    super.pickupEnd,
    super.pickupPlace,
    super.declineReason,
    super.endReason,
    super.lastMessageText,
    super.lastMessageAt,
    super.fulfillment,
    super.deliveryAddress,
    super.deliveryDistanceKm,
    super.addons,
    super.deliveryFee,
  });

  static DateTime? _date(Object? raw) => raw is Timestamp ? raw.toDate() : null;

  factory OrderModel.fromJson(Map<String, dynamic> json, String id) {
    return OrderModel(
      id: id,
      batchId: json['batchId'] as String? ?? '',
      batchTitle: json['batchTitle'] as String? ?? '',
      batchImageUrl: json['batchImageUrl'] as String? ?? '',
      buyerId: json['buyerId'] as String? ?? '',
      buyerName: json['buyerName'] as String? ?? '',
      sellerId: json['sellerId'] as String? ?? '',
      sellerName: json['sellerName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      status: OrderStatusX.fromString(json['status'] as String? ?? 'pending'),
      sellerResponseDeadline: _date(json['sellerResponseDeadline']),
      responseExtended: json['responseExtended'] as bool? ?? false,
      goDeadline: _date(json['goDeadline']),
      pickupStart: _date(json['pickupStart']),
      pickupEnd: _date(json['pickupEnd']),
      pickupPlace: json['pickupPlace'] as String?,
      declineReason: json['declineReason'] as String?,
      endReason: json['endReason'] as String?,
      createdAt: _date(json['createdAt']) ?? DateTime.now(),
      lastMessageText: json['lastMessageText'] as String?,
      lastMessageAt: _date(json['lastMessageAt']),
      fulfillment: json['fulfillment'] as String? ?? 'pickup',
      deliveryAddress: json['deliveryAddress'] as String?,
      deliveryDistanceKm: (json['deliveryDistanceKm'] as num?)?.toDouble(),
      deliveryFee: (json['deliveryFee'] as num?)?.toInt() ?? 0,
      addons: ((json['addons'] as List?) ?? const [])
          .whereType<Map>()
          .map((m) => OrderAddon.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }
}
