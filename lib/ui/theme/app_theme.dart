import 'package:flutter/material.dart';

// The names are from the first pink design, the colors are now blue.
class AppColors {
  static const Color bgPink = Color(0xFFEDF4FF);
  static const Color softPink = Color(0xFF4A3FCB);
  static const Color lightPink = Color(0xFFE3E6FB);
  static const Color borderPink = Color(0xFFD5DAF5);
  static const Color darkPink = Color(0xFF24189C);
  static const Color textDark = Color(0xFF1D1B3A);
  static const Color accent = Color(0xFF4DA8FF);

  static const Color lateBg = Color(0xFFFFE4E6);
  static const Color lateText = Color(0xFFD32F2F);
  static const Color todayBg = Color(0xFFFFF0DB);
  static const Color todayText = Color(0xFFE65100);
  static const Color laterBg = Color(0xFFE8F5E9);
  static const Color laterText = Color(0xFF2E7D32);

  static const LinearGradient gradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [darkPink, softPink],
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.softPink,
      primary: AppColors.softPink,
    ),
    scaffoldBackgroundColor: AppColors.bgPink,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bgPink,
      foregroundColor: AppColors.darkPink,
    ),
  );
}