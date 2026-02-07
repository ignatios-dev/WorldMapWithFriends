import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../lobby/providers/lobby_provider.dart';
import '../data/models/activity_model.dart';
import '../data/repositories/social_repository.dart';

final socialRepositoryProvider = Provider<SocialRepository>((ref) {
  return SocialRepository();
});

final lobbyActivitiesProvider = StreamProvider<List<ActivityModel>>((ref) {
  final currentLobby = ref.watch(currentLobbyProvider).valueOrNull;
  if (currentLobby == null) return Stream.value([]);

  final repository = ref.watch(socialRepositoryProvider);
  return repository.activitiesStream(currentLobby.id);
});

final lobbyMembersProvider = Provider<List<LobbyMemberInfo>>((ref) {
  final currentLobby = ref.watch(currentLobbyProvider).valueOrNull;
  if (currentLobby == null) return [];

  return currentLobby.members.entries.map((entry) {
    return LobbyMemberInfo(
      odinguserId: entry.key,
      role: entry.value.role.name,
      xp: entry.value.xp,
      level: entry.value.level,
      joinedAt: entry.value.joinedAt,
    );
  }).toList();
});

final socialControllerProvider =
    StateNotifierProvider<SocialController, AsyncValue<void>>((ref) {
  return SocialController(ref);
});

class SocialController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  SocialController(this._ref) : super(const AsyncValue.data(null));

  SocialRepository get _repository => _ref.read(socialRepositoryProvider);

  Future<void> logActivity({
    required ActivityType type,
    String? targetId,
    String? targetTitle,
    Map<String, dynamic>? metadata,
  }) async {
    final currentLobby = _ref.read(currentLobbyProvider).valueOrNull;

    if (currentLobby == null) return;

    try {
      // Note: In a real app, you'd get the current user's info
      // For now, this is a placeholder
      await _repository.addActivity(
        lobbyId: currentLobby.id,
        odinguserId: 'user_id',
        userName: 'User',
        type: type,
        targetId: targetId,
        targetTitle: targetTitle,
        metadata: metadata,
      );
    } catch (e) {
      // Silently fail for activity logging
    }
  }
}

class LobbyMemberInfo {
  final String odinguserId;
  final String role;
  final int xp;
  final int level;
  final DateTime joinedAt;

  const LobbyMemberInfo({
    required this.odinguserId,
    required this.role,
    required this.xp,
    required this.level,
    required this.joinedAt,
  });
}
