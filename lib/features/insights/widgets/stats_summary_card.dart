import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/user_stats.dart';

class StatsSummaryCard extends StatelessWidget {
  final UserStats stats;
  final List entries;
  final int period;

  const StatsSummaryCard({
    super.key,
    required this.stats,
    required this.entries,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    final daysWithData = entries.where((e) => e.filledCount > 0).length;
    final completeDays = entries.where((e) => e.isComplete).length;
    final totalPoints = entries.fold<int>(0, (sum, e) => sum + (e.dailyPoints as int));
    final avgCompletion = entries.isEmpty
        ? 0.0
        : entries.map((e) => e.completionPercentage).reduce((a, b) => a + b) / entries.length;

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
        children: [
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.calendar_today_rounded,
                  label: 'Dias Registrados',
                  value: '$daysWithData',
                  subValue: 'de $period',
                  color: AppColors.primary,
                ),
              ),
              _VerticalDivider(),
              Expanded(
                child: _StatItem(
                  icon: Icons.check_circle_rounded,
                  label: 'Dias Completos',
                  value: '$completeDays',
                  subValue: '${((completeDays / period) * 100).toStringAsFixed(0)}%',
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.trending_up_rounded,
                  label: 'Média\nPreenchimento',
                  value: '${avgCompletion.toStringAsFixed(0)}%',
                  subValue: _getCompletionLabel(avgCompletion),
                  color: _getCompletionColor(avgCompletion),
                ),
              ),
              _VerticalDivider(),
              Expanded(
                child: _StatItem(
                  icon: Icons.stars_rounded,
                  label: 'Pontos no Período',
                  value: '$totalPoints',
                  subValue: 'pts',
                  color: AppColors.goldBadge,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getCompletionLabel(double avg) {
    if (avg >= 80) return 'Excelente!';
    if (avg >= 60) return 'Muito bom';
    if (avg >= 40) return 'Regular';
    return 'Pode melhorar';
  }

  Color _getCompletionColor(double avg) {
    if (avg >= 80) return AppColors.success;
    if (avg >= 60) return AppColors.primary;
    if (avg >= 40) return AppColors.warning;
    return AppColors.error;
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subValue;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.subValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
              const SizedBox(width: 4),
              Text(
                subValue,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 60,
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
    );
  }
}
