// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const green500  = Color(0xFF5EA820);
  static const green400  = Color(0xFF7CC230);
  static const green100  = Color(0xFFD8F3BE);
  static const green50   = Color(0xFFF0FAE8);
  static const orange400 = Color(0xFFFF8C00);
  static const orange100 = Color(0xFFFFE3C2);
  static const orange50  = Color(0xFFFFF5EB);
  static const yellow400 = Color(0xFFFFD100);
  static const yellow100 = Color(0xFFFFF3C0);

  // Neutral
  static const white    = Color(0xFFFFFFFF);
  static const bg       = Color(0xFFFAFAF8);
  static const gray100  = Color(0xFFF3F3EF);
  static const gray200  = Color(0xFFE5E5DF);
  static const gray400  = Color(0xFFA8A89E);
  static const gray600  = Color(0xFF6B6B63);
  static const gray800  = Color(0xFF2E2E28);
  static const gray900  = Color(0xFF1A1A16);

  // Semantic
  static const error   = Color(0xFFEF4444);
  static const success = green500;
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green500,
      primary: AppColors.green500,
      secondary: AppColors.orange400,
      surface: AppColors.white,
      background: AppColors.bg,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Nunito',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.gray900,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins', fontWeight: FontWeight.w700,
        fontSize: 18, color: AppColors.gray900,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.green500,
        foregroundColor: AppColors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.green500,
        side: const BorderSide(color: AppColors.green500, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.gray200)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.gray200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.green500, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.error)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.gray400, fontFamily: 'Nunito'),
    ),
    cardTheme: CardTheme(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.gray200)),
      margin: EdgeInsets.zero,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.gray100,
      selectedColor: AppColors.green100,
      labelStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.white,
      selectedItemColor: AppColors.green500,
      unselectedItemColor: AppColors.gray400,
      selectedLabelStyle: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11),
      unselectedLabelStyle: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 11),
      elevation: 12,
      type: BottomNavigationBarType.fixed,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: AppColors.gray900,
    ),
  );
}

// Text styles
class AppText {
  static const h1 = TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 28, color: AppColors.gray900);
  static const h2 = TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 22, color: AppColors.gray900);
  static const h3 = TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.gray900);
  static const h4 = TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.gray900);
  static const body = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w400, fontSize: 14, color: AppColors.gray800);
  static const bodySm = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w400, fontSize: 12, color: AppColors.gray600);
  static const label = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.gray900);
  static const labelSm = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.gray600);
  static const price = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.orange400);
  static const priceSm = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.orange400);
}
