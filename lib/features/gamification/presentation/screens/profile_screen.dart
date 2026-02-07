import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../lobby/providers/lobby_provider.dart';
import '../../providers/gamification_provider.dart';
import '../widgets/level_indicator.dart';
import '../widgets/xp_progress_bar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final currentLobby = ref.watch(currentLobbyProvider);
    final stats = ref.watch(userStatsProvider);
    final userAchievements = ref.watch(userAchievementsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // TODO: Settings screen
            },
          ),
        ],
      ),
      body: currentUser.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Not logged in'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Avatar
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          backgroundImage: user.photoUrl != null
                              ? NetworkImage(user.photoUrl!)
                              : null,
                          child: user.photoUrl == null
                              ? Text(
                                  user.displayName.isNotEmpty
                                      ? user.displayName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Name
                        Text(
                          user.displayName,
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Level indicator
                        if (stats != null)
                          LevelBadge(
                            level: stats.level,
                            title: stats.levelTitle,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // XP Progress card
                if (stats != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Experience',
                                style: context.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              LevelIndicatorSimple(level: stats.level),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const XpProgressBar(),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Stats grid
                if (currentLobby.hasValue && currentLobby.value != null)
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.groups,
                          label: 'Lobbies',
                          value: '${user.lobbies.length}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.emoji_events,
                          label: 'Achievements',
                          value: '${userAchievements.valueOrNull?.length ?? 0}',
                          onTap: () => context.push(AppRoutes.achievements),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),

                // Quick actions
                _ActionTile(
                  icon: Icons.emoji_events,
                  title: AppStrings.achievements,
                  subtitle: 'View all achievements',
                  onTap: () => context.push(AppRoutes.achievements),
                ),
                _ActionTile(
                  icon: Icons.leaderboard,
                  title: AppStrings.leaderboard,
                  subtitle: 'See lobby rankings',
                  onTap: () => context.push(AppRoutes.leaderboard),
                ),
                _ActionTile(
                  icon: Icons.history,
                  title: AppStrings.activityFeed,
                  subtitle: 'Recent activity',
                  onTap: () => context.push(AppRoutes.activityFeed),
                ),

                const SizedBox(height: 32),

                // Logout button
                AppButton(
                  onPressed: () async {
                    final confirmed = await context.showConfirmDialog(
                      title: AppStrings.logout,
                      message: 'Are you sure you want to log out?',
                      confirmText: AppStrings.logout,
                    );

                    if (confirmed == true && context.mounted) {
                      await ref
                          .read(authControllerProvider.notifier)
                          .signOut();
                    }
                  },
                  label: AppStrings.logout,
                  variant: AppButtonVariant.outlined,
                  icon: Icons.logout,
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: AppColors.primary,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: context.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          title,
          style: context.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: context.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.textSecondary,
        ),
        onTap: onTap,
      ),
    );
  }
}
