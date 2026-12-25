import 'package:flutter/material.dart';

class AppColors {
  static const Color bgPink = Color(0xFFFFF5F8);
  static const Color softPink = Color(0xFFF48FB1);
  static const Color lightPink = Color(0xFFFCE4EC);
  static const Color borderPink = Color(0xFFF8D0DC);
  static const Color darkPink = Color(0xFFAD1457);
  static const Color textDark = Color(0xFF3A2029);
  static const Color accent = Color(0xFFFF80AB);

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
    ).copyWith(
      primary: AppColors.darkPink,
      secondaryContainer: AppColors.lightPink,
      onSecondaryContainer: AppColors.darkPink,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.bgPink,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bgPink,
      foregroundColor: AppColors.darkPink,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      indicatorColor: AppColors.lightPink,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.softPink,
      foregroundColor: Colors.white,
    ),
  );
}