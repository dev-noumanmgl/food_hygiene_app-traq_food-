import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  // static const Color primaryBlue = Color(0xFF2A58B1); // Used in app bar and buttons   d4432e
  static const Color primaryBlue = Color(0xFFd4432e);
  static const Color backgroundGrey = Color(0xFFF5F5F5); // Screen background
  
  // Text colors
  static const Color textDark = Color(0xFF333333); // Primary text color
  static const Color textMediumGrey = Color(0xFF666666); // Secondary text
  static const Color textLightGrey = Color(0xFF999999); // Disabled text
  static const Color textWhite = Colors.white; // Text on colored backgrounds
  
  // UI element colors
  static const Color borderGrey = Color(0xFFE0E0E0); // Borders and dividers
  static const Color cardWhite = Colors.white; // Card backgrounds
  static const Color fieldBackground = Color(0xFFF7F7F7); // Input fields
  
  // Status colors
  static const Color successColor = Color(0xFF4CAF50); // Green for compliant temps
  static const Color errorColor = Color(0xFFF44336); // Red for non-compliant temps
  static const Color warningColor = Color(0xFFFF9800); // Orange for warnings
  
  // Shadow colors
  static const Color shadowColor = Color(0x1A000000); // 10% opacity black
  
  // Gradient colors (if needed)
  static const Color gradientStart = Color.fromARGB(255, 227, 76, 53); // Top Blue
  static const Color gradientEnd = Color.fromARGB(255, 228, 115, 97);   // Bottom Light Blue
  
  // Additional shades for reference
  static const Color darkGrey = Color(0xFF424242);
  static const Color mediumGrey = Color(0xFF757575);
  static const Color lightGrey = Color(0xFFBDBDBD);
}