import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// All auth use cases grouped in one file — each is a thin, single-purpose
/// wrapper the presentation layer (AuthBloc) calls instead of touching the
/// repository directly. Kept together because they're small and share no
/// state; split out if any grows real branching logic.
class SendPhoneOtp {
  final AuthRepository repository;
  SendPhoneOtp(this.repository);

  Future<Either<Failure, void>> call({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
  }) {
    return repository.sendPhoneOtp(
      phoneNumber: phoneNumber,
      onCodeSent: onCodeSent,
    );
  }
}

class VerifyOtp {
  final AuthRepository repository;
  VerifyOtp(this.repository);

  Future<Either<Failure, UserEntity>> call({
    required String verificationId,
    required String smsCode,
  }) {
    return repository.verifyOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );
  }
}

class SignOut {
  final AuthRepository repository;
  SignOut(this.repository);

  Future<Either<Failure, void>> call() => repository.signOut();
}

class GetCurrentUser {
  final AuthRepository repository;
  GetCurrentUser(this.repository);

  Future<Either<Failure, UserEntity?>> call() => repository.getCurrentUser();
}

class ToggleSellerMode {
  final AuthRepository repository;
  ToggleSellerMode(this.repository);

  Future<Either<Failure, void>> call({
    required String userId,
    required bool isSellerMode,
  }) {
    return repository.toggleSellerMode(
      userId: userId,
      isSellerMode: isSellerMode,
    );
  }
}

/// Public fetch of any user's profile — powers the buyer-facing seller
/// profile page as well as re-fetching your own profile after an edit.
class GetUserProfile {
  final AuthRepository repository;
  GetUserProfile(this.repository);

  Future<Either<Failure, UserEntity>> call(String userId) =>
      repository.getUserProfile(userId);
}

/// Any field left null keeps its current value — callers pass only the
/// field(s) that changed, same convention as CreateBatchFieldChanged.
class UpdateSellerProfile {
  final AuthRepository repository;
  UpdateSellerProfile(this.repository);

  Future<Either<Failure, void>> call({
    required String userId,
    String? name,
    String? phoneNumber,
    String? email,
    String? address,
    String? bio,
    double? latitude,
    double? longitude,
  }) {
    return repository.updateProfile(
      userId: userId,
      name: name,
      phoneNumber: phoneNumber,
      email: email,
      address: address,
      bio: bio,
      latitude: latitude,
      longitude: longitude,
    );
  }
}

class UpdateProfileImage {
  final AuthRepository repository;
  UpdateProfileImage(this.repository);

  Future<Either<Failure, String>> call({
    required File file,
    required String userId,
    required bool isCover,
    bool isPaymentQr = false,
  }) {
    return repository.updateProfileImage(
      file: file,
      userId: userId,
      isCover: isCover,
      isPaymentQr: isPaymentQr,
    );
  }
}

class UploadKitchenPhotos {
  final AuthRepository repository;
  UploadKitchenPhotos(this.repository);

  Future<Either<Failure, List<String>>> call({
    required List<File> files,
    required String userId,
  }) {
    return repository.uploadKitchenPhotos(files: files, userId: userId);
  }
}

class RemoveKitchenPhoto {
  final AuthRepository repository;
  RemoveKitchenPhoto(this.repository);

  Future<Either<Failure, void>> call({
    required String userId,
    required String photoUrl,
  }) {
    return repository.removeKitchenPhoto(userId: userId, photoUrl: photoUrl);
  }
}
