import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary greens
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color secondary = Color(0xFF81C784);
  static const Color secondaryLight = Color(0xFFA5D6A7);

  // Backgrounds
  static const Color background = Color(0xFFF1F8E9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color inputBackground = Color(0xFFF5F5F5);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status & Accents
  static const Color accent = Color(0xFFFF8F00);
  static const Color accentLight = Color(0xFFFFB300);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFF57C00);
  static const Color success = Color(0xFF388E3C);
  static const Color info = Color(0xFF1976D2);

  // Health score colors
  static const Color healthExcellent = Color(0xFF2E7D32);
  static const Color healthGood = Color(0xFF689F38);
  static const Color healthFair = Color(0xFFF9A825);
  static const Color healthPoor = Color(0xFFE64A19);
  static const Color healthCritical = Color(0xFFB71C1C);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF4CAF50)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Divider & Border
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFBDBDBD);
  static const Color borderLight = Color(0xFFEEEEEE);

  // Shadow
  static const Color shadow = Color(0x1A000000);
  static const Color shadowDark = Color(0x33000000);

  // Bottom nav
  static const Color bottomNavBackground = Color(0xFFFFFFFF);
  static const Color bottomNavSelected = Color(0xFF2E7D32);
  static const Color bottomNavUnselected = Color(0xFF9E9E9E);

  // Chip & Tag
  static const Color chipBackground = Color(0xFFE8F5E9);
  static const Color chipBorder = Color(0xFF81C784);

  static Color healthColor(double score) {
    if (score >= 80) return healthExcellent;
    if (score >= 60) return healthGood;
    if (score >= 40) return healthFair;
    if (score >= 20) return healthPoor;
    return healthCritical;
  }
}
