import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/habit_entry.dart';

class CalendarDayCell extends StatelessWidget {
  final DateTime day;
  final HabitEntry? entry;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final bool isFuture;

  const CalendarDayCell({
    super.key,
    required this.day,
    this.entry,
    this.isSelected = false,
    this.isToday = false,
    this.isOutside = false,
    this.isFuture = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasEntry = entry != null && entry!.filledCount > 0;
    final completionRate = entry?.completionPercentage ?? 0;

    // Determina as cores
    Color backgroundColor;
    Color textColor;
    Color? borderColor;
    
    if (isOutside) {
      backgroundColor = Colors.transparent;
      textColor = colorScheme.onSurface.withOpacity(0.3);
    } else if (isSelected) {
      backgroundColor = colorScheme.primary;
      textColor = Colors.white;
      borderColor = colorScheme.primary;
    } else if (isToday) {
      backgroundColor = colorScheme.primary.withOpacity(0.1);
      textColor = colorScheme.primary;
      borderColor = colorScheme.primary;
    } else if (isFuture) {
      backgroundColor = Colors.transparent;
      textColor = colorScheme.onSurface.withOpacity(0.4);
    } else if (hasEntry) {
      backgroundColor = _getCompletionColor(completionRate).withOpacity(0.15);
      textColor = colorScheme.onSurface;
    } else {
      backgroundColor = Colors.transparent;
      textColor = colorScheme.onSurface;
    }

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: borderColor != null
            ? Border.all(color: borderColor, width: 2)
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Número do dia
          Text(
            '${day.day}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
                ),
          ),
          
          // Indicador de progresso (bolinha pequena)
          if (hasEntry && !isSelected && !isOutside)
            Positioned(
              bottom: 4,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _getCompletionColor(completionRate),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          
          // Indicador de completo (check)
          if (hasEntry && completionRate >= 100 && !isSelected && !isOutside)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                padding: const EdgeInsets.all(1),
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 8,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getCompletionColor(double percentage) {
    if (percentage >= 100) return AppColors.success;
    if (percentage >= 50) return AppColors.warning;
    if (percentage > 0) return AppColors.error.withOpacity(0.7);
    return Colors.transparent;
  }
}
