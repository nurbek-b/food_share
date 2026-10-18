part of 'seller_profile_bloc.dart';

sealed class SellerProfileEvent extends Equatable {
  const SellerProfileEvent();
  @override
  List<Object?> get props => [];
}

/// Seeds the form with the signed-in user's current profile — dispatched
/// once when the edit page opens.
class SellerProfileLoaded extends SellerProfileEvent {
  final UserEntity user;
  const SellerProfileLoaded(this.user);
  @override
  List<Object?> get props => [user];
}

/// Any field left null keeps its current value — callers pass only the
/// field(s) that changed (e.g. from a single TextField's onChanged).
class SellerProfileFieldChanged extends SellerProfileEvent {
  final String? name;
  final String? phoneNumber;
  final String? email;
  final String? address;
  final String? bio;
  final double? latitude;
  final double? longitude;

  const SellerProfileFieldChanged({
    this.name,
    this.phoneNumber,
    this.email,
    this.address,
    this.bio,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [
    name,
    phoneNumber,
    email,
    address,
    bio,
    latitude,
    longitude,
  ];
}

/// Kitchen photos take effect immediately (upload-on-pick, delete-on-remove)
/// rather than being staged behind the Save button — the gallery is its
/// own instantly-consistent list, independent of the contact-info form.
class SellerProfilePhotosPicked extends SellerProfileEvent {
  final List<File> files;
  const SellerProfilePhotosPicked(this.files);
  @override
  List<Object?> get props => [files];
}

class SellerProfilePhotoRemoved extends SellerProfileEvent {
  final String photoUrl;
  const SellerProfilePhotoRemoved(this.photoUrl);
  @override
  List<Object?> get props => [photoUrl];
}

/// Saves the contact-info fields (name/phone/email/address/bio).
class SellerProfileSaved extends SellerProfileEvent {
  const SellerProfileSaved();
}
