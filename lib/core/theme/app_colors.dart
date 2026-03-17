import 'package:flutter/material.dart';

class AppColors {
  // Cores Primárias
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);

  // Cores Secundárias
  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF34D399);

  // Cores de Fundo
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E293B);

  // Cores de Texto
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Cores de Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Cores dos Hábitos
  static const Color waterColor = Color(0xFF06B6D4);
  static const Color coffeeColor = Color(0xFF8B5CF6);
  static const Color fastingColor = Color(0xFFF97316);
  static const Color exerciseColor = Color(0xFF10B981);
  static const Color sleepColor = Color(0xFF6366F1);
  static const Color screenColor = Color(0xFFEC4899);
  static const Color moodColor = Color(0xFFF59E0B);

  // Cores de Badges/Conquistas
  static const Color bronzeBadge = Color(0xFFCD7F32);
  static const Color silverBadge = Color(0xFFC0C0C0);
  static const Color goldBadge = Color(0xFFFFD700);
  static const Color platinumBadge = Color(0xFFE5E4E2);
  static const Color diamondBadge = Color(0xFFB9F2FF);

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [success, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient streakGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFFA500)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Mapa de cores para humores
  static const Map<String, Color> moodColors = {
    'Muito Feliz': Color(0xFF10B981),
    'Feliz': Color(0xFF34D399),
    'Neutro': Color(0xFF6B7280),
    'Triste': Color(0xFF3B82F6),
    'Muito Triste': Color(0xFF6366F1),
    'Ansioso': Color(0xFFF59E0B),
    'Irritado': Color(0xFFEF4444),
    'Cansado': Color(0xFF8B5CF6),
    'Energético': Color(0xFFEC4899),
    'Calmo': Color(0xFF06B6D4),
  };
}
