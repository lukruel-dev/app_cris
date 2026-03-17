import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/habit_provider.dart';
import '../../../shared/providers/stats_provider.dart';
import '../../../shared/providers/achievement_provider.dart';
import '../widgets/date_navigator.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/streak_card.dart';
import '../widgets/weekly_progress_card.dart';
import '../../checklist/screens/checklist_screen.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../insights/screens/insights_screen.dart';
import '../../achievements/screens/achievements_screen.dart';
import '../../settings/screens/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    _HomeContent(),
    CalendarScreen(),
    InsightsScreen(),
    AchievementsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAchievements();
    });
  }

  Future<void> _checkAchievements() async {
    final newAchievements = await ref.read(newAchievementsCheckerProvider.future);
    
    if (newAchievements.isNotEmpty && mounted) {
      for (final achievement in newAchievements) {
        _showAchievementUnlocked(achievement);
      }
    }
  }

  void _showAchievementUnlocked(achievement) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.emoji_events, color: achievement.tierColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '🎉 Conquista Desbloqueada!',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(achievement.title),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        backgroundColor: Theme.of(context).cardTheme.color,
        indicatorColor: colorScheme.primary.withOpacity(0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendário',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: 'Conquistas',
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final stats = ref.watch(userStatsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        centerTitle: false, // Força alinhamento à esquerda
        title: Text(
          'Meus Hábitos Diários',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subtítulo (sem espaço extra acima)
                Text(
                  'Acompanhe seu progresso e conquistas!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
                
                const SizedBox(height: 16),
                
                const DateNavigator()
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: -0.2, end: 0),
                
                const SizedBox(height: 20),
                
                // Cards em coluna (um abaixo do outro)
                StreakCard(
                  currentStreak: stats.currentStreak,
                  longestStreak: stats.longestStreak,
                ).animate()
                    .fadeIn(duration: 400.ms, delay: 100.ms)
                    .slideX(begin: -0.2, end: 0),
                
                const SizedBox(height: 12),
                
                _PointsCard(
                  totalPoints: stats.totalPoints,
                  level: stats.level,
                  levelTitle: stats.levelTitle,
                ).animate()
                    .fadeIn(duration: 400.ms, delay: 150.ms)
                    .slideX(begin: 0.2, end: 0),
                
                const SizedBox(height: 16),
                
                WeeklyProgressCard(
                  completionRate: stats.weeklyCompletionRate,
                ).animate()
                    .fadeIn(duration: 400.ms, delay: 200.ms)
                    .slideY(begin: 0.2, end: 0),
                
                const SizedBox(height: 24),
                
                Text(
                  'Checklist do Dia',
                  style: Theme.of(context).textTheme.headlineSmall,
                ).animate()
                    .fadeIn(duration: 400.ms, delay: 250.ms),
                
                const SizedBox(height: 12),
                
                const DailySummaryCard()
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 300.ms)
                    .slideY(begin: 0.2, end: 0),
                
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChecklistScreen(date: selectedDate),
            ),
          );
        },
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Preencher'),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ).animate()
          .fadeIn(duration: 400.ms, delay: 400.ms)
          .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
    );
  }
}



class _PointsCard extends StatelessWidget {
  final int totalPoints;
  final int level;
  final String levelTitle;

  const _PointsCard({
    required this.totalPoints,
    required this.level,
    required this.levelTitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.primaryDark.withOpacity(0.3), AppColors.primaryDark.withOpacity(0.1)]
              : [AppColors.primary.withOpacity(0.1), AppColors.primaryLight.withOpacity(0.05)],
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
          // Ícone e título
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.stars_rounded,
                  color: colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pontos',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                    ),
                    Text(
                      totalPoints.toString(),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Nível
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Nível $level',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  levelTitle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary.withOpacity(0.8),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
