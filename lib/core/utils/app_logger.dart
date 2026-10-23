import 'package:flutter/foundation.dart';

/// Console-only logger — every call is a no-op outside debug builds
/// (`kDebugMode` gate), so there's no runtime cost or log noise in
/// production. Tags keep terminal output scannable while developing:
///
/// - [api] (`API→`) — every Firebase/Cloud Functions call (Firestore,
///   Storage, Auth, Functions), logged at the point the request is made.
/// - [apiResult] (`API←`) — the response for that call: a Firestore doc's
///   existence/id, a Storage download URL, a Cloud Function's returned
///   data, or a stream emission's summary.
/// - [page] (`PAGE`) — every route/page change, logged from the router's
///   redirect.
/// - [error] (`ERROR`) — caught exceptions surfaced to the user, including
///   failed API calls.
class AppLogger {
  AppLogger._();

  static void api(String label, [Map<String, dynamic>? data]) {
    _log('API→', label, data);
  }

  /// Logs the response side of an API call — pair every [api] call with one
  /// of these once the Future/Stream actually produces (or fails to
  /// produce) a value, so the console shows request/response together.
  static void apiResult(String label, [Object? result]) {
    if (!kDebugMode) return;
    debugPrint('[API←] ${_timestamp()} $label — ${_formatResult(result)}');
  }

  /// Analytics event / screen view (what `Analytics` sends), visible in the
  /// debug console even when nothing is uploaded.
  static void event(String name, [Map<String, Object?>? data]) {
    if (!kDebugMode) return;
    final suffix = (data == null || data.isEmpty)
        ? ''
        : ' ${data.entries.map((e) => '${e.key}=${e.value}').join(' ')}';
    debugPrint('[EVENT] ${_timestamp()} $name$suffix');
  }

  static void page(String location) {
    _log('PAGE', location);
  }

  static void error(String label, Object error, [StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    debugPrint('[ERROR] ${_timestamp()} $label — $error');
    if (stackTrace != null) debugPrint(stackTrace.toString());
  }

  static void _log(String tag, String label, [Map<String, dynamic>? data]) {
    if (!kDebugMode) return;
    final suffix = (data == null || data.isEmpty)
        ? ''
        : ' ${_formatData(data)}';
    debugPrint('[$tag] ${_timestamp()} $label$suffix');
  }

  static String _formatData(Map<String, dynamic> data) {
    return data.entries.map((e) => '${e.key}=${e.value}').join(' ');
  }

  /// Keeps response logs short even for full Firestore documents or
  /// Cloud Function payloads — long strings/maps/lists are truncated
  /// rather than dumped in full.
  static String _formatResult(Object? result) {
    if (result == null) return 'null';
    final str = result.toString();
    return str.length > 300 ? '${str.substring(0, 300)}…' : str;
  }

  static String _timestamp() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
  }
}
