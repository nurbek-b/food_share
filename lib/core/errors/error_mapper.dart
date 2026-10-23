import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/app_localizations.dart';
import '../services/analytics_service.dart';
import '../utils/app_logger.dart';
import 'exceptions.dart';
import 'failures.dart';

/// What went wrong, in terms the UI can react to (icon, retry, wording).
enum ErrorKind {
  network,
  timeout,
  permission,
  sessionExpired,
  indexBuilding,
  notFound,
  tooManyRequests,
  locationDisabled,
  locationDenied,
  outOfStock,
  ownDish,
  reservationExpired,
  invalidCode,
  codeExpired,
  invalidPhone,
  auth,
  validation,
  server,
  unknown,
}

/// A [Failure] carrying a [kind] and an already-localized, user-safe
/// [message]. The technical details only go to [AppLogger].
class AppFailure extends Failure {
  @override
  final ErrorKind kind;
  const AppFailure(this.kind, super.message);

  @override
  List<Object?> get props => [kind, message];
}

/// Single place that turns *any* thrown object into a [Failure] whose
/// message is safe to show to a person (ru / ky). Never leaks SDK text such
/// as "[cloud_firestore/failed-precondition] The query requires an index".
class ErrorMapper {
  ErrorMapper._();

  /// Set by the language switcher; null = follow the phone (ru by default).
  static Locale? localeOverride;

  static Locale get _locale {
    final o = localeOverride;
    if (o != null) return o;
    final phone = PlatformDispatcher.instance.locale;
    return phone.languageCode == 'ky' ? const Locale('ky') : const Locale('ru');
  }

  /// Kinds that point at a bug or misconfiguration (sent to Crashlytics as
  /// non-fatal). The rest are normal user conditions: event only.
  static const _reportable = {
    ErrorKind.server,
    ErrorKind.unknown,
    ErrorKind.permission,
    ErrorKind.indexBuilding,
  };

  static Failure toFailure(Object error, [StackTrace? stack, String? where]) {
    AppLogger.error(where ?? 'ErrorMapper', error.toString());
    final kind = kindOf(error);
    Analytics.error(
      error,
      stack: stack,
      where: where,
      kind: kind.name,
      code: error is FirebaseException ? error.code : null,
      report: _reportable.contains(kind),
    );
    return AppFailure(kind, messageFor(kind));
  }

  /// Convenience for blocs/cubits that keep a plain string.
  static String userMessage(Object error, [StackTrace? stack, String? where]) =>
      toFailure(error, stack, where).message;

  static ErrorKind kindOf(Object e) {
    if (e is AppFailure) return e.kind;
    if (e is InsufficientStockException) return ErrorKind.outOfStock;
    if (e is ReservationExpiredException) return ErrorKind.reservationExpired;
    if (e is LocationException) {
      final m = e.message.toLowerCase();
      return m.contains('disabled')
          ? ErrorKind.locationDisabled
          : ErrorKind.locationDenied;
    }
    if (e is AuthException) return _authCode(e.code);
    if (e is SocketException) return ErrorKind.network;
    if (e is TimeoutException) return ErrorKind.timeout;
    if (e is FirebaseAuthException) return _authCode(e.code);
    if (e is FirebaseFunctionsException) {
      return _firebaseCode(e.code, e.message ?? '');
    }
    if (e is FirebaseException) return _firebaseCode(e.code, e.message ?? '');
    if (e is ServerException) return ErrorKind.server;
    return ErrorKind.unknown;
  }

  static ErrorKind _authCode(String? code) {
    switch (code) {
      case 'invalid-verification-code':
      case 'invalid-verification-id':
        return ErrorKind.invalidCode;
      case 'session-expired':
      case 'code-expired':
        return ErrorKind.codeExpired;
      case 'invalid-phone-number':
      case 'missing-phone-number':
        return ErrorKind.invalidPhone;
      case 'too-many-requests':
      case 'quota-exceeded':
        return ErrorKind.tooManyRequests;
      case 'network-request-failed':
        return ErrorKind.network;
      case null:
        return ErrorKind.auth;
      default:
        return ErrorKind.auth;
    }
  }

  static ErrorKind _firebaseCode(String code, String message) {
    switch (code) {
      case 'failed-precondition':
        final m = message.toLowerCase();
        if (m.contains('index')) return ErrorKind.indexBuilding;
        if (m.contains('own dish')) return ErrorKind.ownDish;
        if (m.contains('stock')) return ErrorKind.outOfStock;
        return ErrorKind.server;
      case 'permission-denied':
        return ErrorKind.permission;
      case 'unauthenticated':
        return ErrorKind.sessionExpired;
      case 'unavailable':
      case 'network-request-failed':
        return ErrorKind.network;
      case 'deadline-exceeded':
        return ErrorKind.timeout;
      case 'not-found':
        return ErrorKind.notFound;
      case 'resource-exhausted':
      case 'too-many-requests':
        return ErrorKind.tooManyRequests;
      case 'invalid-verification-code':
      case 'session-expired':
      case 'invalid-phone-number':
        return _authCode(code);
      default:
        return ErrorKind.server;
    }
  }

  static String messageFor(ErrorKind kind, [Locale? locale]) {
    final l = lookupAppLocalizations(locale ?? _locale);
    switch (kind) {
      case ErrorKind.network:
        return l.errNetwork;
      case ErrorKind.timeout:
        return l.errTimeout;
      case ErrorKind.permission:
        return l.errPermission;
      case ErrorKind.sessionExpired:
        return l.sessionExpired;
      case ErrorKind.indexBuilding:
        return l.errIndexBuilding;
      case ErrorKind.notFound:
        return l.errNotFound;
      case ErrorKind.tooManyRequests:
        return l.errTooMany;
      case ErrorKind.locationDisabled:
        return l.errLocationDisabled;
      case ErrorKind.locationDenied:
        return l.errLocationDenied;
      case ErrorKind.outOfStock:
        return l.errOutOfStock;
      case ErrorKind.ownDish:
        return l.errOwnDish;
      case ErrorKind.reservationExpired:
        return l.holdExpired;
      case ErrorKind.invalidCode:
        return l.errInvalidCode;
      case ErrorKind.codeExpired:
        return l.errCodeExpired;
      case ErrorKind.invalidPhone:
        return l.errInvalidPhone;
      case ErrorKind.auth:
        return l.errAuth;
      case ErrorKind.validation:
        return l.errFillRequired;
      case ErrorKind.server:
        return l.errServer;
      case ErrorKind.unknown:
        return l.errUnknown;
    }
  }
}
