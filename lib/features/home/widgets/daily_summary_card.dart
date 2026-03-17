import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/habit_provider.dart';
import '../../../data/models/habit_options.dart';

class DailySummaryCard extends ConsumerWidget {
  const DailySummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(currentEntryProvider);
    final colorScheme = Theme.of(context).colorScheme;

    if (entry == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final completionRate = entry.completionPercentage;
    final filledCount = entry.filledCount;
    final totalFields = entry.totalFields;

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
          // Header com progresso
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preenchido',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$filledCount de $totalFields',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              _CircularProgress(
                percentage: completionRate,
                size: 56,
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          
          // Grid de hábitos
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HabitChip(
                type: HabitType.water,
                value: entry.water,
              ),
              _HabitChip(
                type: HabitType.coffee,
                value: entry.coffee,
              ),
              _HabitChip(
                type: HabitType.fasting,
                value: entry.fasting,
              ),
              _HabitChip(
                type: HabitType.exercise,
                value: entry.exercise,
              ),
              _HabitChip(
                type: HabitType.sleep,
                value: entry.sleep,
              ),
              _HabitChip(
                type: HabitType.screenHygiene,
                value: entry.screenHygiene,
              ),
              _HabitChip(
                type: HabitType.mood,
                value: entry.mood,
                showEmoji: true,
              ),
            ],
          ),
          
          // Pontos do dia
          if (entry.dailyPoints > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.stars_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '+${entry.dailyPoints} pontos hoje',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Progresso circular
class _CircularProgress extends StatelessWidget {
  final double percentage;
  final double size;

  const _CircularProgress({
    required this.percentage,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    Color getColor() {
      if (percentage >= 100) return AppColors.success;
      if (percentage >= 50) return AppColors.warning;
      if (percentage > 0) return AppColors.error;
      return colorScheme.onSurface.withOpacity(0.2);
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: percentage / 100,
            strokeWidth: 6,
            backgroundColor: colorScheme.onSurface.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(getColor()),
            strokeCap: StrokeCap.round,
          ),
          Center(
            child: percentage >= 100
                ? Icon(
                    Icons.check_rounded,
                    color: getColor(),
                    size: size * 0.5,
                  )
                : Text(
                    '${percentage.toInt()}%',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: getColor(),
                        ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Chip de hábito individual
class _HabitChip extends StatelessWidget {
  final HabitType type;
  final String? value;
  final bool showEmoji;

  const _HabitChip({
    required this.type,
    required this.value,
    this.showEmoji = false,
  });

  @override
  Widget build(BuildContext context) {
    final isFilled = value != null;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isFilled
            ? type.color.withOpacity(0.15)
            : colorScheme.onSurface.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isFilled
              ? type.color.withOpacity(0.3)
              : colorScheme.onSurface.withOpacity(0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showEmoji && value != null)
            Text(
              HabitOptions.moodEmojis[value] ?? '😐',
              style: const TextStyle(fontSize: 14),
            )
          else
            Icon(
              type.icon,
              size: 14,
              color: isFilled ? type.color : colorScheme.onSurface.withOpacity(0.4),
            ),
          const SizedBox(width: 6),
          Text(
            isFilled ? _truncateValue(value!) : type.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isFilled
                      ? type.color
                      : colorScheme.onSurface.withOpacity(0.4),
                  fontWeight: isFilled ? FontWeight.w600 : FontWeight.normal,
                ),
          ),
          if (isFilled) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.check_circle_rounded,
              size: 12,
              color: type.color,
            ),
          ],
        ],
      ),
    );
  }

  String _truncateValue(String value) {
    if (value.length > 12) {
      return '${value.substring(0, 10)}...';
    }
    return value;
  }
}
