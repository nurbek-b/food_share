import 'package:flutter/material.dart';

/// Semantic colours that have no Material [ColorScheme] slot (soft status
/// fills, glass tint…) and therefore differ between light and dark.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color accentSoft;
  final Color successSoft;
  final Color errorSoft;
  final Color infoSoft;
  final Color successText;
  final Color errorText;
  final Color infoText;

  /// Brand colour usable as text/icon on [ColorScheme.primaryContainer].
  final Color brandText;
  final Color textDisabled;
  final Color cancelledBg;
  final Color cancelledFg;

  /// Foreground for text on [accentSoft].
  final Color onAccentSoft;

  /// Glass: base tint, hairline edge colour and shadow strength.
  final Color glassTint;
  final Color glassEdge;
  final double glassShadow;

  const AppPalette({
    required this.accentSoft,
    required this.successSoft,
    required this.errorSoft,
    required this.infoSoft,
    required this.successText,
    required this.errorText,
    required this.infoText,
    required this.brandText,
    required this.textDisabled,
    required this.cancelledBg,
    required this.cancelledFg,
    required this.onAccentSoft,
    required this.glassTint,
    required this.glassEdge,
    required this.glassShadow,
  });

  static const light = AppPalette(
    accentSoft: Color(0xFFFFF1D6),
    successSoft: Color(0xFFD1FAE5),
    errorSoft: Color(0xFFFEE2E2),
    infoSoft: Color(0xFFE4EEF9),
    successText: Color(0xFF047857),
    errorText: Color(0xFFB91C1C),
    infoText: Color(0xFF1F4F86),
    brandText: Color(0xFFC8431F),
    textDisabled: Color(0xFF9CA3AF),
    cancelledBg: Color(0xFFE5E7EB),
    cancelledFg: Color(0xFF374151),
    onAccentSoft: Color(0xFF1F2937),
    glassTint: Colors.white,
    glassEdge: Color(0x8CFFFFFF),
    glassShadow: 0.10,
  );

  static const dark = AppPalette(
    accentSoft: Color(0xFF3A2C12),
    successSoft: Color(0xFF12301F),
    errorSoft: Color(0xFF3A1717),
    infoSoft: Color(0xFF14283D),
    successText: Color(0xFF5FD3A0),
    errorText: Color(0xFFFF9A9A),
    infoText: Color(0xFF8DBBF0),
    brandText: Color(0xFFF29B7C),
    textDisabled: Color(0xFF7C716B),
    cancelledBg: Color(0xFF2F2A27),
    cancelledFg: Color(0xFFC9BDB5),
    onAccentSoft: Color(0xFFF3ECE7),
    glassTint: Color(0xFF2B2522),
    glassEdge: Color(0x24FFFFFF),
    glassShadow: 0.35,
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
