part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final bool isSubmittingPhone;
  final bool otpSent;
  final String? verificationId;
  final bool isVerifyingOtp;
  final String? errorMessage;

  /// Signed out by the server/token expiry rather than by the user.
  final bool sessionExpired;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSubmittingPhone = false,
    this.otpSent = false,
    this.verificationId,
    this.isVerifyingOtp = false,
    this.errorMessage,
    this.sessionExpired = false,
  });

  const AuthState.initial() : this();

  bool get isSellerMode => user?.isSellerMode ?? false;

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    bool? isSubmittingPhone,
    bool? otpSent,
    String? verificationId,
    bool? isVerifyingOtp,
    String? errorMessage,
    bool? sessionExpired,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isSubmittingPhone: isSubmittingPhone ?? this.isSubmittingPhone,
      otpSent: otpSent ?? this.otpSent,
      verificationId: verificationId ?? this.verificationId,
      isVerifyingOtp: isVerifyingOtp ?? this.isVerifyingOtp,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      sessionExpired: sessionExpired ?? this.sessionExpired,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    isSubmittingPhone,
    otpSent,
    verificationId,
    isVerifyingOtp,
    errorMessage,
    sessionExpired,
  ];
}
