import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../data/models/activity_model.dart';

class ActivityItem extends StatelessWidget {
  final ActivityModel activity;
  final VoidCallback? onTap;

  const ActivityItem({
    super.key,
    required this.activity,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage: activity.userPhotoUrl != null
                  ? NetworkImage(activity.userPhotoUrl!)
                  : null,
              child: activity.userPhotoUrl == null
                  ? Text(
                      activity.userName.isNotEmpty
                          ? activity.userName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: context.textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text: activity.userName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const TextSpan(text: ' '),
                        TextSpan(
                          text: activity.type.displayText,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        if (activity.targetTitle != null) ...[
                          const TextSpan(text: ' '),
                          TextSpan(
                            text: activity.targetTitle,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity.createdAt.timeAgo,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),

            // Icon
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _getActivityColor(activity.type).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getActivityIcon(activity.type),
                size: 18,
                color: _getActivityColor(activity.type),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.markerAdded:
        return Icons.add_location;
      case ActivityType.markerVisited:
        return Icons.check_circle;
      case ActivityType.markerRequested:
        return Icons.bookmark;
      case ActivityType.commentAdded:
        return Icons.comment;
      case ActivityType.reactionAdded:
        return Icons.favorite;
      case ActivityType.achievementUnlocked:
        return Icons.emoji_events;
      case ActivityType.levelUp:
        return Icons.arrow_upward;
      case ActivityType.lobbyJoined:
        return Icons.group_add;
    }
  }

  Color _getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.markerAdded:
      case ActivityType.markerVisited:
        return AppColors.markerVisited;
      case ActivityType.markerRequested:
        return AppColors.markerRequest;
      case ActivityType.commentAdded:
        return AppColors.info;
      case ActivityType.reactionAdded:
        return AppColors.error;
      case ActivityType.achievementUnlocked:
        return AppColors.achievementGold;
      case ActivityType.levelUp:
        return AppColors.xpBar;
      case ActivityType.lobbyJoined:
        return AppColors.primary;
    }
  }
}

class ActivityItemCompact extends StatelessWidget {
  final ActivityModel activity;

  const ActivityItemCompact({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: Text(
          activity.userName.isNotEmpty
              ? activity.userName[0].toUpperCase()
              : '?',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
      title: Text(
        '${activity.userName} ${activity.type.displayText}',
        style: context.textTheme.bodySmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        activity.createdAt.timeAgo,
        style: context.textTheme.labelSmall?.copyWith(
          color: AppColors.textTertiary,
        ),
      ),
    );
  }
}
