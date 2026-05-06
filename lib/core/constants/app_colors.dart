import 'package:flutter/material.dart';

abstract class AppColors {
  // =====================================================
  // 🎨 E-COMMERCE ORANGE COLOR PALETTE
  // =====================================================

  // Primary - Deep Warm Orange (Brand Identity)
  static const Color primary = Color(0xFFD4500A);
  static const Color primaryLight = Color(0xFFF97316);
  static const Color primaryDark = Color(0xFF9A3A0A);

  // Secondary - Vibrant Orange Variations
  static const Color secondary = Color(0xFFEA580C);
  static const Color secondaryLight = Color(0xFFFDBA74);
  static const Color secondaryDark = Color(0xFFC2410C);

  // Accent - Golden Yellow (Highlights & CTAs)
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentLight = Color(0xFFFCD34D);
  static const Color accentDark = Color(0xFFD97706);

  // Background - Warm Cream (Premium Feel)
  static const Color background = Color(0xFFFFFBF5);
  static const Color backgroundVariant = Color(0xFFFEF3E2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFFDF8F3);

  // Dark - Deep Warm Brown (Text & Dark Mode)
  static const Color dark = Color(0xFF1C1107);
  static const Color darkLight = Color(0xFF3D2314);
  static const Color darkMuted = Color(0xFF5D4037);

  // Text Colors
  static const Color textPrimary = Color(0xFF1C1107);
  static const Color textSecondary = Color(0xFF6B4E3D);
  static const Color textMuted = Color(0xFF9C7B66);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Dark Theme Colors
  static const Color darkBackground = Color(0xFF1C1107);
  static const Color darkSurface = Color(0xFF2D1F16);
  static const Color darkSurfaceLight = Color(0xFF3D2314);
  static const Color darkTextPrimary = Color(0xFFFFFBF5);
  static const Color darkTextSecondary = Color(0xFFD4B5A0);
  static const Color darkTextMuted = Color(0xFF9C7B66);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);

  // Gradient Definitions
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGoldGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [backgroundVariant, background],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [dark, darkLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows
  static Color shadowLight = primary.withOpacity(0.08);
  static Color shadowMedium = primary.withOpacity(0.12);
  static Color shadowHeavy = primary.withOpacity(0.25);
  static Color accentShadow = accent.withOpacity(0.3);

  // Misc
  static const Color divider = Color(0xFFE8D5C4);
  static const Color darkDivider = Color(0xFF3D2314);
  static const Color shimmer = Color(0xFFF5EBE0);
  static const Color overlay = Color(0x80000000);
}
