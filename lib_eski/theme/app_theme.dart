import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const dark = Color(0xFF0F1B34);
  static const darker = Color(0xFF081022);
  static const panel = Color(0xFF16284A);
  static const gold = Color(0xFFF0A30A);
  static const emerald = Color(0xFF18B66B);
  static const cyan = Color(0xFF0EA5E9);
  static const crimson = Color(0xFFEF4444);
  static const text = Color(0xFFE8EEF9);
  static const dim = Color(0xFF8FA3C4);
}

/// Figma: Title 24 Bold · Subhead 16 Medium · Body 14 Regular · Badge 11
class AppText {
  AppText._();

  static const title = TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: 1);
  static const subhead = TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.text);
  static const body = TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.text);
  static const badge = TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.dim, letterSpacing: 1);
}

ThemeData buildTheme() => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darker,
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(primary: AppColors.gold, secondary: AppColors.cyan),
    );
