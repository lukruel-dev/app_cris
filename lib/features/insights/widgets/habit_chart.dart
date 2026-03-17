import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/habit_options.dart';

class HabitChart extends StatelessWidget {
  final HabitType type;
  final String fieldName;
  final List entries;

  const HabitChart({
    super.key,
    required this.type,
    required this.fieldName,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Contar valores
    final valueCounts = <String, int>{};
    int filledCount = 0;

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
      }

      if (value != null) {
        valueCounts[value] = (valueCounts[value] ?? 0) + 1;
        filledCount++;
      }
    }

    final fillRate = entries.isEmpty ? 0.0 : (filledCount / entries.length) * 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: type.color.withOpacity(0.2),
        ),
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
                  color: type.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(type.icon, color: type.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      'Preenchido em ${fillRate.toStringAsFixed(0)}% dos dias',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.5),
                          ),
                    ),
                  ],
                ),
              ),
              // Mini barra de progresso circular
              SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: fillRate / 100,
                      strokeWidth: 4,
                      backgroundColor: type.color.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(type.color),
                      strokeCap: StrokeCap.round,
                    ),
                    Text(
                      '${fillRate.toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (valueCounts.isNotEmpty) ...[
            const SizedBox(height: 16),

            // Barras horizontais
            ...valueCounts.entries.map((entry) {
              final percentage = (entry.value / filledCount) * 100;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _HorizontalBar(
                  label: _truncateLabel(entry.key),
                  count: entry.value,
                  percentage: percentage,
                  color: type.color,
                ),
              );
            }),
          ] else ...[
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Sem dados para este período',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.4),
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _truncateLabel(String label) {
    if (label.length > 20) {
      return '${label.substring(0, 18)}...';
    }
    return label;
  }
}

/// Barra horizontal
class _HorizontalBar extends StatelessWidget {
  final String label;
  final int count;
  final double percentage;
  final Color color;

  const _HorizontalBar({
    required this.label,
    required this.count,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '$count (${percentage.toStringAsFixed(0)}%)',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
