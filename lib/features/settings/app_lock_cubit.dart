import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLockState extends Equatable {
  /// The device has Face ID / fingerprint enrolled (so the option is shown).
  final bool available;

  /// The user turned the lock on in Settings.
  final bool enabled;

  /// The lock screen is currently covering the app.
  final bool locked;

  const AppLockState({
    this.available = false,
    this.enabled = false,
    this.locked = false,
  });

  AppLockState copyWith({bool? available, bool? enabled, bool? locked}) =>
      AppLockState(
        available: available ?? this.available,
        enabled: enabled ?? this.enabled,
        locked: locked ?? this.locked,
      );

  @override
  List<Object?> get props => [available, enabled, locked];
}

/// Optional biometric (Face ID / fingerprint) lock. Locks on cold start and
/// when the app comes back after [lockAfter] in the background. Falls back
/// to the device passcode, so the user can never be locked out.
class AppLockCubit extends Cubit<AppLockState> {
  static const _key = 'app_lock_enabled';
  static const lockAfter = Duration(seconds: 30);

  final LocalAuthentication _auth;
  DateTime? _pausedAt;
  bool _authenticating = false;

  AppLockCubit({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication(),
      super(const AppLockState());

  Future<bool> _biometricsAvailable() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      final types = await _auth.getAvailableBiometrics();
      return types.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> load() async {
    final available = await _biometricsAvailable();
    var enabled = false;
    try {
      enabled = (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {}
    // Biometrics removed from the device since: drop the lock quietly.
    if (enabled && !available) enabled = false;
    emit(
      state.copyWith(
        available: available,
        enabled: enabled,
        locked: enabled, // cold start
      ),
    );
  }

  Future<bool> _prompt(String reason) async {
    _authenticating = true;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    } finally {
      _authenticating = false;
    }
  }

  /// Turning it on requires one successful check, so a broken setup can't
  /// lock the user out.
  Future<void> setEnabled(bool value, {required String reason}) async {
    if (value) {
      if (!await _prompt(reason)) return;
    }
    emit(state.copyWith(enabled: value, locked: false));
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, value);
    } catch (_) {}
  }

  Future<void> unlock(String reason) async {
    if (!state.locked || _authenticating) return;
    if (await _prompt(reason)) emit(state.copyWith(locked: false));
  }

  void onPaused() {
    if (!_authenticating) _pausedAt = DateTime.now();
  }

  /// Returns true when the lock just engaged (the UI should prompt).
  bool onResumed() {
    final at = _pausedAt;
    _pausedAt = null;
    if (!state.enabled || _authenticating || at == null) return false;
    if (DateTime.now().difference(at) >= lockAfter) {
      emit(state.copyWith(locked: true));
      return true;
    }
    return false;
  }
}
