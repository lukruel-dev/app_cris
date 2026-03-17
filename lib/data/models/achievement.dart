import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

part 'achievement.g.dart';

@HiveType(typeId: 1)
class Achievement extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String iconName;

  @HiveField(4)
  final int requiredValue;

  @HiveField(5)
  final String type; // 'streak', 'total_days', 'total_points'

  @HiveField(6)
  bool isUnlocked;

  @HiveField(7)
  DateTime? unlockedAt;

  @HiveField(8)
  final String tier; // 'bronze', 'silver', 'gold', 'platinum', 'diamond'

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.requiredValue,
    required this.type,
    this.isUnlocked = false,
    this.unlockedAt,
    required this.tier,
  });

  Color get tierColor {
    switch (tier) {
      case 'bronze': return AppColors.bronzeBadge;
      case 'silver': return AppColors.silverBadge;
      case 'gold': return AppColors.goldBadge;
      case 'platinum': return AppColors.platinumBadge;
      case 'diamond': return AppColors.diamondBadge;
      default: return AppColors.bronzeBadge;
    }
  }
}

/// Lista de todas as conquistas disponíveis
class AchievementsList {
  static List<Achievement> getAllAchievements() {
    return [
      // ═══════════════════════════════════════════════════════════════
      // CONQUISTAS DE STREAK (SEQUÊNCIA)
      // ═══════════════════════════════════════════════════════════════
      Achievement(
        id: 'first_step',
        title: 'Primeiro Passo',
        description: 'Complete seu primeiro dia de registro',
        iconName: 'footprints',
        requiredValue: 1,
        type: 'streak',
        tier: 'bronze',
      ),
      Achievement(
        id: 'perfect_week',
        title: 'Semana Perfeita',
        description: 'Mantenha uma sequência de 7 dias',
        iconName: 'calendar_check',
        requiredValue: 7,
        type: 'streak',
        tier: 'silver',
      ),
      Achievement(
        id: 'consistent',
        title: 'Consistente',
        description: 'Mantenha uma sequência de 30 dias',
        iconName: 'target',
        requiredValue: 30,
        type: 'streak',
        tier: 'gold',
      ),
      Achievement(
        id: 'habit_master',
        title: 'Mestre dos Hábitos',
        description: 'Mantenha uma sequência de 90 dias',
        iconName: 'crown',
        requiredValue: 90,
        type: 'streak',
        tier: 'platinum',
      ),
      Achievement(
        id: 'legendary',
        title: 'Lendário',
        description: 'Mantenha uma sequência de 365 dias',
        iconName: 'gem',
        requiredValue: 365,
        type: 'streak',
        tier: 'diamond',
      ),

      // ═══════════════════════════════════════════════════════════════
      // CONQUISTAS DE TOTAL DE DIAS
      // ═══════════════════════════════════════════════════════════════
      Achievement(
        id: 'explorer',
        title: 'Explorador',
        description: 'Registre 10 dias no total',
        iconName: 'compass',
        requiredValue: 10,
        type: 'total_days',
        tier: 'bronze',
      ),
      Achievement(
        id: 'dedicated',
        title: 'Dedicado',
        description: 'Registre 50 dias no total',
        iconName: 'award',
        requiredValue: 50,
        type: 'total_days',
        tier: 'silver',
      ),
      Achievement(
        id: 'committed',
        title: 'Comprometido',
        description: 'Registre 100 dias no total',
        iconName: 'medal',
        requiredValue: 100,
        type: 'total_days',
        tier: 'gold',
      ),
      Achievement(
        id: 'veteran',
        title: 'Veterano',
        description: 'Registre 200 dias no total',
        iconName: 'shield',
        requiredValue: 200,
        type: 'total_days',
        tier: 'platinum',
      ),

      // ═══════════════════════════════════════════════════════════════
      // CONQUISTAS DE PONTOS
      // ═══════════════════════════════════════════════════════════════
      Achievement(
        id: 'point_starter',
        title: 'Iniciante em Pontos',
        description: 'Acumule 500 pontos',
        iconName: 'star',
        requiredValue: 500,
        type: 'total_points',
        tier: 'bronze',
      ),
      Achievement(
        id: 'point_collector',
        title: 'Colecionador',
        description: 'Acumule 2000 pontos',
        iconName: 'stars',
        requiredValue: 2000,
        type: 'total_points',
        tier: 'silver',
      ),
      Achievement(
        id: 'point_master',
        title: 'Mestre em Pontos',
        description: 'Acumule 5000 pontos',
        iconName: 'trophy',
        requiredValue: 5000,
        type: 'total_points',
        tier: 'gold',
      ),
      Achievement(
        id: 'point_legend',
        title: 'Lenda dos Pontos',
        description: 'Acumule 10000 pontos',
        iconName: 'sparkles',
        requiredValue: 10000,
        type: 'total_points',
        tier: 'diamond',
      ),
    ];
  }
}
