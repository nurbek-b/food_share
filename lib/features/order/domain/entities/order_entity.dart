import 'package:equatable/equatable.dart';

/// Order lifecycle (mirrors `OrderStatus` in functions/src/constants.ts):
///
/// pending -> accepted -> onTheWay -> completed, with the side exits
/// declined / cancelled / expired / noShow. All transitions are made by Cloud
/// Functions; the client only reads this document.
enum OrderStatus {
  pending,
  accepted,
  declined,
  onTheWay,
  completed,
  cancelled,
  expired,
  noShow,
}

extension OrderStatusX on OrderStatus {
  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => OrderStatus.pending,
    );
  }

  /// Orders the buyer/seller still has to act on or wait for.
  bool get isActive =>
      this == OrderStatus.pending ||
      this == OrderStatus.accepted ||
      this == OrderStatus.onTheWay;
}

class OrderEntity extends Equatable {
  final String id;
  final String batchId;
  final String batchTitle;
  final String batchImageUrl;
  final String buyerId;
  final String buyerName;
  final String sellerId;
  final String sellerName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final OrderStatus status;

  /// Seller must answer before this moment (pending only).
  final DateTime? sellerResponseDeadline;
  final bool responseExtended;

  /// Buyer must press "Иду" before this moment (accepted only).
  final DateTime? goDeadline;
  final DateTime? pickupStart;
  final DateTime? pickupEnd;

  /// Exact place; null until the buyer presses "Иду" (privacy rule).
  final String? pickupPlace;
  final String? declineReason;
  final String? endReason;
  final DateTime createdAt;

  /// Preview of the latest chat message (maintained by a Cloud Function).
  final String? lastMessageText;
  final DateTime? lastMessageAt;

  const OrderEntity({
    required this.id,
    required this.batchId,
    required this.batchTitle,
    required this.batchImageUrl,
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.sellerResponseDeadline,
    this.responseExtended = false,
    this.goDeadline,
    this.pickupStart,
    this.pickupEnd,
    this.pickupPlace,
    this.declineReason,
    this.endReason,
    this.lastMessageText,
    this.lastMessageAt,
  });

  /// The deadline the active status is currently counting down to, if any.
  DateTime? get activeDeadline => switch (status) {
    OrderStatus.pending => sellerResponseDeadline,
    OrderStatus.accepted => goDeadline,
    _ => null,
  };

  @override
  List<Object?> get props => [
    id,
    batchId,
    batchTitle,
    batchImageUrl,
    buyerId,
    buyerName,
    sellerId,
    sellerName,
    quantity,
    unitPrice,
    totalPrice,
    status,
    sellerResponseDeadline,
    responseExtended,
    goDeadline,
    pickupStart,
    pickupEnd,
    pickupPlace,
    declineReason,
    endReason,
    createdAt,
    lastMessageText,
    lastMessageAt,
  ];
}
