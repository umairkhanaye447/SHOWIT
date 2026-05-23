import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_textstyles.dart';

class AppTheme {

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    dividerColor: Colors.grey.shade100,

    scaffoldBackgroundColor: AppColors.lightBackground,

    colorScheme:  ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.lightSurface,
      error: AppColors.error,

    ),

    textTheme: AppTextTheme.textTheme,

    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.lightTextPrimary,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    dividerColor: Colors.grey.shade100,
    scaffoldBackgroundColor: AppColors.darkBackground,

    colorScheme: ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.darkSurface,
      error: AppColors.error,
    ),

    textTheme: AppTextTheme.textTheme,

    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.darkTextPrimary,
    ),
  );
}
