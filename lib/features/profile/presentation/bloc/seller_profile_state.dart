part of 'seller_profile_bloc.dart';

class SellerProfileState extends Equatable {
  final UserEntity? user;
  final String name;
  final String phoneNumber;
  final String email;
  final String address;
  final String bio;

  /// Only set when the user picked a new point on the map this session.
  final double? latitude;
  final double? longitude;
  final List<String> kitchenPhotoUrls;
  final bool isUploadingPhoto;
  final bool isSaving;
  final bool saved;
  final String? errorMessage;

  const SellerProfileState({
    this.user,
    this.name = '',
    this.phoneNumber = '',
    this.email = '',
    this.address = '',
    this.bio = '',
    this.latitude,
    this.longitude,
    this.kitchenPhotoUrls = const [],
    this.isUploadingPhoto = false,
    this.isSaving = false,
    this.saved = false,
    this.errorMessage,
  });

  SellerProfileState copyWith({
    UserEntity? user,
    String? name,
    String? phoneNumber,
    String? email,
    String? address,
    String? bio,
    double? latitude,
    double? longitude,
    List<String>? kitchenPhotoUrls,
    bool? isUploadingPhoto,
    bool? isSaving,
    bool? saved,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SellerProfileState(
      user: user ?? this.user,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      bio: bio ?? this.bio,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      kitchenPhotoUrls: kitchenPhotoUrls ?? this.kitchenPhotoUrls,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      isSaving: isSaving ?? this.isSaving,
      saved: saved ?? this.saved,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    user,
    name,
    phoneNumber,
    email,
    address,
    bio,
    latitude,
    longitude,
    kitchenPhotoUrls,
    isUploadingPhoto,
    isSaving,
    saved,
    errorMessage,
  ];
}
