import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/habit_entry.dart';
import '../../../data/models/habit_options.dart';
import '../../checklist/screens/checklist_screen.dart';

class DayDetailSheet extends StatelessWidget {
  final DateTime date;
  final HabitEntry? entry;

  const DayDetailSheet({
    super.key,
    required this.date,
    this.entry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasEntry = entry != null && entry!.filledCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Data
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppDateUtils.formatFullDate(date),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      if (hasEntry)
                        Row(
                          children: [
                            _StatusBadge(
                              percentage: entry!.completionPercentage,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${entry!.dailyPoints} pontos',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        )
                      else
                        Text(
                          date.isAfter(DateTime.now())
                              ? 'Dia futuro'
                              : 'Sem registros',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.5),
                              ),
                        ),
                    ],
                  ),
                ),
                
                // Botão de ação
                if (!date.isAfter(DateTime.now()))
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChecklistScreen(date: date),
                        ),
                      );
                    },
                    icon: Icon(
                      hasEntry ? Icons.edit_rounded : Icons.add_rounded,
                      size: 18,
                    ),
                    label: Text(hasEntry ? 'Editar' : 'Preencher'),
                  ),
              ],
            ),
          ),
          
          if (hasEntry) ...[
            const Divider(height: 1),
            
            // Lista de hábitos
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _HabitDetailRow(
                      icon: Icons.water_drop_rounded,
                      label: 'Água',
                      value: entry!.water,
                      notes: entry!.waterNotes,
                      color: AppColors.waterColor,
                    ),
                    _HabitDetailRow(
                      icon: Icons.coffee_rounded,
                      label: 'Café',
                      value: entry!.coffee,
                      notes: entry!.coffeeNotes,
                      color: AppColors.coffeeColor,
                    ),
                    _HabitDetailRow(
                      icon: Icons.timer_rounded,
                      label: 'Jejum',
                      value: entry!.fasting,
                      notes: entry!.fastingNotes,
                      color: AppColors.fastingColor,
                    ),
                    _HabitDetailRow(
                      icon: Icons.fitness_center_rounded,
                      label: 'Exercício',
                      value: entry!.exercise,
                      notes: entry!.exerciseNotes,
                      color: AppColors.exerciseColor,
                    ),
                    _HabitDetailRow(
                      icon: Icons.bedtime_rounded,
                      label: 'Sono',
                      value: entry!.sleep,
                      notes: entry!.sleepNotes,
                      color: AppColors.sleepColor,
                    ),
                    _HabitDetailRow(
                      icon: Icons.phone_android_rounded,
                      label: 'Higiene do Sono',
                      value: entry!.screenHygiene,
                      notes: entry!.screenHygieneNotes,
                      color: AppColors.screenColor,
                    ),
                    _HabitDetailRow(
                      icon: Icons.mood_rounded,
                      label: 'Humor',
                      value: entry!.mood,
                      notes: entry!.moodNotes,
                      color: AppColors.moodColor,
                      emoji: entry!.mood != null
                          ? HabitOptions.moodEmojis[entry!.mood]
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
          
          // Safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}

/// Badge de status
class _StatusBadge extends StatelessWidget {
  final double percentage;

  const _StatusBadge({required this.percentage});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    if (percentage >= 100) {
      color = AppColors.success;
      label = 'Completo';
    } else if (percentage >= 50) {
      color = AppColors.warning;
      label = '${percentage.toInt()}%';
    } else {
      color = AppColors.error;
      label = '${percentage.toInt()}%';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (percentage >= 100)
            Icon(Icons.check_circle, size: 12, color: color)
          else
            Icon(Icons.pie_chart, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

/// Linha de detalhe do hábito
class _HabitDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final String? notes;
  final Color color;
  final String? emoji;

  const _HabitDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.notes,
    required this.color,
    this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isFilled = value != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isFilled
            ? color.withOpacity(0.05)
            : colorScheme.onSurface.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFilled
              ? color.withOpacity(0.2)
              : colorScheme.onSurface.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          // Ícone ou emoji
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isFilled
                  ? color.withOpacity(0.1)
                  : colorScheme.onSurface.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: emoji != null
                  ? Text(emoji!, style: const TextStyle(fontSize: 20))
                  : Icon(
                      icon,
                      size: 20,
                      color: isFilled
                          ? color
                          : colorScheme.onSurface.withOpacity(0.3),
                    ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Label e valor
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  isFilled ? value! : 'Não preenchido',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: isFilled ? FontWeight.w600 : FontWeight.normal,
                        color: isFilled
                            ? colorScheme.onSurface
                            : colorScheme.onSurface.withOpacity(0.4),
                      ),
                ),
                if (notes != null && notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    notes!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.5),
                          fontStyle: FontStyle.italic,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          
          // Status
          if (isFilled)
            Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: color,
            )
          else
            Icon(
              Icons.circle_outlined,
              size: 20,
              color: colorScheme.onSurface.withOpacity(0.2),
            ),
        ],
      ),
    );
  }
}
