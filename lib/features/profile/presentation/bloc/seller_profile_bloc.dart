import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';

part 'seller_profile_event.dart';
part 'seller_profile_state.dart';

/// Drives the seller's own "Edit profile" screen: contact info (name,
/// phone, email, address, bio) saved as one batch on submit, plus a
/// kitchen-photo gallery that uploads/deletes immediately on each pick or
/// remove tap. This is separate from [AuthBloc] (which owns sign-in state
/// and seller-mode toggling) and from the read-only public
/// `SellerProfilePage` (which has no bloc at all — it's a one-shot fetch).
class SellerProfileBloc extends Bloc<SellerProfileEvent, SellerProfileState> {
  final UpdateSellerProfile updateSellerProfile;
  final UploadKitchenPhotos uploadKitchenPhotos;
  final RemoveKitchenPhoto removeKitchenPhoto;

  SellerProfileBloc({
    required this.updateSellerProfile,
    required this.uploadKitchenPhotos,
    required this.removeKitchenPhoto,
  }) : super(const SellerProfileState()) {
    on<SellerProfileLoaded>(
      (event, emit) => emit(
        state.copyWith(
          user: event.user,
          name: event.user.name ?? '',
          phoneNumber: event.user.phoneNumber ?? '',
          email: event.user.email ?? '',
          address: event.user.address ?? '',
          bio: event.user.bio ?? '',
          kitchenPhotoUrls: event.user.kitchenPhotoUrls,
        ),
      ),
    );
    on<SellerProfileFieldChanged>(
      (event, emit) => emit(
        state.copyWith(
          name: event.name ?? state.name,
          phoneNumber: event.phoneNumber ?? state.phoneNumber,
          email: event.email ?? state.email,
          address: event.address ?? state.address,
          bio: event.bio ?? state.bio,
          latitude: event.latitude ?? state.latitude,
          longitude: event.longitude ?? state.longitude,
        ),
      ),
    );
    on<SellerProfilePhotosPicked>(_onPhotosPicked);
    on<SellerProfilePhotoRemoved>(_onPhotoRemoved);
    on<SellerProfileSaved>(_onSaved);
  }

  Future<void> _onPhotosPicked(
    SellerProfilePhotosPicked event,
    Emitter<SellerProfileState> emit,
  ) async {
    final user = state.user;
    if (user == null || event.files.isEmpty) return;

    emit(state.copyWith(isUploadingPhoto: true, clearError: true));
    final result = await uploadKitchenPhotos(
      files: event.files,
      userId: user.id,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(isUploadingPhoto: false, errorMessage: failure.message),
      ),
      (urls) => emit(
        state.copyWith(
          isUploadingPhoto: false,
          kitchenPhotoUrls: [...state.kitchenPhotoUrls, ...urls],
        ),
      ),
    );
  }

  Future<void> _onPhotoRemoved(
    SellerProfilePhotoRemoved event,
    Emitter<SellerProfileState> emit,
  ) async {
    final user = state.user;
    if (user == null) return;

    // Optimistic removal — the delete is very unlikely to fail in a way
    // the seller can act on, and waiting would make the gallery feel slow.
    final previous = state.kitchenPhotoUrls;
    emit(
      state.copyWith(
        kitchenPhotoUrls: previous.where((u) => u != event.photoUrl).toList(),
      ),
    );
    final result = await removeKitchenPhoto(
      userId: user.id,
      photoUrl: event.photoUrl,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          kitchenPhotoUrls: previous,
          errorMessage: failure.message,
        ),
      ),
      (_) {},
    );
  }

  Future<void> _onSaved(
    SellerProfileSaved event,
    Emitter<SellerProfileState> emit,
  ) async {
    final user = state.user;
    if (user == null) return;

    emit(state.copyWith(isSaving: true, clearError: true, saved: false));
    final result = await updateSellerProfile(
      userId: user.id,
      name: state.name.trim(),
      phoneNumber: state.phoneNumber.trim(),
      email: state.email.trim(),
      address: state.address.trim(),
      bio: state.bio.trim(),
      latitude: state.latitude,
      longitude: state.longitude,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(isSaving: false, errorMessage: failure.message)),
      (_) => emit(state.copyWith(isSaving: false, saved: true)),
    );
  }
}
