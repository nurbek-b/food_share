import 'package:flutter/material.dart';

/// Koshuna design tokens (light theme only). Source of truth: the design
/// canvas "Koshuna" → DS boards. Keep names stable; screens reference them.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFC8431F); // terracotta
  static const Color primaryPressed = Color(0xFFA8341A);
  static const Color secondary = Color(0xFFB45309); // baked amber-brown
  static const Color brandSoft = Color(0xFFFBE6DD);
  static const Color accent = Color(0xFFF59E0B); // amber CTA (dark text only)
  static const Color accentSoft = Color(0xFFFFF1D6);

  // Surfaces
  static const Color backgroundLight = Color(0xFFF9F9F8);
  static const Color surfaceLight = Color(0xFFF4F3EF);
  static const Color white = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF5B6472);
  static const Color textDisabled = Color(0xFF9CA3AF);
  static const Color textOnDark = Color(0xFFF9F9F8);

  // Lines
  static const Color border = Color(0xFFE5E3DC); // cards, dividers
  static const Color borderStrong = Color(0xFF7B8494); // inputs

  // Status (never convey status by colour alone: pair with icon + text)
  static const Color success = Color(0xFF10B981);
  static const Color successText = Color(0xFF047857);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color error = Color(0xFFEF4444);
  static const Color errorText = Color(0xFFB91C1C);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color destructive = Color(0xFFDC2626);
  static const Color info = Color(0xFF2F6DB5);
  static const Color infoText = Color(0xFF1F4F86);
  static const Color infoSoft = Color(0xFFE4EEF9);
  static const Color warning = Color(0xFFF59E0B);

  // Freshness badge colors
  static const Color justCooked = success;
  static const Color hot = accent;
  static const Color freshToday = secondary;
  static const Color aging = warning;
  static const Color soldOut = Color(0xFF6B7280);
}

/// Radii from the design system.
class AppRadius {
  AppRadius._();
  static const double xs = 8;
  static const double sm = 16; // inputs, small buttons
  static const double md = 18; // buttons
  static const double lg = 24; // cards
  static const double xl = 28; // sheets
}
