import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/achievement_provider.dart';
import '../../../shared/providers/stats_provider.dart';
import '../../../data/models/achievement.dart';
import '../widgets/achievement_card.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final stats = ref.watch(userStatsProvider);
    final progress = ref.watch(achievementProgressProvider);
    final allAchievements = ref.watch(allAchievementsProvider);

    final streakAchievements = allAchievements
        .where((a) => a.type == 'streak')
        .toList();
    final daysAchievements = allAchievements
        .where((a) => a.type == 'total_days')
        .toList();
    final pointsAchievements = allAchievements
        .where((a) => a.type == 'total_points')
        .toList();

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 330,
              floating: false,
              pinned: true,
              backgroundColor: colorScheme.surface,
              clipBehavior: Clip.antiAlias,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _HeaderSection(
                  stats: stats,
                  progress: progress,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Container(
                  color: colorScheme.surface,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: colorScheme.primary,
                    unselectedLabelColor: colorScheme.onSurface.withOpacity(0.5),
                    indicatorColor: colorScheme.primary,
                    indicatorWeight: 3,
                    labelPadding: EdgeInsets.zero,
                    tabs: const [
                      Tab(
                        icon: Icon(Icons.local_fire_department_rounded, size: 18),
                        text: 'Sequência',
                        iconMargin: EdgeInsets.only(bottom: 4),
                      ),
                      Tab(
                        icon: Icon(Icons.calendar_month_rounded, size: 18),
                        text: 'Dias',
                        iconMargin: EdgeInsets.only(bottom: 4),
                      ),
                      Tab(
                        icon: Icon(Icons.stars_rounded, size: 18),
                        text: 'Pontos',
                        iconMargin: EdgeInsets.only(bottom: 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _AchievementsList(
              achievements: streakAchievements,
              currentValue: stats.currentStreak,
              valueLabel: 'dias de sequência',
              icon: Icons.local_fire_department_rounded,
            ),
            _AchievementsList(
              achievements: daysAchievements,
              currentValue: stats.totalDays,
              valueLabel: 'dias registrados',
              icon: Icons.calendar_month_rounded,
            ),
            _AchievementsList(
              achievements: pointsAchievements,
              currentValue: stats.totalPoints,
              valueLabel: 'pontos',
              icon: Icons.stars_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final dynamic stats;
  final AchievementProgress progress;

  const _HeaderSection({
    required this.stats,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.primary.withOpacity(0.15),
            colorScheme.surface,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Conquistas',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ).animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: -0.2, end: 0),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _LevelBadge(
                      level: stats.level,
                      progress: stats.levelProgress,
                    ).animate()
                        .fadeIn(duration: 400.ms, delay: 100.ms)
                        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            stats.levelTitle,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Nível ${stats.level}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: stats.levelProgress,
                              minHeight: 6,
                              backgroundColor: colorScheme.primary.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stats.level >= 10
                                ? 'Nível máximo!'
                                : '${stats.pointsToNextLevel} pts para próximo nível',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurface.withOpacity(0.5),
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ).animate()
                          .fadeIn(duration: 400.ms, delay: 200.ms),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_rounded,
                      size: 18,
                      color: AppColors.goldBadge,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${progress.unlocked} de ${progress.total} conquistas',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                    ),
                  ],
                ),
              ).animate()
                  .fadeIn(duration: 400.ms, delay: 300.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final int level;
  final double progress;

  const _LevelBadge({
    required this.level,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 5,
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                _getLevelColor(level),
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _getLevelColor(level),
                  _getLevelColor(level).withOpacity(0.7),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _getLevelColor(level).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '$level',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getLevelColor(int level) {
    if (level >= 9) return AppColors.diamondBadge;
    if (level >= 7) return AppColors.platinumBadge;
    if (level >= 5) return AppColors.goldBadge;
    if (level >= 3) return AppColors.silverBadge;
    return AppColors.bronzeBadge;
  }
}

class _AchievementsList extends StatelessWidget {
  final List<Achievement> achievements;
  final int currentValue;
  final String valueLabel;
  final IconData icon;

  const _AchievementsList({
    required this.achievements,
    required this.currentValue,
    required this.valueLabel,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final sorted = List<Achievement>.from(achievements)
      ..sort((a, b) {
        if (a.isUnlocked && !b.isUnlocked) return -1;
        if (!a.isUnlocked && b.isUnlocked) return 1;
        return a.requiredValue.compareTo(b.requiredValue);
      });

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Text(
                    'Você tem ',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    '$currentValue',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    ' $valueLabel',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ).animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.1, end: 0),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final achievement = sorted[index];
                final progress = (currentValue / achievement.requiredValue)
                    .clamp(0.0, 1.0);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AchievementCard(
                    achievement: achievement,
                    progress: progress,
                    currentValue: currentValue,
                  ).animate()
                      .fadeIn(
                        duration: 300.ms,
                        delay: Duration(milliseconds: 50 * index),
                      )
                      .slideX(begin: 0.1, end: 0),
                );
              },
              childCount: sorted.length,
            ),
          ),
        ),

        const SliverToBoxAdapter(
          child: SizedBox(height: 24),
        ),
      ],
    );
  }
}
