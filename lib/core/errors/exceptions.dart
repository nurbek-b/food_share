/// Raw exceptions thrown by data sources (Firebase SDKs, HTTP, cache).
/// Repository implementations catch these and translate them into
/// [Failure]s for the domain layer.
///
/// Every exception here overrides [toString] to return [message]. Without
/// that override, `e.toString()` falls back to Dart's default
/// `Object.toString()` — "Instance of 'ServerException'" — which is exactly
/// what a repository's catch-all `UnknownFailure(e.toString())` branch will
/// surface to the UI if it doesn't also explicitly check `e is
/// ServerException` first. This override makes that failure mode harmless
/// even when a call site forgets the explicit check.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error']);
  @override
  String toString() => message;
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache error']);
  @override
  String toString() => message;
}

class AuthException implements Exception {
  final String message;

  /// FirebaseAuthException.code, when known (e.g. invalid-verification-code).
  final String? code;
  const AuthException([this.message = 'Auth error', this.code]);
  @override
  String toString() => message;
}

class InsufficientStockException implements Exception {
  final String message;
  const InsufficientStockException([this.message = 'Insufficient stock']);
  @override
  String toString() => message;
}

class ReservationExpiredException implements Exception {
  final String message;
  const ReservationExpiredException([this.message = 'Reservation expired']);
  @override
  String toString() => message;
}

class LocationException implements Exception {
  final String message;
  const LocationException([this.message = 'Location unavailable']);
  @override
  String toString() => message;
}
