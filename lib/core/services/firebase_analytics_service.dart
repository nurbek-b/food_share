import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'analytics_service.dart';

/// Firebase Analytics (GA4 + BigQuery export) and Crashlytics.
/// Screens and events are also written to Crashlytics as breadcrumbs, so every
/// crash report shows what the user did right before it.
class FirebaseAnalyticsService implements AnalyticsService {
  final FirebaseAnalytics _fa = FirebaseAnalytics.instance;
  final FirebaseCrashlytics _cr = FirebaseCrashlytics.instance;

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    await _fa.setAnalyticsCollectionEnabled(enabled);
    await _cr.setCrashlyticsCollectionEnabled(enabled);
  }

  @override
  Future<void> setUser(String? userId) async {
    await _fa.setUserId(id: userId);
    await _cr.setUserIdentifier(userId ?? '');
  }

  @override
  Future<void> setUserProperty(String name, String? value) =>
      _fa.setUserProperty(name: name, value: value);

  @override
  Future<void> logScreen(String name) async {
    await _cr.log('screen $name');
    await _fa.logScreenView(screenName: name);
  }

  @override
  Future<void> logEvent(String name, Map<String, Object>? params) async {
    await _cr.log('event $name');
    await _fa.logEvent(name: name, parameters: params);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) => _cr.recordError(error, stack, reason: reason, fatal: fatal);
}
