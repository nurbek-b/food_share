import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity?> get authStateChanges;

  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Public fetch of any user's profile doc — used for the buyer-facing
  /// seller profile page, not just the signed-in user.
  Future<Either<Failure, UserEntity>> getUserProfile(String userId);

  Future<Either<Failure, void>> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
  });

  Future<Either<Failure, UserEntity>> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<Either<Failure, void>> signOut();

  Future<Either<Failure, void>> toggleSellerMode({
    required String userId,
    required bool isSellerMode,
  });

  /// Updates any subset of contact/business fields — callers pass only
  /// what changed, same convention as CreateBatchFieldChanged.
  Future<Either<Failure, void>> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? email,
    String? address,
    String? bio,
    double? latitude,
    double? longitude,
  });

  /// Uploads photos to Storage and appends their URLs to the user's
  /// `kitchenPhotoUrls` array.
  /// Uploads a new avatar (or cover when [isCover]) and stores its URL.
  Future<Either<Failure, String>> updateProfileImage({
    required File file,
    required String userId,
    required bool isCover,
    bool isPaymentQr = false,
  });

  Future<Either<Failure, List<String>>> uploadKitchenPhotos({
    required List<File> files,
    required String userId,
  });

  /// Deletes [photoUrl] from Storage and removes it from the user's
  /// `kitchenPhotoUrls` array.
  Future<Either<Failure, void>> removeKitchenPhoto({
    required String userId,
    required String photoUrl,
  });
}
