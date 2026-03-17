import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_stats.dart';
import '../../data/repositories/habit_repository.dart';
import 'habit_provider.dart';

/// Provider das estatísticas do usuário
final userStatsProvider = Provider<UserStats>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  
  // Observa mudanças no entry atual para atualizar stats
  ref.watch(currentEntryProvider);
  
  return UserStats(
    currentStreak: repository.getCurrentStreak(),
    longestStreak: repository.getLongestStreak(),
    totalDays: repository.getTotalDaysRecorded(),
    completeDays: repository.getTotalCompleteDays(),
    totalPoints: repository.getTotalPoints(),
    weeklyCompletionRate: repository.getWeeklyCompletionRate(),
  );
});

/// Provider do streak atual
final currentStreakProvider = Provider<int>((ref) {
  final stats = ref.watch(userStatsProvider);
  return stats.currentStreak;
});

/// Provider do total de pontos
final totalPointsProvider = Provider<int>((ref) {
  final stats = ref.watch(userStatsProvider);
  return stats.totalPoints;
});

/// Provider da taxa de conclusão semanal
final weeklyCompletionProvider = Provider<double>((ref) {
  final stats = ref.watch(userStatsProvider);
  return stats.weeklyCompletionRate;
});

/// Provider para dados do gráfico de um campo específico
final fieldChartDataProvider = Provider.family<Map<String, int>, FieldChartParams>((ref, params) {
  final repository = ref.watch(habitRepositoryProvider);
  return repository.getFieldValueCounts(params.fieldName, lastDays: params.lastDays);
});

/// Parâmetros para o provider de dados do gráfico
class FieldChartParams {
  final String fieldName;
  final int? lastDays;

  FieldChartParams({required this.fieldName, this.lastDays});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FieldChartParams &&
        other.fieldName == fieldName &&
        other.lastDays == lastDays;
  }

  @override
  int get hashCode => fieldName.hashCode ^ lastDays.hashCode;
}
