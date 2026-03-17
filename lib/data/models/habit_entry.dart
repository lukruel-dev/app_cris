import 'package:hive/hive.dart';

part 'habit_entry.g.dart';

@HiveType(typeId: 0)
class HabitEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  String? water;

  @HiveField(3)
  String? coffee;

  @HiveField(4)
  String? fasting;

  @HiveField(5)
  String? exercise;

  @HiveField(6)
  String? sleep;

  @HiveField(7)
  String? screenHygiene;

  @HiveField(8)
  String? mood;

  @HiveField(9)
  String? waterNotes;

  @HiveField(10)
  String? coffeeNotes;

  @HiveField(11)
  String? fastingNotes;

  @HiveField(12)
  String? exerciseNotes;

  @HiveField(13)
  String? sleepNotes;

  @HiveField(14)
  String? screenHygieneNotes;

  @HiveField(15)
  String? moodNotes;

  @HiveField(16)
  final DateTime createdAt;

  @HiveField(17)
  DateTime updatedAt;

  HabitEntry({
    required this.id,
    required this.date,
    this.water,
    this.coffee,
    this.fasting,
    this.exercise,
    this.sleep,
    this.screenHygiene,
    this.mood,
    this.waterNotes,
    this.coffeeNotes,
    this.fastingNotes,
    this.exerciseNotes,
    this.sleepNotes,
    this.screenHygieneNotes,
    this.moodNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  // ═══════════════════════════════════════════════════════════════
  // FACTORY PARA CRIAR NOVA ENTRADA
  // ═══════════════════════════════════════════════════════════════
  factory HabitEntry.create(DateTime date) {
    final now = DateTime.now();
    return HabitEntry(
      id: '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      date: DateTime(date.year, date.month, date.day),
      createdAt: now,
      updatedAt: now,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CÁLCULO DE PONTUAÇÃO
  // ═══════════════════════════════════════════════════════════════
  int get filledCount {
    int count = 0;
    if (water != null) count++;
    if (coffee != null) count++;
    if (fasting != null) count++;
    if (exercise != null) count++;
    if (sleep != null) count++;
    if (screenHygiene != null) count++;
    if (mood != null) count++;
    return count;
  }

  int get totalFields => 7;

  double get completionPercentage => (filledCount / totalFields) * 100;

  bool get isComplete => filledCount == totalFields;

  int get dailyPoints {
    int points = 0;

    // Pontos base por preenchimento (10 pontos cada)
    points += filledCount * 10;

    // Pontos bônus por boas escolhas
    points += _getWaterBonus();
    points += _getCoffeeBonus();
    points += _getFastingBonus();
    points += _getExerciseBonus();
    points += _getSleepBonus();
    points += _getScreenHygieneBonus();
    points += _getMoodBonus();

    // Bônus por completar todos os campos
    if (isComplete) points += 20;

    return points;
  }

  int _getWaterBonus() {
    switch (water) {
      case 'Mais de 3L': return 15;
      case '2L a 3L': return 10;
      case '1L a 2L': return 5;
      default: return 0;
    }
  }

  int _getCoffeeBonus() {
    switch (coffee) {
      case 'Nenhum': return 10;
      case '1-2 xícaras': return 5;
      default: return 0;
    }
  }

  int _getFastingBonus() {
    switch (fasting) {
      case '18h+': return 15;
      case '16h': return 12;
      case '14h': return 8;
      case '12h': return 5;
      default: return 0;
    }
  }

  int _getExerciseBonus() {
    switch (exercise) {
      case '1h30+': return 20;
      case '1h': return 15;
      case '30min': return 10;
      case '15min': return 5;
      default: return 0;
    }
  }

  int _getSleepBonus() {
    switch (sleep) {
      case '7h-8h': return 15;
      case 'Mais de 8h': return 10;
      case '6h-7h': return 5;
      default: return 0;
    }
  }

  int _getScreenHygieneBonus() {
    switch (screenHygiene) {
      case '2h+ antes': return 15;
      case '1h antes': return 10;
      case '30min antes': return 5;
      default: return 0;
    }
  }

  int _getMoodBonus() {
    switch (mood) {
      case 'Feliz':
      case 'Animado':
      case 'Motivado':
        return 10;
      case 'Calmo':
        return 5;
      default:
        return 0;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // COPY WITH
  // ═══════════════════════════════════════════════════════════════
  HabitEntry copyWith({
    String? water,
    String? coffee,
    String? fasting,
    String? exercise,
    String? sleep,
    String? screenHygiene,
    String? mood,
    String? waterNotes,
    String? coffeeNotes,
    String? fastingNotes,
    String? exerciseNotes,
    String? sleepNotes,
    String? screenHygieneNotes,
    String? moodNotes,
  }) {
    return HabitEntry(
      id: id,
      date: date,
      water: water ?? this.water,
      coffee: coffee ?? this.coffee,
      fasting: fasting ?? this.fasting,
      exercise: exercise ?? this.exercise,
      sleep: sleep ?? this.sleep,
      screenHygiene: screenHygiene ?? this.screenHygiene,
      mood: mood ?? this.mood,
      waterNotes: waterNotes ?? this.waterNotes,
      coffeeNotes: coffeeNotes ?? this.coffeeNotes,
      fastingNotes: fastingNotes ?? this.fastingNotes,
      exerciseNotes: exerciseNotes ?? this.exerciseNotes,
      sleepNotes: sleepNotes ?? this.sleepNotes,
      screenHygieneNotes: screenHygieneNotes ?? this.screenHygieneNotes,
      moodNotes: moodNotes ?? this.moodNotes,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TO/FROM JSON (para Firebase)
  // ═══════════════════════════════════════════════════════════════
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'water': water,
      'coffee': coffee,
      'fasting': fasting,
      'exercise': exercise,
      'sleep': sleep,
      'screenHygiene': screenHygiene,
      'mood': mood,
      'waterNotes': waterNotes,
      'coffeeNotes': coffeeNotes,
      'fastingNotes': fastingNotes,
      'exerciseNotes': exerciseNotes,
      'sleepNotes': sleepNotes,
      'screenHygieneNotes': screenHygieneNotes,
      'moodNotes': moodNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory HabitEntry.fromJson(Map<String, dynamic> json) {
    return HabitEntry(
      id: json['id'],
      date: DateTime.parse(json['date']),
      water: json['water'],
      coffee: json['coffee'],
      fasting: json['fasting'],
      exercise: json['exercise'],
      sleep: json['sleep'],
      screenHygiene: json['screenHygiene'],
      mood: json['mood'],
      waterNotes: json['waterNotes'],
      coffeeNotes: json['coffeeNotes'],
      fastingNotes: json['fastingNotes'],
      exerciseNotes: json['exerciseNotes'],
      sleepNotes: json['sleepNotes'],
      screenHygieneNotes: json['screenHygieneNotes'],
      moodNotes: json['moodNotes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
