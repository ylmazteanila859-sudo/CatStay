import 'package:flutter/material.dart';

class AppColors {
  static const lagoon = Color(0xFF0B6E6E); // main brand colour
  static const deep = Color(0xFF10302F); // text
  static const mist = Color(0xFFEEF5F4); // page background
  static const sunrise = Color(0xFFF2A33A); // accent
  static const available = Color(0xFF2E9E5B); // rooms available
  static const full = Color(0xFFD64545); // no rooms
  static const unviewedTint =
      Color(0xFFE3F5EA); // light green card = not viewed yet
  static const viewedTint = Color(0xFFE6E8E8); // gray card = already viewed
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.lagoon,
      primary: AppColors.lagoon,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.mist,
  );
  final body = base.textTheme.apply(
      fontFamily: 'sans-serif',
      bodyColor: AppColors.deep,
      displayColor: AppColors.deep);
  return base.copyWith(
    textTheme: body.copyWith(
      headlineMedium: body.headlineMedium
          ?.copyWith(fontFamily: 'serif', fontWeight: FontWeight.w700),
      headlineSmall: body.headlineSmall
          ?.copyWith(fontFamily: 'serif', fontWeight: FontWeight.w700),
      titleLarge: body.titleLarge
          ?.copyWith(fontFamily: 'serif', fontWeight: FontWeight.w600),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
