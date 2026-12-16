import 'package:flutter/material.dart';

/// Shared visual values for the Wiremit app and its reusable UI widgets.
/// Update a token here to keep the whole interface visually consistent.
class WmTokens {
  WmTokens._();

  // Lime is the accent colour; the deeper green is used for readable actions.
  static const Color brand = Color(0xFF4D7C0F);
  static const Color brandPressed = Color(0xFF365314);
  static const Color lime = Color(0xFFA3E635);
  static const Color limeSoft = Color(0xFFF0FADF);

  // Light mode is intentionally crisp and predominantly white.
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF17221B);
  static const Color lightSecondary = Color(0xFF59665D);
  static const Color lightBorder = Color(0xFFE3E9DF);

  // Dark mode keeps the same green identity without using bright surfaces.
  static const Color darkBackground = Color(0xFF101713);
  static const Color darkSurface = Color(0xFF1B2620);
  static const Color darkText = Color(0xFFF2F7F3);
  static const Color darkSecondary = Color(0xFFB0BDB4);
  static const Color darkBorder = Color(0xFF34443A);

  static const Color success = Color(0xFF21834A);
  static const Color warning = Color(0xFF946200);
  static const Color error = Color(0xFFB3261E);

  static const double screenPadding = 20;
  static const double radius = 12;
  static const double inputRadius = 8;
  static const double buttonHeight = 52;
}
