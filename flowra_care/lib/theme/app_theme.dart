import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand & Surfaces
  static const Color deepForest = Color(0xFF183D2B);
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color darkText = Color(0xFF163A28);
  static const Color mutedText = Color(0xFF5F6F65);
  static const Color background = Color(0xFFF7FAF8);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE5ECE7);
  static const Color softMint = Color(0xFFD9F2DE);
  static const Color splashMint = Color(0xFFDDF2DF);

  // Camera
  static const Color cameraBg = Color(0xFF111C15);
  static const Color cameraFrameBg = Color(0xFF243629);
  static const Color cameraHintBg = Color(0xFF1C3D2A);

  // Semantic / Status
  static const Color warningBg = Color(0xFFFDF1C7);
  static const Color warningText = Color(0xFF7A5311);
  static const Color moderateBg = Color(0xFFFCEFC7);
  static const Color moderateText = Color(0xFF8A5E14);
  static const Color severeBg = Color(0xFFFCE2E2);
  static const Color severeText = Color(0xFF9E2A2B);
  static const Color mildBg = Color(0xFFE2F4E5);
  static const Color mildText = Color(0xFF226626);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        primary: AppColors.primaryGreen,
        surface: AppColors.surfaceWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceWhite,
          foregroundColor: AppColors.darkText,
          minimumSize: const Size(double.infinity, 56),
          side: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }
}
