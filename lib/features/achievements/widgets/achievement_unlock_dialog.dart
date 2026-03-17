import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../data/models/achievement.dart';

class AchievementUnlockDialog extends StatelessWidget {
  final Achievement achievement;

  const AchievementUnlockDialog({
    super.key,
    required this.achievement,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              achievement.tierColor.withOpacity(0.15),
              Theme.of(context).dialogBackgroundColor,
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Badge animado
            _AnimatedBadge(achievement: achievement)
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(
                  duration: 2000.ms,
                  color: achievement.tierColor.withOpacity(0.3),
                ),

            const SizedBox(height: 24),

            // Tier
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: achievement.tierColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getTierLabel(achievement.tier),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: achievement.tierColor,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, delay: 200.ms)
                .scale(
                    begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),

            const SizedBox(height: 16),

            // Título
            Text(
              achievement.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 300.ms, delay: 300.ms),

            const SizedBox(height: 8),

            // Descrição
            Text(
              achievement.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 300.ms, delay: 400.ms),

            const SizedBox(height: 16),

            // Data de desbloqueio
            if (achievement.unlockedAt != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Conquistado em ${_formatDate(achievement.unlockedAt!)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms, delay: 500.ms),

            const SizedBox(height: 24),

            // Botão fechar
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: achievement.tierColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Incrível!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, delay: 600.ms)
                .slideY(begin: 0.2, end: 0),
          ],
        ),
      ),
    );
  }

  String _getTierLabel(String tier) {
    switch (tier) {
      case 'bronze':
        return '🥉 BRONZE';
      case 'silver':
        return '🥈 PRATA';
      case 'gold':
        return '🥇 OURO';
      case 'platinum':
        return '💎 PLATINA';
      case 'diamond':
        return '💠 DIAMANTE';
      default:
        return tier.toUpperCase();
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

/// Badge animado
class _AnimatedBadge extends StatelessWidget {
  final Achievement achievement;

  const _AnimatedBadge({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            achievement.tierColor,
            achievement.tierColor.withOpacity(0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: achievement.tierColor.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          _getIcon(achievement.iconName),
          size: 48,
          color: Colors.white,
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1, 1),
          curve: Curves.elasticOut,
          duration: 600.ms,
        );
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'footprints':
        return LucideIcons.footprints;
      case 'calendar_check':
        return LucideIcons.calendarCheck;
      case 'target':
        return LucideIcons.target;
      case 'crown':
        return LucideIcons.crown;
      case 'gem':
        return LucideIcons.gem;
      case 'compass':
        return LucideIcons.compass;
      case 'award':
        return LucideIcons.award;
      case 'medal':
        return LucideIcons.medal;
      case 'shield':
        return LucideIcons.shield;
      case 'star':
        return LucideIcons.star;
      case 'stars':
        return LucideIcons.sparkles;
      case 'trophy':
        return LucideIcons.trophy;
      case 'sparkles':
        return LucideIcons.sparkles;
      default:
        return LucideIcons.award;
    }
  }
}
