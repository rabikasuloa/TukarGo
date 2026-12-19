import 'package:flutter/material.dart';

class AppColors {
  static const green = Color(0xFF047857);
  static const greenSoft = Color(0xFFE7F5EE);
  static const navy = Color(0xFF0F2942);
  static const bg = Color(0xFFF6F7F8);
  static const surface = Colors.white;
  static const ink = Color(0xFF14202B);
  static const muted = Color(0xFF5B6773);
  static const line = Color(0xFFDDE2E6);
  static const danger = Color(0xFFB42318);
  static const amberSoft = Color(0xFFFCEFD2);
  static const amberInk = Color(0xFF7A4A00);
}

ThemeData buildTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.green,
    onPrimary: Colors.white,
    secondary: AppColors.navy,
    onSecondary: Colors.white,
    error: AppColors.danger,
    onError: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Schibsted',
    scaffoldBackgroundColor: AppColors.bg,
    dividerColor: AppColors.line,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Schibsted',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
    ),
  );
}

class AppText {
  static const h1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: AppColors.ink,
    height: 1.15,
  );
  static const h2 = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const body = TextStyle(fontSize: 15, color: AppColors.ink, height: 1.35);
  static const bodyBold = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const muted = TextStyle(fontSize: 14, color: AppColors.muted, height: 1.35);
  static const small = TextStyle(fontSize: 13, color: AppColors.muted, height: 1.3);
}
