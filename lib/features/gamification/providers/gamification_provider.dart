import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../lobby/providers/lobby_provider.dart';
import '../data/models/achievement_model.dart';
import '../data/models/level_model.dart';
import '../data/repositories/gamification_repository.dart';

final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  return GamificationRepository();
});

final achievementsProvider = StreamProvider<List<AchievementModel>>((ref) {
  final repository = ref.watch(gamificationRepositoryProvider);
  return repository.achievementsStream;
});

final userAchievementsProvider = StreamProvider<List<UserAchievement>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);

  final repository = ref.watch(gamificationRepositoryProvider);
  return repository.userAchievementsStream(user.id);
});

final userStatsProvider = Provider<UserStats?>((ref) {
  final currentLobby = ref.watch(currentLobbyProvider).valueOrNull;
  final currentUser = ref.watch(currentUserProvider).valueOrNull;

  if (currentLobby == null || currentUser == null) return null;

  final member = currentLobby.members[currentUser.id];
  if (member == null) return null;

  final level = LevelModel.fromXp(member.xp);
  final progress = LevelModel.progressToNextLevel(member.xp);
  final xpToNext = LevelModel.xpToNextLevel(member.xp);

  return UserStats(
    xp: member.xp,
    level: level.level,
    levelTitle: level.title,
    progress: progress,
    xpToNextLevel: xpToNext,
  );
});

final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  final currentLobby = ref.watch(currentLobbyProvider).valueOrNull;
  if (currentLobby == null) return [];

  final repository = ref.watch(gamificationRepositoryProvider);
  return repository.getLeaderboard(currentLobby.id);
});

final gamificationControllerProvider =
    StateNotifierProvider<GamificationController, AsyncValue<void>>((ref) {
  return GamificationController(ref);
});

class GamificationController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  GamificationController(this._ref) : super(const AsyncValue.data(null));

  GamificationRepository get _repository =>
      _ref.read(gamificationRepositoryProvider);

  Future<void> addXp(int xp) async {
    final currentLobby = _ref.read(currentLobbyProvider).valueOrNull;
    final currentUser = _ref.read(currentUserProvider).valueOrNull;

    if (currentLobby == null || currentUser == null) return;

    try {
      await _repository.addXp(
        lobbyId: currentLobby.id,
        odinguserId: currentUser.id,
        xp: xp,
      );
    } catch (e) {
      // Silently fail for XP operations
    }
  }

  Future<void> checkAndUnlockAchievements() async {
    final currentUser = _ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) return;

    final allAchievements = _ref.read(achievementsProvider).valueOrNull ?? [];
    final userAchievements = _ref.read(userAchievementsProvider).valueOrNull ?? [];
    final unlockedIds = userAchievements.map((a) => a.achievementId).toSet();

    // Get user stats for checking conditions
    final stats = _ref.read(userStatsProvider);

    for (final achievement in allAchievements) {
      if (unlockedIds.contains(achievement.id)) continue;

      final shouldUnlock = _checkCondition(achievement.condition, stats);
      if (shouldUnlock) {
        await _repository.unlockAchievement(
          odinguserId: currentUser.id,
          achievementId: achievement.id,
        );

        // Award XP for achievement
        await addXp(achievement.xpReward);
      }
    }
  }

  bool _checkCondition(AchievementCondition condition, UserStats? stats) {
    if (stats == null) return false;

    switch (condition.type) {
      case AchievementConditionType.levelReached:
        return stats.level >= condition.value;
      // Other conditions would need to be checked against actual counts
      // For now, this would be handled by Cloud Functions
      default:
        return false;
    }
  }
}

class UserStats {
  final int xp;
  final int level;
  final String levelTitle;
  final double progress;
  final int xpToNextLevel;

  const UserStats({
    required this.xp,
    required this.level,
    required this.levelTitle,
    required this.progress,
    required this.xpToNextLevel,
  });
}
