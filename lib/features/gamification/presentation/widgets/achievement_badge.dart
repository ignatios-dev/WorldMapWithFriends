import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/achievement_model.dart';

class AchievementBadge extends StatelessWidget {
  final AchievementModel achievement;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final VoidCallback? onTap;

  const AchievementBadge({
    super.key,
    required this.achievement,
    this.isUnlocked = false,
    this.unlockedAt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnlocked
              ? AppColors.achievementGold.withValues(alpha: 0.1)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked ? AppColors.achievementGold : AppColors.border,
            width: isUnlocked ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? AppColors.achievementGold.withValues(alpha: 0.2)
                    : AppColors.border,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIconData(achievement.icon),
                size: 32,
                color: isUnlocked
                    ? AppColors.achievementGold
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            // Name
            Text(
              achievement.name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        isUnlocked ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Description
            Text(
              achievement.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),

            // XP Reward
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isUnlocked
                    ? AppColors.xpBar.withValues(alpha: 0.1)
                    : AppColors.border,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+${achievement.xpReward} XP',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isUnlocked ? AppColors.xpBar : AppColors.textSecondary,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'pin_drop':
        return Icons.pin_drop;
      case 'explore':
        return Icons.explore;
      case 'hiking':
        return Icons.hiking;
      case 'public':
        return Icons.public;
      case 'camera_alt':
        return Icons.camera_alt;
      case 'comment':
        return Icons.comment;
      case 'star':
        return Icons.star;
      case 'emoji_events':
        return Icons.emoji_events;
      default:
        return Icons.emoji_events;
    }
  }
}

class AchievementBadgeCompact extends StatelessWidget {
  final AchievementModel achievement;
  final bool isUnlocked;

  const AchievementBadgeCompact({
    super.key,
    required this.achievement,
    this.isUnlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isUnlocked
            ? AppColors.achievementGold.withValues(alpha: 0.2)
            : AppColors.surfaceVariant,
        shape: BoxShape.circle,
        border: Border.all(
          color: isUnlocked ? AppColors.achievementGold : AppColors.border,
          width: 2,
        ),
      ),
      child: Icon(
        _getIconData(achievement.icon),
        size: 24,
        color: isUnlocked ? AppColors.achievementGold : AppColors.textSecondary,
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'pin_drop':
        return Icons.pin_drop;
      case 'explore':
        return Icons.explore;
      case 'hiking':
        return Icons.hiking;
      case 'public':
        return Icons.public;
      case 'camera_alt':
        return Icons.camera_alt;
      case 'comment':
        return Icons.comment;
      case 'star':
        return Icons.star;
      case 'emoji_events':
        return Icons.emoji_events;
      default:
        return Icons.emoji_events;
    }
  }
}
