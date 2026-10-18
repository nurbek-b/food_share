import 'package:equatable/equatable.dart';

enum BatchStatus { planned, cooking, available, soldOut, paused }

extension BatchStatusX on BatchStatus {
  String get label => switch (this) {
    BatchStatus.planned => 'Planned',
    BatchStatus.cooking => 'Cooking',
    BatchStatus.available => 'Available',
    BatchStatus.soldOut => 'Sold out',
    BatchStatus.paused => 'Paused',
  };

  static BatchStatus fromString(String value) {
    return BatchStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => BatchStatus.planned,
    );
  }
}

/// A BATCH is the app's only sellable unit — one cooking event, a fixed
/// quantity, a time window. There are no generic "products".
class BatchEntity extends Equatable {
  final String id;
  final String sellerId;
  final String sellerName;
  final String? sellerPhotoUrl;
  final String title;
  final String description;
  final List<String> imageUrls;

  /// Optional short clips (e.g. the cooking process) shown after the
  /// photos in the batch detail carousel. Empty when the seller didn't
  /// attach any — video is always optional, never required.
  final List<String> videoUrls;

  final double price;
  final int totalQuantity;
  final int remainingQuantity;
  final int reservedQuantity;
  final int soldQuantity;
  final BatchStatus status;
  final String category;

  /// When the food was actually cooked — freshness is always computed from
  /// this timestamp, never stored as a status label.
  final DateTime cookedAt;

  /// When the seller plans to have it ready (used before `cookedAt` is set,
  /// e.g. while status is `planned`).
  final DateTime availabilityTime;

  /// Pickup window. Start defaults to [availabilityTime]; end to +2 h.
  final DateTime? pickupEnd;

  /// Exact pickup place. Write-only on the client: stored in the seller-only
  /// `private/pickup` subdocument and shown to a buyer only after "Иду".
  final String? pickupPlace;

  final double latitude;
  final double longitude;
  final String geohash;
  final String? buildingId;

  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;

  const BatchEntity({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    this.sellerPhotoUrl,
    required this.title,
    required this.description,
    required this.imageUrls,
    this.videoUrls = const [],
    required this.price,
    required this.totalQuantity,
    required this.remainingQuantity,
    required this.reservedQuantity,
    required this.soldQuantity,
    required this.status,
    required this.category,
    required this.cookedAt,
    required this.availabilityTime,
    this.pickupEnd,
    this.pickupPlace,
    required this.latitude,
    required this.longitude,
    required this.geohash,
    this.buildingId,
    this.likesCount = 0,
    this.commentsCount = 0,
    required this.createdAt,
  });

  bool get isSoldOut => remainingQuantity <= 0 || status == BatchStatus.soldOut;
  bool get isPreorderable =>
      status == BatchStatus.planned && remainingQuantity > 0;
  bool get isOrderable => !isSoldOut && status != BatchStatus.paused;
  bool get hasVideo => videoUrls.isNotEmpty;

  /// Copy with the fields a seller may edit after publishing.
  BatchEntity withEdits({
    String? title,
    String? description,
    double? price,
    DateTime? availabilityTime,
  }) {
    return BatchEntity(
      id: id,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhotoUrl: sellerPhotoUrl,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrls: imageUrls,
      videoUrls: videoUrls,
      price: price ?? this.price,
      totalQuantity: totalQuantity,
      remainingQuantity: remainingQuantity,
      reservedQuantity: reservedQuantity,
      soldQuantity: soldQuantity,
      status: status,
      category: category,
      cookedAt: cookedAt,
      availabilityTime: availabilityTime ?? this.availabilityTime,
      pickupEnd: pickupEnd,
      latitude: latitude,
      longitude: longitude,
      geohash: geohash,
      buildingId: buildingId,
      likesCount: likesCount,
      commentsCount: commentsCount,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    sellerId,
    sellerName,
    sellerPhotoUrl,
    title,
    description,
    imageUrls,
    videoUrls,
    price,
    totalQuantity,
    remainingQuantity,
    reservedQuantity,
    soldQuantity,
    status,
    category,
    cookedAt,
    availabilityTime,
    pickupEnd,
    pickupPlace,
    latitude,
    longitude,
    geohash,
    buildingId,
    likesCount,
    commentsCount,
    createdAt,
  ];
}
