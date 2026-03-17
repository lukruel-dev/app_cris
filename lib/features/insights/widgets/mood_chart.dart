import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/habit_options.dart';

class MoodChart extends StatelessWidget {
  final List entries;

  const MoodChart({
    super.key,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Contar humores
    final moodCounts = <String, int>{};
    int totalMoods = 0;

    for (final entry in entries) {
      if (entry.mood != null) {
        moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
        totalMoods++;
      }
    }

    // Ordenar por contagem
    final sortedMoods = moodCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Encontrar humor mais frequente
    final topMood = sortedMoods.isNotEmpty ? sortedMoods.first.key : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.moodColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('😊', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Registro de Humor',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '$totalMoods registros no período',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.5),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (sortedMoods.isEmpty) ...[
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.sentiment_neutral_rounded,
                    size: 48,
                    color: colorScheme.onSurface.withOpacity(0.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nenhum humor registrado',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.5),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            const SizedBox(height: 20),

            // Humor mais frequente
            if (topMood != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      (AppColors.moodColors[topMood] ?? AppColors.moodColor).withOpacity(0.2),
                      (AppColors.moodColors[topMood] ?? AppColors.moodColor).withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      HabitOptions.moodEmojis[topMood] ?? '😐',
                      style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Humor mais frequente',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                        ),
                        Text(
                          topMood,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.moodColors[topMood] ?? AppColors.moodColor,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Grid de humores
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sortedMoods.map((entry) {
                final mood = entry.key;
                final count = entry.value;
                final percentage = (count / totalMoods) * 100;
                final emoji = HabitOptions.moodEmojis[mood] ?? '😐';
                final color = AppColors.moodColors[mood] ?? AppColors.moodColor;

                return _MoodChip(
                  emoji: emoji,
                  label: mood,
                  count: count,
                  percentage: percentage,
                  color: color,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Chip de humor
class _MoodChip extends StatelessWidget {
  final String emoji;
  final String label;
  final int count;
  final double percentage;
  final Color color;

  const _MoodChip({
    required this.emoji,
    required this.label,
    required this.count,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
              ),
              Text(
                '$count (${percentage.toStringAsFixed(0)}%)',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
