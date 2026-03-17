import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';

/// Classe que define as opções disponíveis para cada hábito
class HabitOptions {
  // ═══════════════════════════════════════════════════════════════
  // OPÇÕES DE ÁGUA
  // ═══════════════════════════════════════════════════════════════
  static const List<String> waterOptions = [
    'Menos de 1L',
    '1L a 2L',
    '2L a 3L',
    'Mais de 3L',
  ];

  // ═══════════════════════════════════════════════════════════════
  // OPÇÕES DE CAFÉ
  // ═══════════════════════════════════════════════════════════════
  static const List<String> coffeeOptions = [
    'Nenhum',
    '1-2 xícaras',
    '3-4 xícaras',
    'Mais de 5 xícaras',
  ];

  // ═══════════════════════════════════════════════════════════════
  // OPÇÕES DE JEJUM
  // ═══════════════════════════════════════════════════════════════
  static const List<String> fastingOptions = [
    '0h',
    '12h',
    '14h',
    '16h',
    '18h+',
  ];

  // ═══════════════════════════════════════════════════════════════
  // OPÇÕES DE EXERCÍCIO
  // ═══════════════════════════════════════════════════════════════
  static const List<String> exerciseOptions = [
    'Nenhum',
    '15min',
    '30min',
    '1h',
    '1h30+',
  ];

  // ═══════════════════════════════════════════════════════════════
  // OPÇÕES DE SONO
  // ═══════════════════════════════════════════════════════════════
  static const List<String> sleepOptions = [
    'Menos de 6h',
    '6h-7h',
    '7h-8h',
    'Mais de 8h',
  ];

  // ═══════════════════════════════════════════════════════════════
  // OPÇÕES DE HIGIENE DO SONO (SEM TELAS)
  // ═══════════════════════════════════════════════════════════════
  static const List<String> screenHygieneOptions = [
    'Imediato',
    '30min antes',
    '1h antes',
    '2h+ antes',
  ];

  // ═══════════════════════════════════════════════════════════════
  // OPÇÕES DE HUMOR
  // ═══════════════════════════════════════════════════════════════
  static const List<String> moodOptions = [
    'Feliz',
    'Animado',
    'Calmo',
    'Motivado',
    'Triste',
    'Ansioso',
    'Estressado',
    'Cansado',
  ];

  // ═══════════════════════════════════════════════════════════════
  // EMOJIS DE HUMOR
  // ═══════════════════════════════════════════════════════════════
  static const Map<String, String> moodEmojis = {
    'Feliz': '😊',
    'Animado': '🤩',
    'Calmo': '😌',
    'Motivado': '💪',
    'Triste': '😢',
    'Ansioso': '😰',
    'Estressado': '😤',
    'Cansado': '😴',
  };
}

/// Enum para representar os tipos de hábitos
enum HabitType {
  water,
  coffee,
  fasting,
  exercise,
  sleep,
  screenHygiene,
  mood,
}

/// Extensão para adicionar propriedades aos tipos de hábitos
extension HabitTypeExtension on HabitType {
  String get label {
    switch (this) {
      case HabitType.water: return 'Água';
      case HabitType.coffee: return 'Café';
      case HabitType.fasting: return 'Jejum';
      case HabitType.exercise: return 'Exercício';
      case HabitType.sleep: return 'Sono';
      case HabitType.screenHygiene: return 'Higiene do Sono';
      case HabitType.mood: return 'Humor';
    }
  }

  String get description {
    switch (this) {
      case HabitType.water: return 'Quantidade de água consumida';
      case HabitType.coffee: return 'Quantidade de café consumido';
      case HabitType.fasting: return 'Tempo de jejum intermitente';
      case HabitType.exercise: return 'Tempo de exercício físico';
      case HabitType.sleep: return 'Horas de sono na noite anterior';
      case HabitType.screenHygiene: return 'Tempo sem telas antes de dormir';
      case HabitType.mood: return 'Como você está se sentindo';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitType.water: return LucideIcons.droplets;
      case HabitType.coffee: return LucideIcons.coffee;
      case HabitType.fasting: return LucideIcons.timer;
      case HabitType.exercise: return LucideIcons.dumbbell;
      case HabitType.sleep: return LucideIcons.moon;
      case HabitType.screenHygiene: return LucideIcons.monitorOff;
      case HabitType.mood: return LucideIcons.smile;
    }
  }

  Color get color {
    switch (this) {
      case HabitType.water: return AppColors.waterColor;
      case HabitType.coffee: return AppColors.coffeeColor;
      case HabitType.fasting: return AppColors.fastingColor;
      case HabitType.exercise: return AppColors.exerciseColor;
      case HabitType.sleep: return AppColors.sleepColor;
      case HabitType.screenHygiene: return AppColors.screenColor;
      case HabitType.mood: return AppColors.moodColor;
    }
  }

  List<String> get options {
    switch (this) {
      case HabitType.water: return HabitOptions.waterOptions;
      case HabitType.coffee: return HabitOptions.coffeeOptions;
      case HabitType.fasting: return HabitOptions.fastingOptions;
      case HabitType.exercise: return HabitOptions.exerciseOptions;
      case HabitType.sleep: return HabitOptions.sleepOptions;
      case HabitType.screenHygiene: return HabitOptions.screenHygieneOptions;
      case HabitType.mood: return HabitOptions.moodOptions;
    }
  }
}
