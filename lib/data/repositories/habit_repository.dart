import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit_entry.dart';

/// Repositório para gerenciar os registros de hábitos
class HabitRepository {
  final Box<HabitEntry> _box = Hive.box<HabitEntry>('habit_entries');

  // ═══════════════════════════════════════════════════════════════
  // OPERAÇÕES CRUD
  // ═══════════════════════════════════════════════════════════════

  /// Salva ou atualiza um registro de hábito
  Future<void> saveEntry(HabitEntry entry) async {
    await _box.put(entry.id, entry);
  }

  /// Busca um registro por data
  HabitEntry? getEntryByDate(DateTime date) {
    final id = _dateToId(date);
    return _box.get(id);
  }

  /// Busca ou cria um registro para uma data
  HabitEntry getOrCreateEntry(DateTime date) {
    final existing = getEntryByDate(date);
    if (existing != null) return existing;
    
    final newEntry = HabitEntry.create(date);
    saveEntry(newEntry);
    return newEntry;
  }

  /// Retorna todos os registros
  List<HabitEntry> getAllEntries() {
    return _box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Retorna registros de um período
  List<HabitEntry> getEntriesBetween(DateTime start, DateTime end) {
    return _box.values
        .where((entry) =>
            entry.date.isAfter(start.subtract(const Duration(days: 1))) &&
            entry.date.isBefore(end.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Retorna registros do mês
  List<HabitEntry> getEntriesForMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    return getEntriesBetween(start, end);
  }

  /// Retorna registros da semana atual
  List<HabitEntry> getEntriesForCurrentWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return getEntriesBetween(startOfWeek, endOfWeek);
  }

  /// Retorna os últimos N dias
  List<HabitEntry> getLastNDays(int days) {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: days - 1));
    return getEntriesBetween(start, now);
  }

  /// Deleta um registro
  Future<void> deleteEntry(DateTime date) async {
    final id = _dateToId(date);
    await _box.delete(id);
  }

  /// Limpa todos os registros
  Future<void> clearAll() async {
    await _box.clear();
  }

  // ═══════════════════════════════════════════════════════════════
  // ESTATÍSTICAS
  // ═══════════════════════════════════════════════════════════════

  /// Conta total de dias registrados
  int getTotalDaysRecorded() {
    return _box.values.where((e) => e.filledCount > 0).length;
  }

  /// Conta dias com registro completo
  int getTotalCompleteDays() {
    return _box.values.where((e) => e.isComplete).length;
  }

  /// Calcula total de pontos
  int getTotalPoints() {
    return _box.values.fold(0, (sum, entry) => sum + entry.dailyPoints);
  }

  /// Calcula o streak atual (dias consecutivos)
  int getCurrentStreak() {
    final entries = getAllEntries();
    if (entries.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now();
    
    // Normaliza para início do dia
    checkDate = DateTime(checkDate.year, checkDate.month, checkDate.day);

    // Verifica se hoje foi preenchido
    final todayEntry = getEntryByDate(checkDate);
    if (todayEntry == null || todayEntry.filledCount == 0) {
      // Se hoje não foi preenchido, começa a contar de ontem
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    // Conta dias consecutivos
    while (true) {
      final entry = getEntryByDate(checkDate);
      if (entry != null && entry.filledCount > 0) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  /// Calcula o maior streak já alcançado
  int getLongestStreak() {
    final entries = getAllEntries();
    if (entries.isEmpty) return 0;

    // Ordena por data
    entries.sort((a, b) => a.date.compareTo(b.date));

    int longestStreak = 0;
    int currentStreak = 0;
    DateTime? lastDate;

    for (final entry in entries) {
      if (entry.filledCount == 0) continue;

      if (lastDate == null) {
        currentStreak = 1;
      } else {
        final difference = entry.date.difference(lastDate).inDays;
        if (difference == 1) {
          currentStreak++;
        } else {
          currentStreak = 1;
        }
      }

      if (currentStreak > longestStreak) {
        longestStreak = currentStreak;
      }

      lastDate = entry.date;
    }

    return longestStreak;
  }

  /// Calcula média de preenchimento da semana
  double getWeeklyCompletionRate() {
    final entries = getEntriesForCurrentWeek();
    if (entries.isEmpty) return 0;

    final totalPossible = entries.length * 7; // 7 campos por dia
    final totalFilled = entries.fold(0, (sum, e) => sum + e.filledCount);
    
    return (totalFilled / totalPossible) * 100;
  }

  /// Retorna contagem de cada valor de um campo específico (para gráficos)
  Map<String, int> getFieldValueCounts(String fieldName, {int? lastDays}) {
    List<HabitEntry> entries;
    
    if (lastDays != null) {
      entries = getLastNDays(lastDays);
    } else {
      entries = getAllEntries();
    }

    final counts = <String, int>{};
    
    for (final entry in entries) {
      String? value;
      
      switch (fieldName) {
        case 'water':
          value = entry.water;
          break;
        case 'coffee':
          value = entry.coffee;
          break;
        case 'fasting':
          value = entry.fasting;
          break;
        case 'exercise':
          value = entry.exercise;
          break;
        case 'sleep':
          value = entry.sleep;
          break;
        case 'screenHygiene':
          value = entry.screenHygiene;
          break;
        case 'mood':
          value = entry.mood;
          break;
      }

      if (value != null) {
        counts[value] = (counts[value] ?? 0) + 1;
      }
    }

    return counts;
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  String _dateToId(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
