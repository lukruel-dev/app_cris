import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/habit_provider.dart';
import '../../../shared/providers/achievement_provider.dart';
import '../../../data/models/habit_options.dart';
import '../widgets/habit_card.dart';

class ChecklistScreen extends ConsumerStatefulWidget {
  final DateTime date;

  const ChecklistScreen({
    super.key,
    required this.date,
  });

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends ConsumerState<ChecklistScreen> {
  @override
  void initState() {
    super.initState();
    // Atualiza a data selecionada
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedDateProvider.notifier).state = widget.date;
    });
  }

  Future<void> _checkNewAchievements() async {
    final newAchievements = await ref.read(newAchievementsCheckerProvider.future);
    
    if (newAchievements.isNotEmpty && mounted) {
      for (final achievement in newAchievements) {
        _showAchievementDialog(achievement);
      }
    }
  }

  void _showAchievementDialog(achievement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(
              'Conquista Desbloqueada!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: achievement.tierColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                achievement.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: achievement.tierColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Incrível!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entry = ref.watch(currentEntryProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppDateUtils.formatFullDate(widget.date)),
        centerTitle: true,
        actions: [
          if (entry != null && entry.isComplete)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Completo',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: entry == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header com progresso
                  _ProgressHeader(entry: entry)
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: -0.2, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Seção: Hidratação & Alimentação
                  _SectionTitle(
                    title: 'Hidratação & Alimentação',
                    icon: Icons.restaurant_rounded,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 100.ms),
                  
                  const SizedBox(height: 12),
                  
                  HabitCard(
                    type: HabitType.water,
                    value: entry.water,
                    notes: entry.waterNotes,
                    onChanged: (value) => _updateField('water', value),
                    onNotesChanged: (notes) => _updateNotes('water', notes),
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 150.ms)
                      .slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 12),
                  
                  HabitCard(
                    type: HabitType.coffee,
                    value: entry.coffee,
                    notes: entry.coffeeNotes,
                    onChanged: (value) => _updateField('coffee', value),
                    onNotesChanged: (notes) => _updateNotes('coffee', notes),
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 200.ms)
                      .slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 12),
                  
                  HabitCard(
                    type: HabitType.fasting,
                    value: entry.fasting,
                    notes: entry.fastingNotes,
                    onChanged: (value) => _updateField('fasting', value),
                    onNotesChanged: (notes) => _updateNotes('fasting', notes),
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 250.ms)
                      .slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Seção: Atividade Física
                  _SectionTitle(
                    title: 'Atividade Física',
                    icon: Icons.fitness_center_rounded,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 300.ms),
                  
                  const SizedBox(height: 12),
                  
                  HabitCard(
                    type: HabitType.exercise,
                    value: entry.exercise,
                    notes: entry.exerciseNotes,
                    onChanged: (value) => _updateField('exercise', value),
                    onNotesChanged: (notes) => _updateNotes('exercise', notes),
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 350.ms)
                      .slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Seção: Sono & Descanso
                  _SectionTitle(
                    title: 'Sono & Descanso',
                    icon: Icons.bedtime_rounded,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 400.ms),
                  
                  const SizedBox(height: 12),
                  
                  HabitCard(
                    type: HabitType.sleep,
                    value: entry.sleep,
                    notes: entry.sleepNotes,
                    onChanged: (value) => _updateField('sleep', value),
                    onNotesChanged: (notes) => _updateNotes('sleep', notes),
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 450.ms)
                      .slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 12),
                  
                  HabitCard(
                    type: HabitType.screenHygiene,
                    value: entry.screenHygiene,
                    notes: entry.screenHygieneNotes,
                    onChanged: (value) => _updateField('screenHygiene', value),
                    onNotesChanged: (notes) => _updateNotes('screenHygiene', notes),
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 500.ms)
                      .slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Seção: Bem-estar
                  _SectionTitle(
                    title: 'Bem-estar',
                    icon: Icons.favorite_rounded,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 550.ms),
                  
                  const SizedBox(height: 12),
                  
                  HabitCard(
                    type: HabitType.mood,
                    value: entry.mood,
                    notes: entry.moodNotes,
                    onChanged: (value) => _updateField('mood', value),
                    onNotesChanged: (notes) => _updateNotes('mood', notes),
                    isMood: true,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 600.ms)
                      .slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 32),
                  
                  // Pontuação do dia
                  if (entry.dailyPoints > 0)
                    _DailyPointsCard(points: entry.dailyPoints)
                        .animate()
                        .fadeIn(duration: 300.ms, delay: 650.ms)
                        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Future<void> _updateField(String field, String? value) async {
    await ref.read(currentEntryProvider.notifier).updateField(field, value);
    _checkNewAchievements();
  }

  Future<void> _updateNotes(String field, String? notes) async {
    await ref.read(currentEntryProvider.notifier).updateNotes(field, notes);
  }
}

/// Header com progresso
class _ProgressHeader extends StatelessWidget {
  final dynamic entry;

  const _ProgressHeader({required this.entry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final percentage = entry.completionPercentage;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withOpacity(0.1),
            colorScheme.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Progresso circular
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: percentage / 100,
                  strokeWidth: 6,
                  backgroundColor: colorScheme.primary.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    '${percentage.toInt()}%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Informações
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getMessage(percentage),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${entry.filledCount} de ${entry.totalFields} hábitos preenchidos',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getMessage(double percentage) {
    if (percentage >= 100) return '🎉 Dia completo!';
    if (percentage >= 70) return '💪 Quase lá!';
    if (percentage >= 40) return '👍 Bom progresso!';
    if (percentage > 0) return '🚀 Continue assim!';
    return '📝 Vamos começar?';
  }
}

/// Título de seção
class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

/// Card de pontos do dia
class _DailyPointsCard extends StatelessWidget {
  final int points;

  const _DailyPointsCard({required this.points});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.stars_rounded,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pontuação do Dia',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
              ),
              Text(
                '+$points pontos',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
