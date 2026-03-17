import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/habit_provider.dart';
import '../../../shared/providers/stats_provider.dart';
import '../../../data/models/habit_options.dart';
import '../widgets/stats_summary_card.dart';
import '../widgets/habit_chart.dart';
import '../widgets/mood_chart.dart';
import '../widgets/period_selector.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  int _selectedPeriod = 7;

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(userStatsProvider);
    final repository = ref.watch(habitRepositoryProvider);
    final entries = repository.getLastNDays(_selectedPeriod);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        centerTitle: true,
      ),
      body: entries.isEmpty
          ? _buildEmptyState(context)
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PeriodSelector(
                    selectedPeriod: _selectedPeriod,
                    onPeriodChanged: (period) {
                      setState(() => _selectedPeriod = period);
                    },
                  ).animate()
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: -0.2, end: 0),

                  const SizedBox(height: 20),

                  StatsSummaryCard(
                    stats: stats,
                    entries: entries,
                    period: _selectedPeriod,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 100.ms)
                      .slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 24),

                  _SectionTitle(
                    title: 'Distribuição por Hábito',
                    subtitle: 'Últimos $_selectedPeriod dias',
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 200.ms),

                  const SizedBox(height: 12),

                  _buildHabitCharts(context, entries),

                  const SizedBox(height: 24),

                  _SectionTitle(
                    title: 'Análise de Humor',
                    subtitle: 'Como você se sentiu',
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 400.ms),

                  const SizedBox(height: 12),

                  MoodChart(
                    entries: entries,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 450.ms)
                      .slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 24),

                  _SectionTitle(
                    title: 'Tendências',
                    subtitle: 'Seu progresso ao longo do tempo',
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 500.ms),

                  const SizedBox(height: 12),

                  _TrendChart(
                    entries: entries,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 550.ms)
                      .slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 24),

                  _AutoInsights(
                    entries: entries,
                    stats: stats,
                  ).animate()
                      .fadeIn(duration: 300.ms, delay: 600.ms)
                      .slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insights_rounded,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'Sem dados ainda',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Comece a registrar seus hábitos para ver insights personalizados aqui.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitCharts(BuildContext context, List entries) {
    final habits = [
      (HabitType.water, 'water'),
      (HabitType.coffee, 'coffee'),
      (HabitType.fasting, 'fasting'),
      (HabitType.exercise, 'exercise'),
      (HabitType.sleep, 'sleep'),
      (HabitType.screenHygiene, 'screenHygiene'),
    ];

    return Column(
      children: habits.asMap().entries.map((entry) {
        final index = entry.key;
        final habit = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: HabitChart(
            type: habit.$1,
            fieldName: habit.$2,
            entries: entries,
          ).animate()
              .fadeIn(
                duration: 300.ms,
                delay: Duration(milliseconds: 250 + (index * 50)),
              )
              .slideX(begin: 0.1, end: 0),
        );
      }).toList(),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
        ),
      ],
    );
  }
}

class _TrendChart extends StatelessWidget {
  final List entries;

  const _TrendChart({required this.entries});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final dailyCompletion = entries.map((e) => e.completionPercentage).toList();

    if (dailyCompletion.isEmpty) {
      return const SizedBox.shrink();
    }

    const maxValue = 100.0;
    final average = dailyCompletion.reduce((a, b) => a + b) / dailyCompletion.length;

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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Taxa de Preenchimento',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getAverageColor(average).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Média: ${average.toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: _getAverageColor(average),
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(
                dailyCompletion.length.clamp(0, 14),
                (index) {
                  final value = dailyCompletion[index];
                  final height = (value / maxValue) * 100;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Tooltip(
                            message: '${value.toStringAsFixed(0)}%',
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 300 + (index * 50)),
                              height: height.clamp(4.0, 100.0),
                              decoration: BoxDecoration(
                                color: _getBarColor(value),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mais antigo',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.4),
                    ),
              ),
              Text(
                'Mais recente',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.4),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getBarColor(double value) {
    if (value >= 80) return AppColors.success;
    if (value >= 50) return AppColors.warning;
    if (value > 0) return AppColors.error.withOpacity(0.7);
    return Colors.grey.withOpacity(0.3);
  }

  Color _getAverageColor(double average) {
    if (average >= 80) return AppColors.success;
    if (average >= 50) return AppColors.warning;
    return AppColors.error;
  }
}

class _AutoInsights extends StatelessWidget {
  final List entries;
  final dynamic stats;

  const _AutoInsights({
    required this.entries,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final insights = _generateInsights();

    if (insights.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.1),
            Theme.of(context).colorScheme.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Insights para você',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...insights.map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _InsightItem(
                  icon: insight['icon'] as IconData,
                  text: insight['text'] as String,
                  color: insight['color'] as Color,
                ),
              )),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _generateInsights() {
    final insights = <Map<String, dynamic>>[];

    if (entries.isEmpty) return insights;

    if (stats.currentStreak >= 7) {
      insights.add({
        'icon': Icons.local_fire_department_rounded,
        'text': '🔥 Incrível! Você está em uma sequência de ${stats.currentStreak} dias!',
        'color': Colors.orange,
      });
    } else if (stats.currentStreak >= 3) {
      insights.add({
        'icon': Icons.trending_up_rounded,
        'text': '📈 Boa! ${stats.currentStreak} dias seguidos. Continue assim!',
        'color': AppColors.success,
      });
    }

    final avgCompletion = entries.map((e) => e.completionPercentage).reduce((a, b) => a + b) / entries.length;
    
    if (avgCompletion >= 80) {
      insights.add({
        'icon': Icons.star_rounded,
        'text': '⭐ Sua consistência está excelente (${avgCompletion.toStringAsFixed(0)}%)!',
        'color': AppColors.goldBadge,
      });
    } else if (avgCompletion < 50) {
      insights.add({
        'icon': Icons.tips_and_updates_rounded,
        'text': '💡 Tente preencher pelo menos 50% dos hábitos diariamente.',
        'color': AppColors.warning,
      });
    }

    final habitCounts = <String, int>{};
    for (final entry in entries) {
      if (entry.water != null) habitCounts['Água'] = (habitCounts['Água'] ?? 0) + 1;
      if (entry.coffee != null) habitCounts['Café'] = (habitCounts['Café'] ?? 0) + 1;
      if (entry.exercise != null) habitCounts['Exercício'] = (habitCounts['Exercício'] ?? 0) + 1;
      if (entry.sleep != null) habitCounts['Sono'] = (habitCounts['Sono'] ?? 0) + 1;
    }

    if (habitCounts.isNotEmpty) {
      final bestHabit = habitCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
      final percentage = (bestHabit.value / entries.length * 100).toStringAsFixed(0);
      
      insights.add({
        'icon': Icons.emoji_events_rounded,
        'text': '🏆 Seu hábito mais consistente é "${bestHabit.key}" ($percentage%).',
        'color': AppColors.primary,
      });
    }

    if (stats.totalPoints >= 1000) {
      insights.add({
        'icon': Icons.stars_rounded,
        'text': '✨ Você já acumulou ${stats.totalPoints} pontos! Continue assim!',
        'color': AppColors.primary,
      });
    }

    return insights.take(4).toList();
  }
}

class _InsightItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InsightItem({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.4,
                ),
          ),
        ),
      ],
    );
  }
}
