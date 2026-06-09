import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  static const title = TextStyle(
    fontSize: 28,
    height: 1.08,
    fontWeight: FontWeight.w900,
    color: AppColors.text,
    letterSpacing: -0.3,
  );

  static const subtitle = TextStyle(
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  static const section = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w900,
    color: AppColors.text,
  );

  static const body = TextStyle(
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
  );

  static const small = TextStyle(
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  static const button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );
}