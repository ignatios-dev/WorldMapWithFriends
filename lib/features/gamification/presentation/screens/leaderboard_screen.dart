import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../lobby/providers/lobby_provider.dart';
import '../../data/repositories/gamification_repository.dart';
import '../../providers/gamification_provider.dart';
import '../widgets/level_indicator.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final currentLobby = ref.watch(currentLobbyProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.leaderboard),
      ),
      body: leaderboardAsync.when(
        data: (entries) {
          if (entries.isEmpty) {
            return const EmptyStateWidget(
              title: 'No Rankings Yet',
              message: 'Start exploring to appear on the leaderboard!',
              icon: Icons.leaderboard_outlined,
            );
          }

          return Column(
            children: [
              // Lobby header
              if (currentLobby != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: AppColors.primary.withValues(alpha: 0.1),
                  child: Row(
                    children: [
                      const Icon(Icons.groups, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Text(
                        currentLobby.name,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

              // Top 3 podium
              if (entries.length >= 3)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // 2nd place
                      _PodiumItem(
                        entry: entries[1],
                        rank: 2,
                        isCurrentUser: entries[1].odinguserId == currentUser?.id,
                        height: 100,
                      ),
                      const SizedBox(width: 12),
                      // 1st place
                      _PodiumItem(
                        entry: entries[0],
                        rank: 1,
                        isCurrentUser: entries[0].odinguserId == currentUser?.id,
                        height: 130,
                      ),
                      const SizedBox(width: 12),
                      // 3rd place
                      _PodiumItem(
                        entry: entries[2],
                        rank: 3,
                        isCurrentUser: entries[2].odinguserId == currentUser?.id,
                        height: 80,
                      ),
                    ],
                  ),
                ),

              const Divider(),

              // Rest of the list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    // Skip top 3 if we have podium
                    if (entries.length >= 3 && index < 3) {
                      return const SizedBox.shrink();
                    }

                    final entry = entries[index];
                    final rank = index + 1;
                    final isCurrentUser = entry.odinguserId == currentUser?.id;

                    return _LeaderboardTile(
                      entry: entry,
                      rank: rank,
                      isCurrentUser: isCurrentUser,
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(leaderboardProvider),
        ),
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final bool isCurrentUser;
  final double height;

  const _PodiumItem({
    required this.entry,
    required this.rank,
    required this.isCurrentUser,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = [
      AppColors.achievementGold,
      AppColors.achievementSilver,
      AppColors.achievementBronze,
    ];

    final color = colors[rank - 1];

    return Column(
      children: [
        // Crown for 1st place
        if (rank == 1)
          Icon(
            Icons.emoji_events,
            color: color,
            size: 32,
          ),

        // Avatar
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: isCurrentUser
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.surfaceVariant,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
          ),
          child: Center(
            child: Text(
              entry.odinguserId.isNotEmpty
                  ? entry.odinguserId[0].toUpperCase()
                  : '?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isCurrentUser ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Level badge
        LevelIndicatorSimple(level: entry.level, size: 24),
        const SizedBox(height: 4),

        // XP
        Text(
          Helpers.formatXp(entry.xp),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.xpBar,
              ),
        ),
        const SizedBox(height: 8),

        // Podium
        Container(
          width: 70,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
            ),
          ),
          child: Center(
            child: Text(
              Helpers.ordinal(rank),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final bool isCurrentUser;

  const _LeaderboardTile({
    required this.entry,
    required this.rank,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: isCurrentUser
            ? Border.all(color: AppColors.primary)
            : Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 36,
            child: Text(
              '$rank',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
            ),
          ),

          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.surfaceVariant,
            child: Text(
              entry.odinguserId.isNotEmpty
                  ? entry.odinguserId[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        isCurrentUser ? 'You' : entry.odinguserId,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: isCurrentUser
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    LevelIndicatorSimple(level: entry.level, size: 20),
                  ],
                ),
              ],
            ),
          ),

          // XP
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.xpBar.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${Helpers.formatXp(entry.xp)} XP',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.xpBar,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
