import 'package:flutter/material.dart';

/// ألوان الهوية البصرية لتطبيق سعرلي LY
abstract final class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF1B8F5A);
  static const Color primaryDark = Color(0xFF136B43);
  static const Color primaryLight = Color(0xFFE7F5EE);
  static const Color primarySoft = Color(0xFFCCEAD9);

  static const Color accent = Color(0xFFFF9F1C);
  static const Color accentDark = Color(0xFFE08300);
  static const Color accentLight = Color(0xFFFFF4E3);

  // Neutral / Surface Colors (Light)
  static const Color background = Color(0xFFF7FAF8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEEF4F0);
  static const Color border = Color(0xFFD9E5DE);
  static const Color divider = Color(0xFFE6EFE9);

  // Text Colors (Light)
  static const Color textPrimary = Color(0xFF1F2A24);
  static const Color textSecondary = Color(0xFF56665D);
  static const Color textMuted = Color(0xFF83938A);

  // Semantic Colors
  static const Color error = Color(0xFFE5484D);
  static const Color errorLight = Color(0xFFFDECEC);
  static const Color success = Color(0xFF1B8F5A);
  static const Color successLight = Color(0xFFE7F5EE);
  static const Color warning = Color(0xFFFF9F1C);
  static const Color warningLight = Color(0xFFFFF4E3);
  static const Color info = Color(0xFF2B7DE9);
  static const Color infoLight = Color(0xFFEAF2FD);

  // Shimmer Colors
  static const Color shimmerBase = Color(0xFFE4ECE7);
  static const Color shimmerHighlight = Color(0xFFF4F8F6);

  // Dark Theme Colors
  static const Color darkBackground = Color(0xFF0F1713);
  static const Color darkSurface = Color(0xFF17221D);
  static const Color darkSurfaceVariant = Color(0xFF1F2E27);
  static const Color darkBorder = Color(0xFF2B3D34);
  static const Color darkTextPrimary = Color(0xFFF2F7F4);
  static const Color darkTextSecondary = Color(0xFFA9B9B0);
}
