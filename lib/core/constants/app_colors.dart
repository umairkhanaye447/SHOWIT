import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const Color primary = Color(0xFFE81D82);
  static const Color secondary = Color(0xFF3B82F6);

  // Light Mode Base
  static const Color lightBackground = Color(0xFFFFFFFF);
  static  Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFE5E7EB);

  // Dark Mode Base
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkTextPrimary = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkBorder = Color(0xFF334155);

  // Status
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);

  // Component Specific (optional – for chat / badge etc)
  static const Color chatSenderLight = Color(0xFFE81D82);
  static const Color chatReceiverLight = Color(0xFFF3F4F6);

  static const Color chatSenderDark = Color(0xFFE81D82);
  static const Color chatReceiverDark = Color(0xFF334155);
}
