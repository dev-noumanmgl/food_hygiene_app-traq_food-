import 'package:flutter/material.dart';

/// Premium Traq Food palette — deep ink teal + brass, clean neutrals.
class AppColors {
  // Brand
  static const Color primary = Color(0xFF163A34);
  static const Color primaryDark = Color(0xFF0C2420);
  static const Color primaryLight = Color(0xFF2F5F56);
  static const Color accent = Color(0xFFB8956C);
  static const Color accentSoft = Color(0xFFF4EEE4);

  // Surfaces
  static const Color background = Color(0xFFF4F3F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEEEEEA);
  static const Color cardBorder = Color(0xFFDEDCD6);
  static const Color glassFill = Color(0xF2FFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF121816);
  static const Color textSecondary = Color(0xFF5C6360);
  static const Color textTertiary = Color(0xFF9A9F9B);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF1F7A4D);
  static const Color successSoft = Color(0xFFE6F5ED);
  static const Color error = Color(0xFFB42318);
  static const Color errorSoft = Color(0xFFFEECEC);
  static const Color warning = Color(0xFFB54708);
  static const Color warningSoft = Color(0xFFFEF4E6);
  static const Color info = Color(0xFF175CD3);
  static const Color infoSoft = Color(0xFFEFF4FF);

  // Gradients (restrained)
  static const Color gradientStart = Color(0xFF163A34);
  static const Color gradientEnd = Color(0xFF2F5F56);

  // Legacy aliases → new palette
  static const Color primaryBlue = primary;
  static const Color backgroundGrey = background;
  static const Color textDark = textPrimary;
  static const Color textMediumGrey = textSecondary;
  static const Color textLightGrey = textTertiary;
  static const Color textWhite = textOnPrimary;
  static const Color borderGrey = cardBorder;
  static const Color cardWhite = surface;
  static const Color fieldBackground = surfaceMuted;
  static const Color successColor = success;
  static const Color errorColor = error;
  static const Color warningColor = warning;
  static const Color shadowColor = Color(0x14000000);
  static const Color darkGrey = textPrimary;
  static const Color mediumGrey = textSecondary;
  static const Color lightGrey = textTertiary;
}
