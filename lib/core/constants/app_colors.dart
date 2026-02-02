import 'package:flutter/material.dart';

class AppColors {
  static const LinearGradient sunnyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFDB813), Color(0xFFE0691B)],
  );

  static const LinearGradient rainyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5B86E5), Color(0xFF36D1DC)],
  );

  static const LinearGradient cloudyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8360c3), Color(0xFF2ebf91)],
  );

  static const LinearGradient nightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF141E30), Color(0xFF243B55)],
  );

  static const LinearGradient coldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C6FB), Color(0xFF005BEA)],
  );

  static const LinearGradient coolGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF614385), Color(0xFF516395)],
  );

  static const LinearGradient starryNightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF020024), Color(0xFF090979), Color(0xFF00d4ff)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient darkCloudyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF232526), Color(0xFF414345)],
  );

  static final Color glassWhite = Colors.white.withValues(alpha: 0.2);
  static final Color glassBorder = Colors.white.withValues(alpha: 0.3);
  static const Color textWhite = Colors.white;
  static final Color textWhite70 = Colors.white.withValues(alpha: 0.7);
}

class AppTextStyles {
  static const TextStyle displayLarge = TextStyle(
    fontSize: 96,
    fontWeight: FontWeight.bold,
    color: AppColors.textWhite,
    height: 1.0,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: AppColors.textWhite,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.textWhite,
  );

  static final TextStyle bodyMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textWhite70,
  );
}
