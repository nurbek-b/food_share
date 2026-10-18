import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';

/// Firestore document shape for `/users/{uid}`. See docs/FIRESTORE_SCHEMA.md.
class UserModel extends UserEntity {
  final String? geohash;
  final List<String> fcmTokens;

  const UserModel({
    required super.id,
    super.name,
    super.email,
    super.phoneNumber,
    super.photoUrl,
    super.coverUrl,
    super.paymentQrUrl,
    super.isSellerMode,
    super.buildingId,
    super.address,
    super.latitude,
    super.longitude,
    super.bio,
    super.kitchenPhotoUrls,
    required super.createdAt,
    this.geohash,
    this.fcmTokens = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String id) {
    final createdAtRaw = json['createdAt'];
    return UserModel(
      id: id,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      photoUrl: json['photoUrl'] as String?,
      coverUrl: json['coverUrl'] as String?,
      paymentQrUrl: json['paymentQrUrl'] as String?,
      isSellerMode: json['isSellerMode'] as bool? ?? false,
      buildingId: json['buildingId'] as String?,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      bio: json['bio'] as String?,
      kitchenPhotoUrls:
          (json['kitchenPhotoUrls'] as List<dynamic>?)?.cast<String>() ??
          const [],
      geohash: json['geohash'] as String?,
      fcmTokens:
          (json['fcmTokens'] as List<dynamic>?)?.cast<String>() ?? const [],
      createdAt: createdAtRaw is Timestamp
          ? createdAtRaw.toDate()
          : DateTime.now(),
    );
  }

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
    id: entity.id,
    name: entity.name,
    email: entity.email,
    phoneNumber: entity.phoneNumber,
    photoUrl: entity.photoUrl,
    coverUrl: entity.coverUrl,
    paymentQrUrl: entity.paymentQrUrl,
    isSellerMode: entity.isSellerMode,
    buildingId: entity.buildingId,
    address: entity.address,
    latitude: entity.latitude,
    longitude: entity.longitude,
    bio: entity.bio,
    kitchenPhotoUrls: entity.kitchenPhotoUrls,
    createdAt: entity.createdAt,
  );

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'coverUrl': coverUrl,
      'paymentQrUrl': paymentQrUrl,
      'isSellerMode': isSellerMode,
      'buildingId': buildingId,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'bio': bio,
      'kitchenPhotoUrls': kitchenPhotoUrls,
      'geohash': geohash,
      'fcmTokens': fcmTokens,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? photoUrl,
    String? coverUrl,
    String? paymentQrUrl,
    bool? isSellerMode,
    String? buildingId,
    String? address,
    double? latitude,
    double? longitude,
    String? bio,
    List<String>? kitchenPhotoUrls,
    String? geohash,
    List<String>? fcmTokens,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      paymentQrUrl: paymentQrUrl ?? this.paymentQrUrl,
      isSellerMode: isSellerMode ?? this.isSellerMode,
      buildingId: buildingId ?? this.buildingId,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      bio: bio ?? this.bio,
      kitchenPhotoUrls: kitchenPhotoUrls ?? this.kitchenPhotoUrls,
      geohash: geohash ?? this.geohash,
      fcmTokens: fcmTokens ?? this.fcmTokens,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
