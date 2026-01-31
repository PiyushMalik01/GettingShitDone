import 'package:flutter/material.dart';

/// App color palette
class AppColors {
  AppColors._();

  // Brand Colors
  static const Color primary = Color(0xFF7fa785); // Sage Green
  static const Color primaryDark = Color(0xFF6B8F71);
  static const Color primaryLight = Color(0xFF9FBF9F);
  
  static const Color secondary = Color(0xFF7C3AED); // Purple
  static const Color secondaryDark = Color(0xFF5B21B6);
  static const Color secondaryLight = Color(0xFFA78BFA);
  
  static const Color accent = Color(0xFFF59E0B); // Amber
  
  // Trade Result Colors
  static const Color profit = Color(0xFF10B981); // Green
  static const Color profitLight = Color(0xFF34D399);
  static const Color profitDark = Color(0xFF059669);
  
  static const Color loss = Color(0xFFEF4444); // Red
  static const Color lossLight = Color(0xFFF87171);
  static const Color lossDark = Color(0xFFDC2626);
  
  static const Color breakeven = Color(0xFF6B7280); // Gray
  
  // Background Colors
  static const Color background = Color(0xFFf7f8f2); // Light mode bg
  static const Color backgroundDark = Color(0xFF121212); // Dark mode bg - Much darker
  
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardBackgroundDark = Color(0xFF1E1E1E);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF424548);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textOnDark = Color(0xFFf7f8f2);
  
  // Border Colors
  static const Color border = Color(0xFFD1D5D0);
  static const Color borderDark = Color(0xFF333333);
  
  // Status Colors
  static const Color info = Color(0xFF3B82F6);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  
  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF7fa785),
    Color(0xFF6B8F71),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
    Color(0xFFEF4444),
    Color(0xFF9FBF9F),
    Color(0xFF5A7A60),
    Color(0xFF8FAF95),
  ];
  
  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
  
  static const LinearGradient profitGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [profit, profitDark],
  );
  
  static const LinearGradient lossGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [loss, lossDark],
  );
}
