import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/geohash_service.dart';

import '../../domain/entities/batch_entity.dart';

/// Firestore document shape for `/batches/{batchId}`. See
/// docs/FIRESTORE_SCHEMA.md.
class BatchModel extends BatchEntity {
  const BatchModel({
    required super.id,
    required super.sellerId,
    required super.sellerName,
    super.sellerPhotoUrl,
    required super.title,
    required super.description,
    required super.imageUrls,
    super.videoUrls,
    required super.price,
    required super.totalQuantity,
    required super.remainingQuantity,
    required super.reservedQuantity,
    required super.soldQuantity,
    required super.status,
    required super.category,
    required super.cookedAt,
    required super.availabilityTime,
    super.pickupEnd,
    super.pickupPlace,
    super.deliveryAvailable,
    super.deliveryRadiusKm,
    super.deliveryFee,
    super.ingredients,
    super.caloriesPer100g,
    super.portionGrams,
    super.dietaryTags,
    super.allergens,
    super.addons,
    required super.latitude,
    required super.longitude,
    required super.geohash,
    super.buildingId,
    super.likesCount,
    super.commentsCount,
    required super.createdAt,
  });

  factory BatchModel.fromJson(Map<String, dynamic> json, String id) {
    DateTime toDate(dynamic raw) =>
        raw is Timestamp ? raw.toDate() : DateTime.now();

    return BatchModel(
      id: id,
      sellerId: json['sellerId'] as String,
      sellerName: json['sellerName'] as String? ?? 'Neighbour',
      sellerPhotoUrl: json['sellerPhotoUrl'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrls:
          (json['imageUrls'] as List<dynamic>?)?.cast<String>() ?? const [],
      videoUrls:
          (json['videoUrls'] as List<dynamic>?)?.cast<String>() ?? const [],
      price: (json['price'] as num?)?.toDouble() ?? 0,
      totalQuantity: json['totalQuantity'] as int? ?? 0,
      remainingQuantity: json['remainingQuantity'] as int? ?? 0,
      reservedQuantity: json['reservedQuantity'] as int? ?? 0,
      soldQuantity: json['soldQuantity'] as int? ?? 0,
      status: BatchStatusX.fromString(json['status'] as String? ?? 'planned'),
      category: json['category'] as String? ?? 'other',
      cookedAt: toDate(json['cookedAt']),
      availabilityTime: toDate(json['availabilityTime']),
      pickupEnd: json['pickupEnd'] is Timestamp
          ? (json['pickupEnd'] as Timestamp).toDate()
          : null,
      deliveryAvailable: json['deliveryAvailable'] as bool? ?? false,
      deliveryRadiusKm: (json['deliveryRadiusKm'] as num?)?.toDouble(),
      deliveryFee: (json['deliveryFee'] as num?)?.toInt() ?? 0,
      ingredients: json['ingredients'] as String? ?? '',
      caloriesPer100g: (json['caloriesPer100g'] as num?)?.toInt(),
      portionGrams: (json['portionGrams'] as num?)?.toInt(),
      dietaryTags: List<String>.from(json['dietaryTags'] as List? ?? const []),
      allergens: List<String>.from(json['allergens'] as List? ?? const []),
      addons: ((json['addons'] as List?) ?? const [])
          .whereType<Map>()
          .map((m) => BatchAddon.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      geohash: json['geohash'] as String? ?? '',
      buildingId: json['buildingId'] as String?,
      likesCount: json['likesCount'] as int? ?? 0,
      commentsCount: json['commentsCount'] as int? ?? 0,
      createdAt: toDate(json['createdAt']),
    );
  }

  /// Fields written on create — seeds `remainingQuantity = totalQuantity`
  /// and zeroes the mutable stock counters. After this, `remainingQuantity`
  /// / `reservedQuantity` / `soldQuantity` are Cloud-Function-only.
  Map<String, dynamic> toCreateJson() {
    return {
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerPhotoUrl': sellerPhotoUrl,
      'title': title,
      'description': description,
      'imageUrls': imageUrls,
      'videoUrls': videoUrls,
      'price': price,
      'totalQuantity': totalQuantity,
      'remainingQuantity': totalQuantity,
      'reservedQuantity': 0,
      'soldQuantity': 0,
      'status': status.name,
      'category': category,
      'cookedAt': Timestamp.fromDate(cookedAt),
      'availabilityTime': Timestamp.fromDate(availabilityTime),
      'pickupStart': Timestamp.fromDate(availabilityTime),
      'pickupEnd': Timestamp.fromDate(
        pickupEnd ?? availabilityTime.add(const Duration(hours: 2)),
      ),
      'deliveryAvailable': deliveryAvailable,
      'deliveryFee': deliveryAvailable ? deliveryFee : 0,
      'deliveryRadiusKm': deliveryAvailable ? deliveryRadiusKm : null,
      'ingredients': ingredients,
      'caloriesPer100g': caloriesPer100g,
      'portionGrams': portionGrams,
      'dietaryTags': dietaryTags,
      'allergens': allergens,
      'addons': addons.map((a) => a.toJson()).toList(),
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
      'geoPrefixes': GeohashService.feedPrefixes(geohash),
      'buildingId': buildingId,
      'likesCount': 0,
      'commentsCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Fields a seller may edit post-creation — deliberately excludes the
  /// stock counters (Cloud-Function-only) and `sellerId`/`createdAt`.
  Map<String, dynamic> toUpdateJson() {
    return {
      'title': title,
      'description': description,
      'imageUrls': imageUrls,
      'videoUrls': videoUrls,
      'price': price,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
      'geoPrefixes': GeohashService.feedPrefixes(geohash),
      'deliveryAvailable': deliveryAvailable,
      'deliveryFee': deliveryAvailable ? deliveryFee : 0,
      'deliveryRadiusKm': deliveryAvailable ? deliveryRadiusKm : null,
      'ingredients': ingredients,
      'caloriesPer100g': caloriesPer100g,
      'portionGrams': portionGrams,
      'dietaryTags': dietaryTags,
      'allergens': allergens,
      'addons': addons.map((a) => a.toJson()).toList(),
      'availabilityTime': Timestamp.fromDate(availabilityTime),
      'pickupStart': Timestamp.fromDate(availabilityTime),
      if (pickupEnd != null) 'pickupEnd': Timestamp.fromDate(pickupEnd!),
    };
  }
}
