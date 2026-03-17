import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/habit_entry.dart';
import '../../data/repositories/habit_repository.dart';

/// Provider do repositório de hábitos
final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository();
});

/// Provider da data selecionada atualmente
final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

/// Provider do registro do dia selecionado
final currentEntryProvider = StateNotifierProvider<CurrentEntryNotifier, HabitEntry?>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  return CurrentEntryNotifier(repository, selectedDate);
});

class CurrentEntryNotifier extends StateNotifier<HabitEntry?> {
  final HabitRepository _repository;
  final DateTime _selectedDate;

  CurrentEntryNotifier(this._repository, this._selectedDate) : super(null) {
    _loadEntry();
  }

  void _loadEntry() {
    state = _repository.getOrCreateEntry(_selectedDate);
  }

  /// Atualiza um campo do hábito
  Future<void> updateField(String fieldName, String? value) async {
    if (state == null) return;

    HabitEntry updated;
    
    switch (fieldName) {
      case 'water':
        updated = state!.copyWith(water: value);
        break;
      case 'coffee':
        updated = state!.copyWith(coffee: value);
        break;
      case 'fasting':
        updated = state!.copyWith(fasting: value);
        break;
      case 'exercise':
        updated = state!.copyWith(exercise: value);
        break;
      case 'sleep':
        updated = state!.copyWith(sleep: value);
        break;
      case 'screenHygiene':
        updated = state!.copyWith(screenHygiene: value);
        break;
      case 'mood':
        updated = state!.copyWith(mood: value);
        break;
      default:
        return;
    }

    await _repository.saveEntry(updated);
    state = updated;
  }

  /// Atualiza as observações de um campo
  Future<void> updateNotes(String fieldName, String? notes) async {
    if (state == null) return;

    HabitEntry updated;
    
    switch (fieldName) {
      case 'water':
        updated = state!.copyWith(waterNotes: notes);
        break;
      case 'coffee':
        updated = state!.copyWith(coffeeNotes: notes);
        break;
      case 'fasting':
        updated = state!.copyWith(fastingNotes: notes);
        break;
      case 'exercise':
        updated = state!.copyWith(exerciseNotes: notes);
        break;
      case 'sleep':
        updated = state!.copyWith(sleepNotes: notes);
        break;
      case 'screenHygiene':
        updated = state!.copyWith(screenHygieneNotes: notes);
        break;
      case 'mood':
        updated = state!.copyWith(moodNotes: notes);
        break;
      default:
        return;
    }

    await _repository.saveEntry(updated);
    state = updated;
  }

  /// Recarrega o registro atual
  void refresh() {
    _loadEntry();
  }
}

/// Provider para todos os registros (usado no calendário)
final allEntriesProvider = Provider<List<HabitEntry>>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  return repository.getAllEntries();
});

/// Provider para registros do mês selecionado
final monthEntriesProvider = Provider.family<List<HabitEntry>, DateTime>((ref, month) {
  final repository = ref.watch(habitRepositoryProvider);
  return repository.getEntriesForMonth(month.year, month.month);
});

/// Provider para registros da semana atual
final weekEntriesProvider = Provider<List<HabitEntry>>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  return repository.getEntriesForCurrentWeek();
});
