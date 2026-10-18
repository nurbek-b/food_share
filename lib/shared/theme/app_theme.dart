import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';
import 'theme_context.dart';

/// Material 3 light and dark themes built from the Koshuna design tokens.
/// Colours that differ per mode live in [ColorScheme] and [AppPalette].
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(_lightScheme, AppPalette.light);

  static ThemeData get dark => _build(_darkScheme, AppPalette.dark);

  static ColorScheme get _darkScheme =>
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xFFEE7C55),
        onPrimary: const Color(0xFF2A0E04),
        primaryContainer: const Color(0xFF3A1F16),
        onPrimaryContainer: const Color(0xFFFFD9CC),
        secondary: const Color(0xFFE08A3C),
        onSecondary: const Color(0xFF2A1503),
        tertiary: AppColors.accent,
        onTertiary: const Color(0xFF1F1A17),
        surface: const Color(0xFF141110),
        surfaceContainerLowest: const Color(0xFF1E1A18),
        surfaceContainerLow: const Color(0xFF1B1715),
        surfaceContainer: const Color(0xFF221D1A),
        surfaceContainerHigh: const Color(0xFF2A2420),
        surfaceContainerHighest: const Color(0xFF332C28),
        onSurface: const Color(0xFFF3ECE7),
        onSurfaceVariant: const Color(0xFFB8ACA5),
        outline: const Color(0xFF7D716A),
        outlineVariant: const Color(0xFF3A322D),
        error: const Color(0xFFF26B6B),
        onError: const Color(0xFF2A0A0A),
        inverseSurface: const Color(0xFFEDE5DF),
        onInverseSurface: const Color(0xFF1F1A17),
      );

  static ColorScheme get _lightScheme =>
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.brandSoft,
        onPrimaryContainer: AppColors.primary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.white,
        tertiary: AppColors.accent,
        onTertiary: AppColors.textPrimary,
        surface: AppColors.backgroundLight,
        surfaceContainerHighest: AppColors.surfaceLight,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.borderStrong,
        outlineVariant: AppColors.border,
        error: AppColors.destructive,
        onError: AppColors.white,
        surfaceContainerLowest: AppColors.white,
        inverseSurface: AppColors.textPrimary,
        onInverseSurface: AppColors.textOnDark,
      );

  static ThemeData _build(ColorScheme scheme, AppPalette palette) {
    final dark = scheme.brightness == Brightness.dark;
    final card = scheme.surfaceContainerLowest;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      extensions: [palette],
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: AppTextStyles.textTheme().apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      // Primary action: forest-green, 52 px tall, radius 16.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          // Glassy green: translucent fill + bright edge + soft green glow.
          backgroundColor: AppColors.primary.withValues(alpha: 0.88),
          foregroundColor: AppColors.white,
          disabledBackgroundColor: dark
              ? const Color(0x33FFFFFF)
              : const Color(0x99E5E7EB),
          disabledForegroundColor: dark
              ? const Color(0x80FFFFFF)
              : const Color(0xFF6B7280),
          minimumSize: const Size.fromHeight(46),
          elevation: 0,
          shadowColor: AppColors.primary.withValues(alpha: 0.35),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextStyles.textTheme().labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          backgroundColor: palette.glassTint.withValues(
            alpha: dark ? 0.35 : 0.6,
          ),
          minimumSize: const Size.fromHeight(46),
          side: BorderSide(
            color: scheme.primary.withValues(alpha: 0.45),
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextStyles.textTheme().labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          textStyle: AppTextStyles.textTheme().labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: border(scheme.outline, 1.5),
        enabledBorder: border(scheme.outline, 1.5),
        focusedBorder: border(scheme.primary, 2),
        errorBorder: border(scheme.error, 2),
        focusedErrorBorder: border(scheme.error, 2),
        errorStyle: TextStyle(
          color: palette.errorText,
          fontSize: 14,
          height: 1.3,
        ),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.glassTint.withValues(alpha: dark ? 0.5 : 0.7),
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: palette.glassEdge),
        labelStyle: AppTextStyles.textTheme().labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
      ),
      popupMenuTheme: PopupMenuThemeData(color: scheme.surfaceContainerHigh),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
    );
  }
}
