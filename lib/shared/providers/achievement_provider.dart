import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/achievement.dart';
import '../../data/repositories/achievement_repository.dart';
import 'stats_provider.dart';

/// Provider do repositório de conquistas
final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  return AchievementRepository();
});

/// Provider para inicializar conquistas
final achievementInitProvider = FutureProvider<void>((ref) async {
  final repository = ref.read(achievementRepositoryProvider);
  await repository.initializeAchievements();
});

/// Provider de todas as conquistas
final allAchievementsProvider = Provider<List<Achievement>>((ref) {
  // Garante que as conquistas foram inicializadas
  ref.watch(achievementInitProvider);
  
  final repository = ref.watch(achievementRepositoryProvider);
  return repository.getAllAchievements();
});

/// Provider das conquistas desbloqueadas
final unlockedAchievementsProvider = Provider<List<Achievement>>((ref) {
  final repository = ref.watch(achievementRepositoryProvider);
  return repository.getUnlockedAchievements();
});

/// Provider das conquistas bloqueadas
final lockedAchievementsProvider = Provider<List<Achievement>>((ref) {
  final repository = ref.watch(achievementRepositoryProvider);
  return repository.getLockedAchievements();
});

/// Provider para verificar novas conquistas
final newAchievementsCheckerProvider = FutureProvider<List<Achievement>>((ref) async {
  final repository = ref.read(achievementRepositoryProvider);
  final stats = ref.watch(userStatsProvider);
  
  return repository.checkAndUnlockAchievements(
    currentStreak: stats.currentStreak,
    totalDays: stats.totalDays,
    totalPoints: stats.totalPoints,
  );
});

/// Provider do progresso de conquistas
final achievementProgressProvider = Provider<AchievementProgress>((ref) {
  final repository = ref.watch(achievementRepositoryProvider);
  
  return AchievementProgress(
    unlocked: repository.getUnlockedCount(),
    total: repository.getTotalCount(),
  );
});

/// Classe para armazenar o progresso das conquistas
class AchievementProgress {
  final int unlocked;
  final int total;

  AchievementProgress({required this.unlocked, required this.total});

  double get percentage => total > 0 ? (unlocked / total) * 100 : 0;
  
  String get displayText => '$unlocked/$total';
}
