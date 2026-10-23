import 'dart:async';

import '../utils/app_logger.dart';

/// Backend for product analytics + crash reporting. The app talks to the
/// static [Analytics] facade; this interface only exists so the Firebase
/// implementation can be swapped (or stubbed in tests).
abstract class AnalyticsService {
  Future<void> setCollectionEnabled(bool enabled);
  Future<void> setUser(String? userId);
  Future<void> setUserProperty(String name, String? value);
  Future<void> logScreen(String name);
  Future<void> logEvent(String name, Map<String, Object>? params);
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  });
}

/// Used in debug builds (unless `--dart-define=ANALYTICS_DEBUG=true`) and in
/// tests: nothing leaves the device.
class NoopAnalyticsService implements AnalyticsService {
  const NoopAnalyticsService();
  @override
  Future<void> setCollectionEnabled(bool enabled) async {}
  @override
  Future<void> setUser(String? userId) async {}
  @override
  Future<void> setUserProperty(String name, String? value) async {}
  @override
  Future<void> logScreen(String name) async {}
  @override
  Future<void> logEvent(String name, Map<String, Object>? params) async {}
  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {}
}

/// Event names. Keep them short, snake_case, ≤ 40 chars (GA4 limit) and
/// **never put personal data in params** (no phone, name, address, text).
class AnalyticsEvents {
  AnalyticsEvents._();

  // Auth funnel: login screen → otp_requested → otp_sent → login_success
  static const otpRequested = 'otp_requested';
  static const otpSent = 'otp_sent';
  static const otpRequestFailed = 'otp_request_failed';
  static const otpFailed = 'otp_failed';
  static const loginSuccess = 'login_success';
  static const logout = 'logout';
  static const consentAccepted = 'consent_accepted';
  static const sellerModeChanged = 'seller_mode_changed';

  // Buyer funnel: feed → dish_opened → order_created → seller answer →
  // buyer_going → order_received
  static const feedCategoryChanged = 'feed_category_changed';
  static const feedRadiusChanged = 'feed_radius_changed';
  static const dishOpened = 'dish_opened';
  static const dishLikeToggled = 'dish_like_toggled';
  static const dishCommentAdded = 'dish_comment_added';
  static const orderCreated = 'order_created';
  static const orderFailed = 'order_failed';
  static const orderStatus = 'order_status';
  static const orderActionFailed = 'order_action_failed';
  static const orderAccepted = 'order_accepted';
  static const orderDeclined = 'order_declined';
  static const orderExtended = 'order_extended';
  static const buyerGoing = 'buyer_going'; // "Иду"
  static const orderCancelled = 'order_cancelled';
  static const orderReceived = 'order_received';
  static const orderNoShow = 'order_no_show';

  // Seller funnel: create-batch screen → batch_published
  static const batchPublished = 'batch_published';
  static const batchPublishFailed = 'batch_publish_failed';

  // System
  static const appError = 'app_error';
  static const pushOpened = 'push_opened';
}

/// Static entry point: `Analytics.event(...)`, `Analytics.screen(...)`.
/// Safe to call from anywhere (blocs, widgets, error handlers): it is a no-op
/// until [use] installs a backend and it never throws.
class Analytics {
  Analytics._();

  static AnalyticsService _service = const NoopAnalyticsService();
  static String? _lastScreen;
  static String? _uid;
  static String? _role;
  static String? _lang;
  static final Map<String, DateTime> _errorSeen = {};

  static void use(AnalyticsService service) => _service = service;

  static void setCollectionEnabled(bool enabled) =>
      _safe(() => _service.setCollectionEnabled(enabled));

  /// Route patterns only (`/batch/:id`), never concrete ids or user data.
  static void screen(String route) {
    if (route == '/splash' || route == _lastScreen) return;
    _lastScreen = route;
    AppLogger.event('screen_view', {'screen': route});
    _safe(() => _service.logScreen(route));
  }

  static void event(String name, [Map<String, Object?>? params]) {
    final clean = _clean(params);
    AppLogger.event(name, clean);
    _safe(() => _service.logEvent(name, clean));
  }

  /// Links events to a user. Call only after the user accepted the consent
  /// screen; pass null on sign-out.
  static void identify(String? userId) {
    if (userId == _uid) return;
    _uid = userId;
    _safe(() => _service.setUser(userId));
  }

  /// Non-identifying segments, safe to set before consent.
  static void setProfile({String? role, String? language}) {
    if (role != null && role != _role) {
      _role = role;
      _safe(() => _service.setUserProperty('role', role));
    }
    if (language != null && language != _lang) {
      _lang = language;
      _safe(() => _service.setUserProperty('language', language));
    }
  }

  /// A handled error: always an `app_error` event; sent to Crashlytics as a
  /// non-fatal only when [report] is true (bugs, not user conditions like
  /// "no network"). Repeats of the same error within 30 s are dropped.
  static void error(
    Object error, {
    StackTrace? stack,
    String? where,
    String? kind,
    String? code,
    bool report = false,
  }) {
    final key = '${where ?? ''}|${kind ?? ''}|${code ?? ''}';
    final now = DateTime.now();
    final seen = _errorSeen[key];
    if (seen != null && now.difference(seen).inSeconds < 30) return;
    _errorSeen[key] = now;
    event(AnalyticsEvents.appError, {
      'kind': kind,
      'where': where,
      'code': code,
    });
    if (report) {
      _safe(
        () => _service.recordError(error, stack, reason: where, fatal: false),
      );
    }
  }

  /// Uncaught exception (FlutterError.onError / PlatformDispatcher.onError).
  static void fatal(Object error, StackTrace? stack) =>
      _safe(() => _service.recordError(error, stack, fatal: true));

  static Map<String, Object>? _clean(Map<String, Object?>? params) {
    if (params == null) return null;
    final out = <String, Object>{};
    params.forEach((k, v) {
      if (v == null) return;
      if (v is num) {
        out[k] = v;
      } else if (v is bool) {
        out[k] = v ? 'true' : 'false';
      } else {
        final s = v.toString();
        out[k] = s.length > 100 ? s.substring(0, 100) : s;
      }
    });
    return out.isEmpty ? null : out;
  }

  static void _safe(Future<void> Function() call) {
    try {
      unawaited(call().catchError((_) {}));
    } catch (_) {}
  }
}
