import 'package:equatable/equatable.dart';

import 'error_mapper.dart';

/// Failures are the domain-layer representation of anything that can go
/// wrong. Data sources throw [Exception]s; repositories catch them and
/// return a [Failure] via `Either<Failure, T>` so the presentation layer
/// never deals with raw exceptions.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  /// Coarse category for the UI (icon, wording). Overridden by AppFailure.
  ErrorKind get kind => ErrorKind.unknown;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on the server.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local cache read/write failed.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed.']);
}

/// Thrown when a batch has fewer units left than the buyer requested.
class InsufficientStockFailure extends Failure {
  const InsufficientStockFailure([
    super.message = 'Not enough stock left for this batch.',
  ]);
}

/// Thrown when a reservation has expired (15-minute hold window passed).
class ReservationExpiredFailure extends Failure {
  const ReservationExpiredFailure([
    super.message = 'Your reservation has expired. Please reorder.',
  ]);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission required to continue.']);
}

class LocationFailure extends Failure {
  const LocationFailure([super.message = 'Unable to determine your location.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
