import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// Builds the light and dark themes from the shared Wiremit design tokens.
class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final textColor = isDark ? WmTokens.darkText : WmTokens.lightText;
    final secondaryColor = isDark ? WmTokens.darkSecondary : WmTokens.lightSecondary;
    final surfaceColor = isDark ? WmTokens.darkSurface : WmTokens.lightSurface;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: WmTokens.brand,
      brightness: brightness,
    ).copyWith(
      primary: WmTokens.brand,
      onPrimary: Colors.white,
      secondary: WmTokens.lime,
      surface: surfaceColor,
      onSurface: textColor,
      onSurfaceVariant: secondaryColor,
      outline: isDark ? WmTokens.darkBorder : WmTokens.lightBorder,
      error: WmTokens.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark ? WmTokens.darkBackground : WmTokens.lightBackground,
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(WmTokens.radius)),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: isDark ? WmTokens.darkBackground : WmTokens.lightBackground,
        foregroundColor: textColor,
      ),
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WmTokens.inputRadius),
        ),
      ),
    );
  }
}
