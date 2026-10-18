part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Fired once at app start, and internally whenever Firebase's auth state
/// stream emits — keeps the BLoC in sync across app restarts and sign-outs
/// from other devices.
class AuthUserChanged extends AuthEvent {
  final UserEntity? user;
  const AuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthPhoneNumberSubmitted extends AuthEvent {
  final String phoneNumber;
  const AuthPhoneNumberSubmitted(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class AuthOtpSubmitted extends AuthEvent {
  final String smsCode;
  const AuthOtpSubmitted(this.smsCode);

  @override
  List<Object?> get props => [smsCode];
}

/// Fired when the user leaves the OTP screen (back / "change number") so the
/// next successful `sendPhoneOtp` can navigate to it again.
class AuthOtpFlowReset extends AuthEvent {
  const AuthOtpFlowReset();
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthSellerModeToggled extends AuthEvent {
  final bool isSellerMode;
  const AuthSellerModeToggled(this.isSellerMode);

  @override
  List<Object?> get props => [isSellerMode];
}

/// Fired after a profile edit (contact info or kitchen photos) so the rest
/// of the app picks up the change immediately — the auth-state stream only
/// re-fires on sign-in/out, not on Firestore doc writes, so this re-fetch
/// is the only way to refresh [AuthState.user] after `updateProfile`.
class AuthUserRefreshed extends AuthEvent {
  const AuthUserRefreshed();
}
