import 'package:firebase_auth/firebase_auth.dart';

import '../errors/error_mapper.dart';
import '../errors/exceptions.dart';
import '../utils/app_logger.dart';

/// Thin wrapper around the Firebase Auth SDK (phone sign-in only).
/// Feature data sources depend on this instead of touching `FirebaseAuth`
/// directly, so auth can be mocked in tests and swapped without touching
/// feature code.
class FirebaseAuthService {
  final FirebaseAuth _auth;

  FirebaseAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Starts phone verification. [onCodeSent] receives the verificationId
  /// to pass back into [verifyOtp].
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String message) onError,
  }) async {
    AppLogger.api('FirebaseAuth.verifyPhoneNumber', {
      'phone': _maskPhone(phoneNumber),
    });
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        AppLogger.apiResult('FirebaseAuth.verifyPhoneNumber', 'auto-verified');
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        AppLogger.error(
          'FirebaseAuth.verifyPhoneNumber',
          '${e.code}: ${e.message ?? 'Verification failed'}',
        );
        onError(ErrorMapper.userMessage(e));
      },
      codeSent: (verificationId, _) {
        AppLogger.apiResult('FirebaseAuth.verifyPhoneNumber', 'codeSent');
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<User> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    AppLogger.api('FirebaseAuth.signInWithCredential(phone)');
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user == null) throw const AuthException('No user returned');
      AppLogger.apiResult(
        'FirebaseAuth.signInWithCredential(phone)',
        'uid=${user.uid}',
      );
      return user;
    } on FirebaseAuthException catch (e) {
      AppLogger.error(
        'FirebaseAuth.signInWithCredential(phone)',
        '${e.code}: ${e.message ?? 'Invalid code'}',
      );
      throw AuthException(e.message ?? 'Invalid code', e.code);
    }
  }

  Future<void> signOut() async {
    AppLogger.api('FirebaseAuth.signOut');
    await _auth.signOut();
    AppLogger.apiResult('FirebaseAuth.signOut', 'ok');
  }

  /// Keeps a phone number's shape visible in logs (helpful for telling
  /// test accounts apart) without printing the full number.
  static String _maskPhone(String phoneNumber) {
    if (phoneNumber.length <= 4) return '***';
    return '${'*' * (phoneNumber.length - 4)}${phoneNumber.substring(phoneNumber.length - 4)}';
  }
}
