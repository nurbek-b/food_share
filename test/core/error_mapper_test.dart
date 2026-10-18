import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/errors/error_mapper.dart';
import 'package:food_share/core/errors/exceptions.dart';

FirebaseException fb(String code, [String message = '']) =>
    FirebaseException(plugin: 'cloud_firestore', code: code, message: message);

void main() {
  setUp(() => ErrorMapper.localeOverride = const Locale('ru'));

  group('kindOf', () {
    test('index still building -> indexBuilding', () {
      expect(
        ErrorMapper.kindOf(
          fb('failed-precondition', 'The query requires an index.'),
        ),
        ErrorKind.indexBuilding,
      );
    });
    test('firestore codes', () {
      expect(ErrorMapper.kindOf(fb('permission-denied')), ErrorKind.permission);
      expect(
        ErrorMapper.kindOf(fb('unauthenticated')),
        ErrorKind.sessionExpired,
      );
      expect(ErrorMapper.kindOf(fb('unavailable')), ErrorKind.network);
      expect(ErrorMapper.kindOf(fb('deadline-exceeded')), ErrorKind.timeout);
      expect(ErrorMapper.kindOf(fb('not-found')), ErrorKind.notFound);
      expect(
        ErrorMapper.kindOf(fb('resource-exhausted')),
        ErrorKind.tooManyRequests,
      );
      expect(ErrorMapper.kindOf(fb('weird')), ErrorKind.server);
    });
    test('dart errors', () {
      expect(ErrorMapper.kindOf(const SocketException('x')), ErrorKind.network);
      expect(ErrorMapper.kindOf(TimeoutException('x')), ErrorKind.timeout);
      expect(ErrorMapper.kindOf(StateError('x')), ErrorKind.unknown);
    });
    test('app exceptions', () {
      expect(
        ErrorMapper.kindOf(const InsufficientStockException()),
        ErrorKind.outOfStock,
      );
      expect(
        ErrorMapper.kindOf(
          const LocationException('Location services are disabled.'),
        ),
        ErrorKind.locationDisabled,
      );
      expect(
        ErrorMapper.kindOf(
          const LocationException('Location permission denied.'),
        ),
        ErrorKind.locationDenied,
      );
      expect(
        ErrorMapper.kindOf(
          const AuthException('x', 'invalid-verification-code'),
        ),
        ErrorKind.invalidCode,
      );
    });
  });

  group('messages', () {
    test('never leak technical text, ru and ky', () {
      final e = fb(
        'failed-precondition',
        'The query requires an index. That index is currently building',
      );
      for (final l in ['ru', 'ky']) {
        ErrorMapper.localeOverride = Locale(l);
        final m = ErrorMapper.userMessage(e);
        expect(m.contains('index'), isFalse);
        expect(m.contains('cloud_firestore'), isFalse);
        expect(m, isNotEmpty);
      }
    });
    test('every kind has text in both languages', () {
      for (final k in ErrorKind.values) {
        expect(ErrorMapper.messageFor(k, const Locale('ru')), isNotEmpty);
        expect(ErrorMapper.messageFor(k, const Locale('ky')), isNotEmpty);
      }
    });
  });
}
