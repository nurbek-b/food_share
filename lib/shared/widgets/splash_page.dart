import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'koshuna_logo.dart';

/// Shown only while [AuthBloc]'s status is still [AuthStatus.unknown] — the
/// brief window at app start where Firebase Auth's persisted session is
/// being restored and (if signed in) the user's Firestore doc is being
/// fetched. Without this, the router's redirect would treat "unknown" as
/// "unauthenticated" and flash the login screen before snapping to the
/// feed a moment later for already-signed-in users.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(child: KoshunaLogo.onBrand(markSize: 120)),
    );
  }
}
