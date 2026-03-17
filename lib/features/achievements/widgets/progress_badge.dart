import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ProgressBadge extends StatelessWidget {
  final int current;
  final int total;
  final double size;
  final Color? color;

  const ProgressBadge({
    super.key,
    required this.current,
    required this.total,
    this.size = 60,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final progress = total > 0 ? current / total : 0.0;
    final badgeColor = color ?? colorScheme.primary;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Círculo de fundo
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: size * 0.08,
              backgroundColor: badgeColor.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
              strokeCap: StrokeCap.round,
            ),
          ),
          
          // Conteúdo central
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$current',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                      fontSize: size * 0.28,
                    ),
              ),
              Container(
                width: size * 0.4,
                height: 1,
                color: badgeColor.withOpacity(0.3),
              ),
              Text(
                '$total',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.5),
                      fontSize: size * 0.18,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Badge circular com ícone
class IconProgressBadge extends StatelessWidget {
  final IconData icon;
  final double progress;
  final Color color;
  final double size;
  final bool isCompleted;

  const IconProgressBadge({
    super.key,
    required this.icon,
    required this.progress,
    required this.color,
    this.size = 48,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Círculo de progresso
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 3,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          
          // Ícone
          Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              color: isCompleted ? color : color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                isCompleted ? Icons.check_rounded : icon,
                size: size * 0.4,
                color: isCompleted ? Colors.white : color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge de streak com fogo
class StreakBadge extends StatelessWidget {
  final int streak;
  final double size;

  const StreakBadge({
    super.key,
    required this.streak,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.streakGradient,
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.4),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '🔥',
            style: TextStyle(fontSize: size * 0.3),
          ),
          Text(
            '$streak',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size * 0.25,
                ),
          ),
        ],
      ),
    );
  }
}

/// Badge de pontos
class PointsBadge extends StatelessWidget {
  final int points;
  final double size;

  const PointsBadge({
    super.key,
    required this.points,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.stars_rounded,
            color: Colors.white,
            size: size * 0.3,
          ),
          Text(
            _formatPoints(points),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size * 0.2,
                ),
          ),
        ],
      ),
    );
  }

  String _formatPoints(int points) {
    if (points >= 1000000) {
      return '${(points / 1000000).toStringAsFixed(1)}M';
    }
    if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    }
    return points.toString();
  }
}

/// Badge de tier
class TierBadge extends StatelessWidget {
  final String tier;
  final double size;

  const TierBadge({
    super.key,
    required this.tier,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _getTierColor(tier),
        boxShadow: [
          BoxShadow(
            color: _getTierColor(tier).withOpacity(0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Center(
        child: Text(
          _getTierEmoji(tier),
          style: TextStyle(fontSize: size * 0.5),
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

  String _getTierEmoji(String tier) {
    switch (tier) {
      case 'bronze':
        return '🥉';
      case 'silver':
        return '🥈';
      case 'gold':
        return '🥇';
      case 'platinum':
        return '💎';
      case 'diamond':
        return '💠';
      default:
        return '🏅';
    }
  }
}
