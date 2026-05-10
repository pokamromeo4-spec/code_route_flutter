import 'package:flutter/material.dart';

class AppColors {
  // 🎨 Couleurs principales vibrantes
  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color secondaryPink = Color(0xFFEC4899);
  static const Color accentCyan = Color(0xFF06B6D4);

  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color cardBackground = Color(0xFF1E293B);
  static const Color cardLight = Color(0xFF334155);

  // ✅ Alias modernes (pour éviter les erreurs)
  static const Color primary = primaryPurple;
  static const Color background = backgroundDark;

  // 🎯 Status colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // 📝 Text
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // 🌈 Dégradés magnifiques
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryPurple, secondaryPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentCyan, primaryPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // 🔄 Compatibilité anciens noms (sécurité)
  static const Color primaryBlue = primaryPurple;
  static const Color secondaryBlue = secondaryPink;
  static const Color purple = primaryPurple;
}
