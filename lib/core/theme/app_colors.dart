import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFF45B8C); // Pink accent
  static const Color primaryLight = Color(0xFFFFEEF3);
  static const Color background = Color(0xFFFAFAFA); // Soft white background
  static const Color cardBg = Color(0xFFFFFFFF);
  
  static const Color textDark = Color(0xFF1C1C1E); // iOS System Dark Gray/Black
  static const Color textMedium = Color(0xFF636366);
  static const Color textLight = Color(0xFF8E8E93);
  static const Color textOnPrimary = Colors.white;

  static const Color border = Color(0xFFE5E5EA);
  static const Color borderLight = Color(0xFFF2F2F7);

  static const Color shadow = Color(0x0A000000); // 4% opacity shadow
  static const Color shadowStrong = Color(0x14000000); // 8% opacity shadow

  // Glassmorphism overlays
  static const Color glassWhite = Color(0xB2FFFFFF); // 70% white
  static const Color glassDark = Color(0x33000000); // 20% black
  static const Color onlineDot = Color(0xFF34C759); // iOS System Green
}
