import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../lobby/providers/lobby_provider.dart';
import '../../providers/social_provider.dart';
import '../widgets/friend_card.dart';

class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLobby = ref.watch(currentLobbyProvider);
    final members = ref.watch(lobbyMembersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.friends),
      ),
      body: currentLobby.when(
        data: (lobby) {
          if (lobby == null) {
            return const EmptyStateWidget(
              title: 'No Lobby Selected',
              message: 'Join a lobby to see members',
              icon: Icons.groups_outlined,
            );
          }

          if (members.isEmpty) {
            return const EmptyStateWidget(
              title: AppStrings.noFriends,
              message: 'Invite friends to join your lobby!',
              icon: Icons.people_outlined,
            );
          }

          // Sort: admins first, then by XP
          final sortedMembers = [...members]
            ..sort((a, b) {
              if (a.role == 'admin' && b.role != 'admin') return -1;
              if (a.role != 'admin' && b.role == 'admin') return 1;
              return b.xp.compareTo(a.xp);
            });

          return Column(
            children: [
              // Lobby header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: AppColors.primary.withValues(alpha: 0.1),
                child: Row(
                  children: [
                    const Icon(Icons.groups, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lobby.name,
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${members.length} members',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        lobby.code,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Members list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedMembers.length,
                  itemBuilder: (context, index) {
                    final member = sortedMembers[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FriendCard(member: member),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(currentLobbyProvider),
        ),
      ),
    );
  }
}
