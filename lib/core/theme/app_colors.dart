import 'package:flutter/material.dart';

class AppColors {
  // Prevent instantiation
  AppColors._();

  // Dark Mode Palette
  static const Color background = Color(0xFF090D16);
  static const Color surface = Color(0xFF131B2E);
  static const Color cardBg = Color(0xFF1E294B);
  
  // Neon / Tech Accents
  static const Color primary = Color(0xFF8B5CF6);      // Neon Violet
  static const Color secondary = Color(0xFF3B82F6);    // Cobalt Blue
  static const Color accent = Color(0xFF06B6D4);       // Neon Cyan
  
  // Status Colors
  static const Color success = Color(0xFF10B981);      // Mint Emerald (Verified)
  static const Color error = Color(0xFFEF4444);        // Crimson Red (Rejected)
  static const Color warning = Color(0xFFF59E0B);      // Amber Gold (Pending)
  
  // Neutral Text
  static const Color textPrimary = Color(0xFFF3F4F6);  // Light Grey/White
  static const Color textSecondary = Color(0xFF9CA3AF);// Cool Grey
  static const Color textMuted = Color(0xFF6B7280);    // Muted Grey
  
  // Borders & Dividers
  static const Color border = Color(0xFF2E3B5C);       // Slate Border
  static const Color borderLight = Color(0xFF475569);  // Highlight border
  
  // Glassmorphic Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF8B5CF6),
    Color(0xFF3B82F6),
  ];

  static const List<Color> cardGradient = [
    Color(0x1F131B2E),
    Color(0x0A131B2E),
  ];
}
