import 'package:flutter/material.dart';

class AppColors {
  // Brand colors inspired by the camel market logo.
  static const Color primary = Color(0xFFB89C74);
  static const Color secondary = Color(0xFF3A2F23);
  static const Color sand = Color(0xFFDCC9AA);
  static const Color ivory = Color(0xFFFAF7F2);
  static const Color dark = Color(0xFF0E0E0E);

  // Base Colors
  static const Color white = ivory;
  static const Color black = dark;

  // Background Colors
  static const Color border = Color(0xFFDCC9AA);
  // Text Colors
  static const Color textPrimary = Color(0xFF3A2F23);
  static const Color textSecondary = Color(0xFF8F7D65);

  // Status Colors
  static const Color success = Color(0xFF256428); // Green
  static const Color error = Color(0xFFE7000B); // Red
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF2196F3);

  // Disable instantiation
  AppColors._();
}
