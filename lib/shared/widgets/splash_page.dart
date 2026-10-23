import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'koshuna_logo.dart';

/// Shown only while [AuthBloc]'s status is still [AuthStatus.unknown] — the
/// brief window at app start where Firebase Auth's persisted session is
/// being restored and (if signed in) the user's Firestore doc is being
/// fetched. Without this, the router's redirect would treat "unknown" as
/// "unauthenticated" and flash the login screen before snapping to the
/// feed a moment later for already-signed-in users.
///
/// The steam above the ladle loops while the screen is visible. It stays
/// still when the system asks to reduce motion.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _steam = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.of(context).disableAnimations;
    if (_reduceMotion) {
      _steam.stop();
    } else if (!_steam.isAnimating) {
      _steam.repeat();
    }
  }

  @override
  void dispose() {
    _steam.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The native launch screen (iOS LaunchScreen.storyboard) shows only the
    // 120 pt mark, dead centre. Keep the mark in exactly that spot so the
    // hand-off to Flutter is invisible, and fade the wordmark in *below* it
    // instead of stacking both in a Column (which would push the mark up).
    const markSize = 120.0;
    const wordSize = markSize * 0.305;
    return Scaffold(
      backgroundColor: AppColors.primary,
      // Center: a bare Stack shrinks to its largest child and sticks to the
      // top-left corner. The wordmark is moved with Transform (no layout
      // effect), so the mark stays exactly at the screen centre.
      body: Center(
        child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          KoshunaMark(
            size: markSize,
            color: AppColors.backgroundLight,
            cutColor: AppColors.primary,
            steam: _reduceMotion ? null : _steam,
          ),
          Transform.translate(
            offset: const Offset(0, markSize / 2 + wordSize / 2 + 4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: _reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (context, v, child) => Opacity(opacity: v, child: child),
              child: const Text(
                'koshuna',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: wordSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.02 * wordSize,
                  height: 1,
                  color: AppColors.backgroundLight,
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
