import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection_container.dart';
import '../../l10n/l10n.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/koshuna_logo.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'app_lock_cubit.dart';

/// Covers the whole app with a lock screen while [AppLockState.locked] and a
/// user is signed in; also feeds app-lifecycle events to the cubit.
class AppLockGate extends StatefulWidget {
  final Widget child;
  const AppLockGate({super.key, required this.child});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  final _cubit = sl<AppLockCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit.load().then((_) {
      if (mounted && _cubit.state.locked) _promptSoon();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) {
      _cubit.onPaused();
    } else if (s == AppLifecycleState.resumed) {
      if (_cubit.onResumed()) _promptSoon();
    }
  }

  void _promptSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _cubit.unlock(context.l10n.appLockReason);
    });
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = context.watch<AuthBloc>().state.user != null;
    return BlocBuilder<AppLockCubit, AppLockState>(
      bloc: _cubit,
      builder: (context, lock) => Stack(
        children: [
          widget.child,
          if (lock.locked && signedIn)
            Positioned.fill(
              child: _LockScreen(
                onUnlock: () => _cubit.unlock(context.l10n.appLockReason),
              ),
            ),
        ],
      ),
    );
  }
}

class _LockScreen extends StatelessWidget {
  final VoidCallback onUnlock;
  const _LockScreen({required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: AppColors.primary,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const KoshunaLogo.onBrand(markSize: 96),
              const SizedBox(height: 28),
              Text(
                l10n.appLockLocked,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onUnlock,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.fingerprint),
                label: Text(l10n.appLockUnlock),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
