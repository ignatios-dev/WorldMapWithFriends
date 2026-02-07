import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../data/models/lobby_model.dart';
import '../data/models/lobby_member_model.dart';
import '../data/repositories/lobby_repository.dart';

final lobbyRepositoryProvider = Provider<LobbyRepository>((ref) {
  return LobbyRepository();
});

final userLobbiesProvider = StreamProvider<List<LobbyModel>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);

  final lobbyRepository = ref.watch(lobbyRepositoryProvider);
  return lobbyRepository.userLobbiesStream(user.lobbies);
});

final currentLobbyProvider = StreamProvider<LobbyModel?>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.currentLobbyId == null) return Stream.value(null);

  final lobbyRepository = ref.watch(lobbyRepositoryProvider);
  return lobbyRepository.lobbyStream(user.currentLobbyId!);
});

final lobbyProvider =
    StreamProvider.family<LobbyModel?, String>((ref, lobbyId) {
  final lobbyRepository = ref.watch(lobbyRepositoryProvider);
  return lobbyRepository.lobbyStream(lobbyId);
});

final lobbyControllerProvider =
    StateNotifierProvider<LobbyController, AsyncValue<void>>((ref) {
  return LobbyController(ref);
});

class LobbyController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  LobbyController(this._ref) : super(const AsyncValue.data(null));

  LobbyRepository get _lobbyRepository => _ref.read(lobbyRepositoryProvider);

  Future<LobbyModel> createLobby(String name) async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      throw Exception('User not logged in');
    }

    state = const AsyncValue.loading();

    try {
      final lobby = await _lobbyRepository.createLobby(
        name: name,
        createdBy: user.id,
      );

      // Add lobby to user's lobbies
      await _ref.read(authRepositoryProvider).addLobbyToUser(user.id, lobby.id);

      state = const AsyncValue.data(null);
      return lobby;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<LobbyModel> joinLobby(String code) async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      throw Exception('User not logged in');
    }

    state = const AsyncValue.loading();

    try {
      final lobby = await _lobbyRepository.getLobbyByCode(code);
      if (lobby == null) {
        throw Exception('Lobby not found');
      }

      if (lobby.members.containsKey(user.id)) {
        // User is already a member, just set it as current
        await _ref
            .read(authRepositoryProvider)
            .setCurrentLobby(user.id, lobby.id);
        state = const AsyncValue.data(null);
        return lobby;
      }

      if (lobby.memberCount >= lobby.settings.maxMembers) {
        throw Exception('Lobby is full');
      }

      await _lobbyRepository.joinLobby(
        lobbyId: lobby.id,
        userId: user.id,
      );

      await _ref
          .read(authRepositoryProvider)
          .addLobbyToUser(user.id, lobby.id);

      state = const AsyncValue.data(null);
      return lobby;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> leaveLobby(String lobbyId) async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      throw Exception('User not logged in');
    }

    state = const AsyncValue.loading();

    try {
      final lobby = await _lobbyRepository.getLobby(lobbyId);
      if (lobby == null) {
        throw Exception('Lobby not found');
      }

      // Check if user is the only admin
      final admins = lobby.members.values
          .where((m) => m.role == LobbyRole.admin)
          .toList();
      final isOnlyAdmin =
          admins.length == 1 && admins.first.odinguserId == user.id;

      if (isOnlyAdmin && lobby.memberCount > 1) {
        throw Exception(
            'You must assign another admin before leaving the lobby');
      }

      await _lobbyRepository.leaveLobby(
        lobbyId: lobbyId,
        userId: user.id,
      );

      await _ref
          .read(authRepositoryProvider)
          .removeLobbyFromUser(user.id, lobbyId);

      // If this was the last member, delete the lobby
      if (lobby.memberCount == 1) {
        await _lobbyRepository.deleteLobby(lobbyId);
      }

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> switchLobby(String lobbyId) async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      throw Exception('User not logged in');
    }

    state = const AsyncValue.loading();

    try {
      await _ref
          .read(authRepositoryProvider)
          .setCurrentLobby(user.id, lobbyId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteLobby(String lobbyId) async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      throw Exception('User not logged in');
    }

    state = const AsyncValue.loading();

    try {
      final lobby = await _lobbyRepository.getLobby(lobbyId);
      if (lobby == null) {
        throw Exception('Lobby not found');
      }

      if (!lobby.isAdmin(user.id)) {
        throw Exception('Only admins can delete lobbies');
      }

      // Remove lobby from all members
      for (final memberId in lobby.members.keys) {
        await _ref
            .read(authRepositoryProvider)
            .removeLobbyFromUser(memberId, lobbyId);
      }

      await _lobbyRepository.deleteLobby(lobbyId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  void clearError() {
    state = const AsyncValue.data(null);
  }
}

