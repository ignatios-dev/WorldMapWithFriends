import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../lobby/providers/lobby_provider.dart';
import '../../providers/social_provider.dart';
import '../widgets/activity_item.dart';

class ActivityFeedScreen extends ConsumerWidget {
  const ActivityFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLobby = ref.watch(currentLobbyProvider);
    final activitiesAsync = ref.watch(lobbyActivitiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.activityFeed),
      ),
      body: currentLobby.when(
        data: (lobby) {
          if (lobby == null) {
            return const EmptyStateWidget(
              title: 'No Lobby Selected',
              message: 'Join a lobby to see activity',
              icon: Icons.history_outlined,
            );
          }

          return activitiesAsync.when(
            data: (activities) {
              if (activities.isEmpty) {
                return const EmptyStateWidget(
                  title: AppStrings.noActivity,
                  message: 'Activity will appear here as members explore!',
                  icon: Icons.history_outlined,
                );
              }

              // Group activities by date
              final groupedActivities = _groupActivitiesByDate(activities);

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(lobbyActivitiesProvider);
                },
                child: ListView.builder(
                  itemCount: groupedActivities.length,
                  itemBuilder: (context, index) {
                    final group = groupedActivities[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date header
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(
                            group.dateLabel,
                            style:
                                Theme.of(context).textTheme.titleSmall?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ),
                        // Activities for this date
                        ...group.activities.map((activity) {
                          return ActivityItem(activity: activity);
                        }),
                        if (index < groupedActivities.length - 1)
                          const Divider(height: 1),
                      ],
                    );
                  },
                ),
              );
            },
            loading: () => const Center(child: LoadingIndicator()),
            error: (error, _) => AppErrorWidget(
              message: error.toString(),
              onRetry: () => ref.invalidate(lobbyActivitiesProvider),
            ),
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(currentLobbyProvider),
        ),
      ),
    );
  }

  List<_ActivityGroup> _groupActivitiesByDate(List activities) {
    final groups = <String, _ActivityGroup>{};

    for (final activity in activities) {
      final date = DateTime(
        activity.createdAt.year,
        activity.createdAt.month,
        activity.createdAt.day,
      );

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));

      String label;
      if (date == today) {
        label = 'Today';
      } else if (date == yesterday) {
        label = 'Yesterday';
      } else if (now.difference(date).inDays < 7) {
        label = _getDayName(date.weekday);
      } else {
        label = '${date.day}/${date.month}/${date.year}';
      }

      final key = '${date.year}-${date.month}-${date.day}';
      if (groups.containsKey(key)) {
        groups[key]!.activities.add(activity);
      } else {
        groups[key] = _ActivityGroup(dateLabel: label, activities: [activity]);
      }
    }

    return groups.values.toList();
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return '';
    }
  }
}

class _ActivityGroup {
  final String dateLabel;
  final List activities;

  _ActivityGroup({
    required this.dateLabel,
    required this.activities,
  });
}
