import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/analytics_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SendPhoneOtp sendPhoneOtp;
  final VerifyOtp verifyOtp;
  final SignOut signOut;
  final GetCurrentUser getCurrentUser;
  final ToggleSellerMode toggleSellerMode;
  final Stream<UserEntity?> authStateChanges;

  StreamSubscription<UserEntity?>? _authSub;

  AuthBloc({
    required this.sendPhoneOtp,
    required this.verifyOtp,
    required this.signOut,
    required this.getCurrentUser,
    required this.toggleSellerMode,
    required this.authStateChanges,
  }) : super(const AuthState.initial()) {
    on<AuthUserChanged>(_onUserChanged);
    on<AuthPhoneNumberSubmitted>(_onPhoneSubmitted, transformer: droppable());
    on<AuthOtpSubmitted>(_onOtpSubmitted, transformer: droppable());
    on<AuthOtpFlowReset>(
      (event, emit) => emit(
        state.copyWith(otpSent: false, verificationId: null, clearError: true),
      ),
    );
    on<AuthSignOutRequested>(_onSignOut, transformer: droppable());
    on<AuthSellerModeToggled>(_onSellerModeToggled);
    on<AuthUserRefreshed>(_onUserRefreshed, transformer: droppable());
    on<_InternalOtpSent>((event, emit) {
      Analytics.event(AnalyticsEvents.otpSent);
      emit(state.copyWith(otpSent: true, verificationId: event.verificationId));
    });

    _authSub = authStateChanges.listen((user) => add(AuthUserChanged(user)));
  }

  bool _signingOut = false;

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    final expired =
        event.user == null &&
        state.status == AuthStatus.authenticated &&
        !_signingOut;
    emit(
      state.copyWith(
        sessionExpired: expired ? true : (event.user != null ? false : null),
        status: event.user != null
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated,
        user: event.user,
      ),
    );
  }

  Future<void> _onPhoneSubmitted(
    AuthPhoneNumberSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isSubmittingPhone: true, clearError: true));
    Analytics.event(AnalyticsEvents.otpRequested);
    final result = await sendPhoneOtp(
      phoneNumber: event.phoneNumber,
      onCodeSent: (verificationId) => add(_InternalOtpSent(verificationId)),
    );
    result.fold(
      (f) => Analytics.event(AnalyticsEvents.otpRequestFailed, {
        'kind': f.kind.name,
      }),
      (_) {},
    );
    result.fold(
      (failure) => emit(
        state.copyWith(isSubmittingPhone: false, errorMessage: failure.message),
      ),
      (_) => emit(state.copyWith(isSubmittingPhone: false)),
    );
  }

  Future<void> _onOtpSubmitted(
    AuthOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    if (state.verificationId == null) return;
    emit(state.copyWith(isVerifyingOtp: true, clearError: true));
    final result = await verifyOtp(
      verificationId: state.verificationId!,
      smsCode: event.smsCode,
    );
    result.fold(
      (f) => Analytics.event(AnalyticsEvents.otpFailed, {'kind': f.kind.name}),
      (_) => Analytics.event(AnalyticsEvents.loginSuccess),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(isVerifyingOtp: false, errorMessage: failure.message),
      ),
      (user) => emit(
        state.copyWith(
          isVerifyingOtp: false,
          status: AuthStatus.authenticated,
          user: user,
        ),
      ),
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    _signingOut = true;
    Analytics.event(AnalyticsEvents.logout);
    await signOut();
    _signingOut = false;
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onSellerModeToggled(
    AuthSellerModeToggled event,
    Emitter<AuthState> emit,
  ) async {
    final user = state.user;
    if (user == null) return;
    Analytics.event(AnalyticsEvents.sellerModeChanged, {
      'role': event.isSellerMode ? 'seller' : 'buyer',
    });
    // Optimistic update — the backend write happens in the background.
    emit(
      state.copyWith(user: _copyUserWithSellerMode(user, event.isSellerMode)),
    );
    await toggleSellerMode(userId: user.id, isSellerMode: event.isSellerMode);
  }

  Future<void> _onUserRefreshed(
    AuthUserRefreshed event,
    Emitter<AuthState> emit,
  ) async {
    final result = await getCurrentUser();
    result.fold(
      (_) {}, // Non-fatal — the previously-loaded user just stays stale.
      (user) {
        if (user != null) emit(state.copyWith(user: user));
      },
    );
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}

/// Internal event used to bridge the phone-auth SDK callback (which fires
/// outside the normal event flow) back into the BLoC's event stream.
class _InternalOtpSent extends AuthEvent {
  final String verificationId;
  const _InternalOtpSent(this.verificationId);

  @override
  List<Object?> get props => [verificationId];
}

/// Small helper to flip `isSellerMode` on an otherwise-immutable UserEntity
/// without each feature needing a full UserModel dependency here.
UserEntity _copyUserWithSellerMode(UserEntity user, bool isSellerMode) {
  return UserEntity(
    id: user.id,
    name: user.name,
    email: user.email,
    phoneNumber: user.phoneNumber,
    photoUrl: user.photoUrl,
    isSellerMode: isSellerMode,
    buildingId: user.buildingId,
    address: user.address,
    latitude: user.latitude,
    longitude: user.longitude,
    bio: user.bio,
    kitchenPhotoUrls: user.kitchenPhotoUrls,
    createdAt: user.createdAt,
  );
}
