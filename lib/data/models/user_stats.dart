/// Modelo para armazenar estatísticas do usuário
class UserStats {
  final int currentStreak;
  final int longestStreak;
  final int totalDays;
  final int completeDays;
  final int totalPoints;
  final double weeklyCompletionRate;

  const UserStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalDays,
    required this.completeDays,
    required this.totalPoints,
    required this.weeklyCompletionRate,
  });

  /// Stats vazios (inicial)
  factory UserStats.empty() {
    return const UserStats(
      currentStreak: 0,
      longestStreak: 0,
      totalDays: 0,
      completeDays: 0,
      totalPoints: 0,
      weeklyCompletionRate: 0,
    );
  }

  /// Taxa de dias completos
  double get completionRate {
    if (totalDays == 0) return 0;
    return (completeDays / totalDays) * 100;
  }

  /// Média de pontos por dia
  double get averagePointsPerDay {
    if (totalDays == 0) return 0;
    return totalPoints / totalDays;
  }

  /// Nível do usuário baseado em pontos
  int get level {
    if (totalPoints < 100) return 1;
    if (totalPoints < 500) return 2;
    if (totalPoints < 1000) return 3;
    if (totalPoints < 2500) return 4;
    if (totalPoints < 5000) return 5;
    if (totalPoints < 10000) return 6;
    if (totalPoints < 20000) return 7;
    if (totalPoints < 50000) return 8;
    if (totalPoints < 100000) return 9;
    return 10;
  }

  /// Título do nível
  String get levelTitle {
    switch (level) {
      case 1: return 'Iniciante';
      case 2: return 'Aprendiz';
      case 3: return 'Praticante';
      case 4: return 'Dedicado';
      case 5: return 'Experiente';
      case 6: return 'Avançado';
      case 7: return 'Expert';
      case 8: return 'Mestre';
      case 9: return 'Grão-Mestre';
      case 10: return 'Lendário';
      default: return 'Iniciante';
    }
  }

  /// Pontos necessários para o próximo nível
  int get pointsToNextLevel {
    final thresholds = [100, 500, 1000, 2500, 5000, 10000, 20000, 50000, 100000];
    
    if (level >= 10) return 0;
    
    return thresholds[level - 1] - totalPoints;
  }

  /// Progresso para o próximo nível (0.0 a 1.0)
  double get levelProgress {
    final thresholds = [0, 100, 500, 1000, 2500, 5000, 10000, 20000, 50000, 100000];
    
    if (level >= 10) return 1.0;
    
    final currentThreshold = thresholds[level - 1];
    final nextThreshold = thresholds[level];
    final pointsInLevel = totalPoints - currentThreshold;
    final pointsNeeded = nextThreshold - currentThreshold;
    
    return pointsInLevel / pointsNeeded;
  }

  @override
  String toString() {
    return 'UserStats(streak: $currentStreak, points: $totalPoints, level: $level)';
  }
}
