import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/lobby_provider.dart';
import '../widgets/lobby_card.dart';

class LobbyListScreen extends ConsumerWidget {
  const LobbyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobbiesAsync = ref.watch(userLobbiesProvider);
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.lobbies),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AppRoutes.createLobby),
          ),
        ],
      ),
      body: lobbiesAsync.when(
        data: (lobbies) {
          if (lobbies.isEmpty) {
            return EmptyStateWidget(
              title: AppStrings.noLobbies,
              message: AppStrings.createOrJoinLobby,
              icon: Icons.groups_outlined,
              actionLabel: AppStrings.createLobby,
              onAction: () => context.push(AppRoutes.createLobby),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(userLobbiesProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: lobbies.length,
              itemBuilder: (context, index) {
                final lobby = lobbies[index];
                final isSelected = currentUser?.currentLobbyId == lobby.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LobbyCard(
                    lobby: lobby,
                    isSelected: isSelected,
                    onTap: () => _handleLobbyTap(context, ref, lobby.id),
                    onLongPress: () =>
                        context.push('/lobby/${lobby.id}'),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(userLobbiesProvider),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showJoinLobbyDialog(context, ref),
        icon: const Icon(Icons.login),
        label: const Text(AppStrings.joinLobby),
      ),
    );
  }

  Future<void> _handleLobbyTap(
    BuildContext context,
    WidgetRef ref,
    String lobbyId,
  ) async {
    try {
      await ref.read(lobbyControllerProvider.notifier).switchLobby(lobbyId);
      if (context.mounted) {
        context.showSnackBar('Switched to lobby');
      }
    } catch (e) {
      if (context.mounted) {
        context.showSnackBar(e.toString(), isError: true);
      }
    }
  }

  Future<void> _showJoinLobbyDialog(BuildContext context, WidgetRef ref) async {
    final codeController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.joinLobby),
        content: TextField(
          controller: codeController,
          textCapitalization: TextCapitalization.characters,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: AppStrings.lobbyCode,
            hintText: 'e.g., ABC123',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.joinLobby),
          ),
        ],
      ),
    );

    if (result == true && codeController.text.isNotEmpty && context.mounted) {
      try {
        await ref
            .read(lobbyControllerProvider.notifier)
            .joinLobby(codeController.text.trim().toUpperCase());
        if (context.mounted) {
          context.showSnackBar(AppStrings.lobbyJoined);
        }
      } catch (e) {
        if (context.mounted) {
          context.showSnackBar(e.toString(), isError: true);
        }
      }
    }
  }
}
