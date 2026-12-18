import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const dark = Color(0xFF0C1220);
  static const darker = Color(0xFF05070D);
  static const panel = Color(0xFF161B28);
  static const gold = Color(0xFFD4A84F);
  static const bronze = Color(0xFF7A5530);
  static const emerald = Color(0xFF1F9D6A);
  static const cyan = Color(0xFF4A9FD8);
  static const crimson = Color(0xFFC0392B);
  static const text = Color(0xFFEDE6D6);
  static const dim = Color(0xFF9C937F);
}

class AppText {
  AppText._();
  static const title = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.text, letterSpacing: 1.5);
  static const subhead = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text);
  static const body = TextStyle(fontSize: 14, color: AppColors.text);
  static const badge = TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.dim, letterSpacing: 1.2);
}

ThemeData buildTheme() => ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Georgia',
      scaffoldBackgroundColor: AppColors.darker,
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(primary: AppColors.gold, secondary: AppColors.cyan),
    );
