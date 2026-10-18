import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Stream<UserEntity?> get authStateChanges => remoteDataSource.authStateChanges;

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final user = await remoteDataSource.getCurrentUser();
      return Right(user);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
  }) async {
    try {
      await remoteDataSource.sendPhoneOtp(
        phoneNumber: phoneNumber,
        onCodeSent: onCodeSent,
      );
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final user = await remoteDataSource.verifyOtp(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      return Right(user);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await remoteDataSource.signOut();
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> toggleSellerMode({
    required String userId,
    required bool isSellerMode,
  }) async {
    try {
      await remoteDataSource.toggleSellerMode(
        userId: userId,
        isSellerMode: isSellerMode,
      );
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getUserProfile(String userId) async {
    try {
      final user = await remoteDataSource.getUserProfile(userId);
      return Right(user);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? email,
    String? address,
    String? bio,
    double? latitude,
    double? longitude,
  }) async {
    try {
      await remoteDataSource.updateProfile(
        userId: userId,
        name: name,
        phoneNumber: phoneNumber,
        email: email,
        address: address,
        bio: bio,
        latitude: latitude,
        longitude: longitude,
      );
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, String>> updateProfileImage({
    required File file,
    required String userId,
    required bool isCover,
    bool isPaymentQr = false,
  }) async {
    try {
      final url = await remoteDataSource.updateProfileImage(
        file: file,
        userId: userId,
        isCover: isCover,
        isPaymentQr: isPaymentQr,
      );
      return Right(url);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> uploadKitchenPhotos({
    required List<File> files,
    required String userId,
  }) async {
    try {
      final urls = await remoteDataSource.uploadKitchenPhotos(
        files: files,
        userId: userId,
      );
      return Right(urls);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> removeKitchenPhoto({
    required String userId,
    required String photoUrl,
  }) async {
    try {
      await remoteDataSource.removeKitchenPhoto(
        userId: userId,
        photoUrl: photoUrl,
      );
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  /// Shared error mapper — checks the specific exception types our data
  /// sources throw before falling back to a generic [UnknownFailure]. Keeps
  /// the real message (e.g. a Firebase Storage/Auth error string) attached
  /// to the [Failure] the UI displays, instead of losing it to a catch-all.
  Failure _mapError(Object e) {
    return ErrorMapper.toFailure(e);
  }
}
