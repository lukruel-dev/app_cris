import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/achievement.dart';
import 'achievement_unlock_dialog.dart';

class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final double progress;
  final int currentValue;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.progress,
    required this.currentValue,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isUnlocked = achievement.isUnlocked;

    return GestureDetector(
      onTap: isUnlocked ? () => _showUnlockDialog(context) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnlocked
              ? achievement.tierColor.withOpacity(0.1)
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked
                ? achievement.tierColor.withOpacity(0.4)
                : colorScheme.outline.withOpacity(0.1),
            width: isUnlocked ? 2 : 1,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: achievement.tierColor.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Ícone/Badge
            _AchievementBadge(
              achievement: achievement,
              isUnlocked: isUnlocked,
            ),

            const SizedBox(width: 16),

            // Conteúdo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título e tier
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          achievement.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isUnlocked
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurface.withOpacity(0.7),
                                  ),
                        ),
                      ),
                      _TierBadge(tier: achievement.tier),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Descrição
                  Text(
                    achievement.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                  ),

                  const SizedBox(height: 12),

                  // Progresso
                  if (!isUnlocked) ...[
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor:
                                  colorScheme.onSurface.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _getProgressColor(progress),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$currentValue/${achievement.requiredValue}',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurface.withOpacity(0.5),
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Data de desbloqueio
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: achievement.tierColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Desbloqueado ${_formatDate(achievement.unlockedAt)}',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: achievement.tierColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnlockDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AchievementUnlockDialog(achievement: achievement),
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 0.8) return AppColors.success;
    if (progress >= 0.5) return AppColors.warning;
    return AppColors.primary;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return 'em ${date.day}/${date.month}/${date.year}';
  }
}

/// Badge da conquista
class _AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;

  const _AchievementBadge({
    required this.achievement,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: isUnlocked
            ? achievement.tierColor.withOpacity(0.2)
            : colorScheme.onSurface.withOpacity(0.05),
        shape: BoxShape.circle,
        border: Border.all(
          color: isUnlocked
              ? achievement.tierColor
              : colorScheme.onSurface.withOpacity(0.1),
          width: 2,
        ),
      ),
      child: Center(
        child: Icon(
          _getIcon(achievement.iconName),
          size: 28,
          color: isUnlocked
              ? achievement.tierColor
              : colorScheme.onSurface.withOpacity(0.3),
        ),
      ),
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

/// Badge do tier
class _TierBadge extends StatelessWidget {
  final String tier;

  const _TierBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _getTierColor(tier).withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _getTierLabel(tier),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: _getTierColor(tier),
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
      ),
    );
  }

  Color _getTierColor(String tier) {
    switch (tier) {
      case 'bronze':
        return AppColors.bronzeBadge;
      case 'silver':
        return AppColors.silverBadge;
      case 'gold':
        return AppColors.goldBadge;
      case 'platinum':
        return AppColors.platinumBadge;
      case 'diamond':
        return AppColors.diamondBadge;
      default:
        return AppColors.bronzeBadge;
    }
  }

  String _getTierLabel(String tier) {
    switch (tier) {
      case 'bronze':
        return 'BRONZE';
      case 'silver':
        return 'PRATA';
      case 'gold':
        return 'OURO';
      case 'platinum':
        return 'PLATINA';
      case 'diamond':
        return 'DIAMANTE';
      default:
        return tier.toUpperCase();
    }
  }
}
