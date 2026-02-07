import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../data/models/lobby_member_model.dart';
import '../../providers/lobby_provider.dart';

class LobbyDetailScreen extends ConsumerWidget {
  final String lobbyId;

  const LobbyDetailScreen({super.key, required this.lobbyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobbyAsync = ref.watch(lobbyProvider(lobbyId));
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lobby Details'),
      ),
      body: lobbyAsync.when(
        data: (lobby) {
          if (lobby == null) {
            return const AppErrorWidget(
              message: AppStrings.lobbyNotFound,
            );
          }

          final isAdmin = currentUser != null && lobby.isAdmin(currentUser.id);
          final members = lobby.members.values.toList()
            ..sort((a, b) {
              if (a.role == LobbyRole.admin && b.role != LobbyRole.admin) {
                return -1;
              }
              if (a.role != LobbyRole.admin && b.role == LobbyRole.admin) {
                return 1;
              }
              return b.xp.compareTo(a.xp);
            });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lobby header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.groups,
                                size: 32,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lobby.name,
                                    style:
                                        context.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${lobby.memberCount} members',
                                    style: context.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 32),
                        Row(
                          children: [
                            Text(
                              'Lobby Code:',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                lobby.code,
                                style: context.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.copy),
                              onPressed: () {
                                Clipboard.setData(
                                    ClipboardData(text: lobby.code));
                                context.showSnackBar(AppStrings.codeCopied);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Members section
                Text(
                  AppStrings.members,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: members.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final member = members[index];
                      final isSelf =
                          currentUser != null && member.odinguserId == currentUser.id;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.1),
                          child: Text(
                            member.odinguserId.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                member.odinguserId,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isSelf) ...[
                              const SizedBox(width: 8),
                              Text(
                                '(You)',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          'Level ${member.level} - ${member.xp} XP',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: member.isAdmin
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  AppStrings.admin,
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : null,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Actions
                if (!isAdmin)
                  AppButton(
                    onPressed: () => _handleLeaveLobby(context, ref),
                    label: AppStrings.leaveLobby,
                    variant: AppButtonVariant.outlined,
                    icon: Icons.logout,
                  ),
                if (isAdmin) ...[
                  AppButton(
                    onPressed: () => _handleLeaveLobby(context, ref),
                    label: AppStrings.leaveLobby,
                    variant: AppButtonVariant.outlined,
                    icon: Icons.logout,
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    onPressed: () => _handleDeleteLobby(context, ref),
                    label: AppStrings.deleteLobby,
                    variant: AppButtonVariant.text,
                    icon: Icons.delete_outline,
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(lobbyProvider(lobbyId)),
        ),
      ),
    );
  }

  Future<void> _handleLeaveLobby(BuildContext context, WidgetRef ref) async {
    final confirmed = await context.showConfirmDialog(
      title: AppStrings.leaveLobby,
      message: 'Are you sure you want to leave this lobby?',
      confirmText: 'Leave',
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(lobbyControllerProvider.notifier).leaveLobby(lobbyId);
        if (context.mounted) {
          context.go(AppRoutes.lobbies);
        }
      } catch (e) {
        if (context.mounted) {
          context.showSnackBar(e.toString(), isError: true);
        }
      }
    }
  }

  Future<void> _handleDeleteLobby(BuildContext context, WidgetRef ref) async {
    final confirmed = await context.showConfirmDialog(
      title: AppStrings.deleteLobby,
      message:
          'Are you sure you want to delete this lobby? This action cannot be undone.',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(lobbyControllerProvider.notifier).deleteLobby(lobbyId);
        if (context.mounted) {
          context.go(AppRoutes.lobbies);
        }
      } catch (e) {
        if (context.mounted) {
          context.showSnackBar(e.toString(), isError: true);
        }
      }
    }
  }
}
