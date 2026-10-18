import 'package:flutter/material.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Rubik';

  /// Rubik ships as one variable font (wght 300-900), so the weight is also
  /// passed as a font variation to make sure every weight renders.
  static TextStyle _t(double size, FontWeight weight, {double? height}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
    );
  }

  /// Body text is never below 16 px (design rule), titles scale from there.
  static TextTheme textTheme() {
    return TextTheme(
      headlineMedium: _t(26, FontWeight.w600, height: 1.2),
      headlineSmall: _t(24, FontWeight.w600, height: 1.2),
      titleLarge: _t(20, FontWeight.w600, height: 1.25),
      titleMedium: _t(18, FontWeight.w600, height: 1.3),
      titleSmall: _t(16, FontWeight.w600, height: 1.3),
      bodyLarge: _t(17, FontWeight.w400, height: 1.5),
      bodyMedium: _t(16, FontWeight.w400, height: 1.5),
      bodySmall: _t(14, FontWeight.w400, height: 1.4),
      labelLarge: _t(16, FontWeight.w600),
      labelMedium: _t(14, FontWeight.w500),
      labelSmall: _t(13, FontWeight.w500),
    );
  }
}
