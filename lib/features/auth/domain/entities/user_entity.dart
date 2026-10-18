import 'package:equatable/equatable.dart';

/// Domain-level user — no JSON/Firestore concerns here, that lives in
/// [UserModel] (data layer). Presentation code should depend on this type.
class UserEntity extends Equatable {
  final String id;
  final String? name;
  final String? email;
  final String? phoneNumber;
  final String? photoUrl;

  /// Profile cover image (kitchen / workshop banner).
  final String? coverUrl;

  /// Seller's payment QR (bank / wallet) shown to buyers on their order.
  final String? paymentQrUrl;
  final bool isSellerMode;
  final String? buildingId;
  final String? address;
  final double? latitude;
  final double? longitude;

  /// Short seller bio shown on their public profile — optional, unrelated
  /// to seller mode itself (a buyer-only account can still have one).
  final String? bio;

  /// Kitchen/workspace photos a seller adds to their public profile to
  /// build buyer trust. Empty for buyers who never enabled seller mode.
  final List<String> kitchenPhotoUrls;

  final DateTime createdAt;

  const UserEntity({
    required this.id,
    this.name,
    this.email,
    this.phoneNumber,
    this.photoUrl,
    this.coverUrl,
    this.paymentQrUrl,
    this.isSellerMode = false,
    this.buildingId,
    this.address,
    this.latitude,
    this.longitude,
    this.bio,
    this.kitchenPhotoUrls = const [],
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phoneNumber,
    photoUrl,
    coverUrl,
    paymentQrUrl,
    isSellerMode,
    buildingId,
    address,
    latitude,
    longitude,
    bio,
    kitchenPhotoUrls,
    createdAt,
  ];
}
