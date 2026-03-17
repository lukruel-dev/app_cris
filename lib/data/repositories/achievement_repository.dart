import 'package:hive_flutter/hive_flutter.dart';
import '../models/achievement.dart';

/// Repositório para gerenciar conquistas
class AchievementRepository {
  final Box<Achievement> _box = Hive.box<Achievement>('achievements');

  // ═══════════════════════════════════════════════════════════════
  // INICIALIZAÇÃO
  // ═══════════════════════════════════════════════════════════════

  /// Inicializa as conquistas se ainda não existirem
  Future<void> initializeAchievements() async {
    if (_box.isEmpty) {
      final achievements = AchievementsList.getAllAchievements();
      for (final achievement in achievements) {
        await _box.put(achievement.id, achievement);
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // OPERAÇÕES DE LEITURA
  // ═══════════════════════════════════════════════════════════════

  /// Retorna todas as conquistas
  List<Achievement> getAllAchievements() {
    return _box.values.toList();
  }

  /// Retorna conquistas desbloqueadas
  List<Achievement> getUnlockedAchievements() {
    return _box.values.where((a) => a.isUnlocked).toList();
  }

  /// Retorna conquistas bloqueadas
  List<Achievement> getLockedAchievements() {
    return _box.values.where((a) => !a.isUnlocked).toList();
  }

  /// Retorna uma conquista pelo ID
  Achievement? getAchievementById(String id) {
    return _box.get(id);
  }

  /// Conta conquistas desbloqueadas
  int getUnlockedCount() {
    return _box.values.where((a) => a.isUnlocked).length;
  }

  /// Conta total de conquistas
  int getTotalCount() {
    return _box.length;
  }

  // ═══════════════════════════════════════════════════════════════
  // OPERAÇÕES DE DESBLOQUEIO
  // ═══════════════════════════════════════════════════════════════

  /// Desbloqueia uma conquista
  Future<bool> unlockAchievement(String id) async {
    final achievement = _box.get(id);
    if (achievement == null || achievement.isUnlocked) return false;

    achievement.isUnlocked = true;
    achievement.unlockedAt = DateTime.now();
    await achievement.save();
    
    return true;
  }

  /// Verifica e desbloqueia conquistas baseado nas estatísticas
  Future<List<Achievement>> checkAndUnlockAchievements({
    required int currentStreak,
    required int totalDays,
    required int totalPoints,
  }) async {
    final newlyUnlocked = <Achievement>[];

    for (final achievement in _box.values) {
      if (achievement.isUnlocked) continue;

      bool shouldUnlock = false;

      switch (achievement.type) {
        case 'streak':
          shouldUnlock = currentStreak >= achievement.requiredValue;
          break;
        case 'total_days':
          shouldUnlock = totalDays >= achievement.requiredValue;
          break;
        case 'total_points':
          shouldUnlock = totalPoints >= achievement.requiredValue;
          break;
      }

      if (shouldUnlock) {
        achievement.isUnlocked = true;
        achievement.unlockedAt = DateTime.now();
        await achievement.save();
        newlyUnlocked.add(achievement);
      }
    }

    return newlyUnlocked;
  }

  // ═══════════════════════════════════════════════════════════════
  // RESET
  // ═══════════════════════════════════════════════════════════════

  /// Reseta todas as conquistas (para debug/teste)
  Future<void> resetAllAchievements() async {
    for (final achievement in _box.values) {
      achievement.isUnlocked = false;
      achievement.unlockedAt = null;
      await achievement.save();
    }
  }
}
