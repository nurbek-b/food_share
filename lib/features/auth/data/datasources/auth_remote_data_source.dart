import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/firebase_auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/geohash_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<UserModel?> get authStateChanges;
  Future<UserModel?> getCurrentUser();
  Future<UserModel> getUserProfile(String userId);
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
  });
  Future<UserModel> verifyOtp({
    required String verificationId,
    required String smsCode,
  });
  Future<void> signOut();
  Future<void> toggleSellerMode({
    required String userId,
    required bool isSellerMode,
  });
  Future<void> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? email,
    String? address,
    String? bio,
    double? latitude,
    double? longitude,
  });
  Future<List<String>> uploadKitchenPhotos({
    required List<File> files,
    required String userId,
  });
  Future<void> removeKitchenPhoto({
    required String userId,
    required String photoUrl,
  });
  Future<String> updateProfileImage({
    required File file,
    required String userId,
    required bool isCover,
    bool isPaymentQr = false,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuthService authService;
  final FirestoreService firestoreService;
  final StorageService storageService;

  AuthRemoteDataSourceImpl({
    required this.authService,
    required this.firestoreService,
    required this.storageService,
  });

  CollectionReference<Map<String, dynamic>> get _users =>
      firestoreService.collection(FirestorePaths.users);

  @override
  Stream<UserModel?> get authStateChanges {
    return authService.authStateChanges.asyncMap((user) async {
      if (user == null) return null;
      return _loadOrCreateUserDoc(
        user.uid,
        fallbackName: user.displayName,
        authPhone: user.phoneNumber,
      );
    });
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = authService.currentUser;
    if (user == null) return null;
    return _loadOrCreateUserDoc(
      user.uid,
      fallbackName: user.displayName,
      authPhone: user.phoneNumber,
    );
  }

  @override
  Future<UserModel> getUserProfile(String userId) async {
    AppLogger.api('Firestore.get', {'path': 'users/$userId'});
    final doc = await _users.doc(userId).get();
    if (!doc.exists || doc.data() == null) {
      AppLogger.error('Firestore.get users/$userId', 'not found');
      throw const ServerException('User not found');
    }
    AppLogger.apiResult('Firestore.get users/$userId', doc.data());
    return UserModel.fromJson(doc.data()!, userId);
  }

  Future<UserModel> _loadOrCreateUserDoc(
    String uid, {
    String? fallbackName,
    String? authPhone,
  }) async {
    AppLogger.api('Firestore.get', {'path': 'users/$uid'});
    final doc = await _users.doc(uid).get();
    if (doc.exists && doc.data() != null) {
      AppLogger.apiResult('Firestore.get users/$uid', doc.data());
      final existing = UserModel.fromJson(doc.data()!, uid);
      // Phone is the login identity: always mirror it into the profile.
      if (authPhone != null &&
          authPhone.isNotEmpty &&
          existing.phoneNumber != authPhone) {
        await _users.doc(uid).set({
          'phoneNumber': authPhone,
        }, SetOptions(merge: true));
        return existing.copyWith(phoneNumber: authPhone);
      }
      return existing;
    }
    final model = UserModel(
      id: uid,
      name: fallbackName,
      phoneNumber: authPhone,
      createdAt: DateTime.now(),
    );
    AppLogger.api('Firestore.set', {'path': 'users/$uid'});
    await _users.doc(uid).set(model.toJson());
    AppLogger.apiResult('Firestore.set users/$uid', 'created');
    return model;
  }

  @override
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
  }) async {
    // verifyPhoneNumber returns before the SMS is sent; surface the first
    // outcome (code sent or failure) to the caller.
    final done = Completer<void>();
    await authService.sendPhoneOtp(
      phoneNumber: phoneNumber,
      onCodeSent: (id) {
        onCodeSent(id);
        if (!done.isCompleted) done.complete();
      },
      onError: (message) {
        if (!done.isCompleted) done.completeError(AuthException(message));
      },
    );
    await done.future.timeout(const Duration(seconds: 70), onTimeout: () {});
  }

  @override
  Future<UserModel> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final user = await authService.verifyOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _loadOrCreateUserDoc(
      user.uid,
      fallbackName: user.displayName,
      authPhone: user.phoneNumber,
    );
  }

  @override
  Future<void> signOut() => authService.signOut();

  @override
  Future<void> toggleSellerMode({
    required String userId,
    required bool isSellerMode,
  }) async {
    AppLogger.api('Firestore.set', {
      'path': 'users/$userId',
      'isSellerMode': isSellerMode,
    });
    await _users.doc(userId).set({
      'isSellerMode': isSellerMode,
    }, SetOptions(merge: true));
    AppLogger.apiResult('Firestore.set users/$userId', 'ok');
  }

  @override
  Future<void> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? email,
    String? address,
    String? bio,
    double? latitude,
    double? longitude,
  }) async {
    final update = <String, dynamic>{};
    if (name != null) update['name'] = name;
    if (phoneNumber != null) update['phoneNumber'] = phoneNumber;
    if (email != null) update['email'] = email;
    if (address != null) update['address'] = address;
    if (bio != null) update['bio'] = bio;
    if (latitude != null) update['latitude'] = latitude;
    if (longitude != null) update['longitude'] = longitude;
    if (latitude != null && longitude != null) {
      update['geohash'] = GeohashService.encode(latitude, longitude);
    }
    if (update.isEmpty) return;
    AppLogger.api('Firestore.set', {
      'path': 'users/$userId',
      'fields': update.keys.join(','),
    });
    await _users.doc(userId).set(update, SetOptions(merge: true));
    AppLogger.apiResult('Firestore.set users/$userId', 'ok');
  }

  @override
  Future<List<String>> uploadKitchenPhotos({
    required List<File> files,
    required String userId,
  }) async {
    final urls = await storageService.uploadKitchenPhotos(
      files: files,
      userId: userId,
    );
    AppLogger.api('Firestore.set', {
      'path': 'users/$userId',
      'kitchenPhotoUrls': '+${urls.length}',
    });
    await _users.doc(userId).set({
      'kitchenPhotoUrls': FieldValue.arrayUnion(urls),
    }, SetOptions(merge: true));
    AppLogger.apiResult('Firestore.set users/$userId', 'ok');
    return urls;
  }

  @override
  Future<void> removeKitchenPhoto({
    required String userId,
    required String photoUrl,
  }) async {
    await storageService.deleteKitchenPhoto(photoUrl);
    AppLogger.api('Firestore.set', {
      'path': 'users/$userId',
      'kitchenPhotoUrls': '-1',
    });
    await _users.doc(userId).set({
      'kitchenPhotoUrls': FieldValue.arrayRemove([photoUrl]),
    }, SetOptions(merge: true));
    AppLogger.apiResult('Firestore.set users/$userId', 'ok');
  }

  @override
  Future<String> updateProfileImage({
    required File file,
    required String userId,
    required bool isCover,
    bool isPaymentQr = false,
  }) async {
    final url = await storageService.uploadProfileImage(
      file: file,
      userId: userId,
      folder: isPaymentQr ? 'payment_qr' : 'profile_images',
    );
    final field = isPaymentQr
        ? 'paymentQrUrl'
        : (isCover ? 'coverUrl' : 'photoUrl');
    await _users.doc(userId).set({field: url}, SetOptions(merge: true));
    AppLogger.apiResult('Firestore.set users/$userId', field);
    return url;
  }
}
