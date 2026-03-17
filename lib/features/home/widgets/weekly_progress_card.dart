import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/habit_provider.dart';
import '../../../data/models/habit_entry.dart';

class WeeklyProgressCard extends ConsumerWidget {
  final double completionRate;

  const WeeklyProgressCard({
    super.key,
    required this.completionRate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekEntries = ref.watch(weekEntriesProvider);
    final colorScheme = Theme.of(context).colorScheme;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progresso Semanal',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getProgressColor(completionRate).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${completionRate.toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: _getProgressColor(completionRate),
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Barra de Progresso
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: completionRate / 100,
              minHeight: 10,
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                _getProgressColor(completionRate),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Dias da Semana
          _WeekDaysRow(weekEntries: weekEntries),
        ],
      ),
    );
  }

  Color _getProgressColor(double rate) {
    if (rate >= 80) return AppColors.success;
    if (rate >= 50) return AppColors.warning;
    return AppColors.error;
  }
}

class _WeekDaysRow extends StatelessWidget {
  final List<HabitEntry> weekEntries;

  const _WeekDaysRow({required this.weekEntries});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekDays = AppDateUtils.getWeekDays(now);
    final weekDayLabels = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (index) {
        final date = weekDays[index];
        final isToday = AppDateUtils.isToday(date);
        final isFuture = date.isAfter(now);
        
        // Encontra o entry para este dia
        final entry = weekEntries.where(
          (e) => AppDateUtils.isSameDay(e.date, date)
        ).firstOrNull;
        
        final completionRate = entry?.completionPercentage ?? 0;
        
        return _WeekDayIndicator(
          label: weekDayLabels[index],
          isToday: isToday,
          isFuture: isFuture,
          completionRate: completionRate,
        );
      }),
    );
  }
}

class _WeekDayIndicator extends StatelessWidget {
  final String label;
  final bool isToday;
  final bool isFuture;
  final double completionRate;

  const _WeekDayIndicator({
    required this.label,
    required this.isToday,
    required this.isFuture,
    required this.completionRate,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    Color getIndicatorColor() {
      if (isFuture) return colorScheme.onSurface.withOpacity(0.1);
      if (completionRate == 0) return colorScheme.onSurface.withOpacity(0.2);
      if (completionRate >= 100) return AppColors.success;
      if (completionRate >= 50) return AppColors.warning;
      return AppColors.error.withOpacity(0.7);
    }

    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isToday
                    ? colorScheme.primary
                    : colorScheme.onSurface.withOpacity(0.5),
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: getIndicatorColor(),
            shape: BoxShape.circle,
            border: isToday
                ? Border.all(color: colorScheme.primary, width: 2)
                : null,
          ),
          child: Center(
            child: isFuture
                ? null
                : completionRate >= 100
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                    : completionRate > 0
                        ? Text(
                            '${completionRate.toInt()}',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                          )
                        : null,
          ),
        ),
      ],
    );
  }
}
