import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/firestore_paths.dart';
import '../utils/app_logger.dart';

/// Registers the device for push notifications and keeps the user's FCM
/// token in sync in Firestore so Cloud Functions can target it (order
/// status changes, "batch near you" alerts, reservation-expiry warnings).
class MessagingService {
  final FirebaseMessaging _messaging;
  final FirebaseFirestore _db;

  MessagingService({FirebaseMessaging? messaging, FirebaseFirestore? firestore})
    : _messaging = messaging ?? FirebaseMessaging.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  Future<void> requestPermission() async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
  }

  Future<void> syncTokenForUser(String userId) async {
    final token = await _messaging.getToken();
    if (token == null) return;
    AppLogger.api('Firestore.set', {
      'path': 'users/$userId',
      'field': 'fcmTokens',
    });
    await _db.collection(FirestorePaths.users).doc(userId).set({
      'fcmTokens': FieldValue.arrayUnion([token]),
    }, SetOptions(merge: true));
    AppLogger.apiResult('Firestore.set users/$userId', 'ok');

    _messaging.onTokenRefresh.listen((newToken) {
      AppLogger.api('Firestore.set', {
        'path': 'users/$userId',
        'field': 'fcmTokens',
      });
      _db
          .collection(FirestorePaths.users)
          .doc(userId)
          .set({
            'fcmTokens': FieldValue.arrayUnion([newToken]),
          }, SetOptions(merge: true))
          .then(
            (_) => AppLogger.apiResult('Firestore.set users/$userId', 'ok'),
          );
    });
  }

  /// The push that launched the app from a terminated state, if any.
  Future<RemoteMessage?> get initialMessage => _messaging.getInitialMessage();

  Future<AuthorizationStatus> permissionStatus() async =>
      (await _messaging.getNotificationSettings()).authorizationStatus;

  Stream<RemoteMessage> get onForegroundMessage => FirebaseMessaging.onMessage;

  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;
}
