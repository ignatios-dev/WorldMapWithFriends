import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../models/achievement_model.dart';
import '../models/level_model.dart';

class GamificationRepository {
  final FirebaseFirestore _firestore;

  GamificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _achievementsCollection =>
      _firestore.collection(FirebaseCollections.achievements);

  CollectionReference<Map<String, dynamic>> _userAchievementsCollection(
    String odinguserId,
  ) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(odinguserId)
        .collection(FirebaseCollections.userAchievements);
  }

  Stream<List<AchievementModel>> get achievementsStream {
    return _achievementsCollection.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => AchievementModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<UserAchievement>> userAchievementsStream(String odinguserId) {
    return _userAchievementsCollection(odinguserId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => UserAchievement.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> unlockAchievement({
    required String odinguserId,
    required String achievementId,
  }) async {
    try {
      await _userAchievementsCollection(odinguserId).doc(achievementId).set({
        'unlockedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> addXp({
    required String lobbyId,
    required String odinguserId,
    required int xp,
  }) async {
    try {
      final lobbyDoc = _firestore
          .collection(FirebaseCollections.lobbies)
          .doc(lobbyId);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(lobbyDoc);
        if (!snapshot.exists) return;

        final data = snapshot.data()!;
        final members = data['members'] as Map<String, dynamic>? ?? {};
        final memberData = members[odinguserId] as Map<String, dynamic>? ?? {};

        final currentXp = memberData['xp'] as int? ?? 0;
        final newXp = currentXp + xp;
        final newLevel = LevelModel.fromXp(newXp).level;

        transaction.update(lobbyDoc, {
          'members.$odinguserId.xp': newXp,
          'members.$odinguserId.level': newLevel,
        });
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<List<LeaderboardEntry>> getLeaderboard(String lobbyId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.lobbies)
          .doc(lobbyId)
          .get();

      if (!doc.exists) return [];

      final data = doc.data()!;
      final members = data['members'] as Map<String, dynamic>? ?? {};

      final entries = members.entries.map((entry) {
        final memberData = entry.value as Map<String, dynamic>;
        return LeaderboardEntry(
          odinguserId: entry.key,
          xp: memberData['xp'] as int? ?? 0,
          level: memberData['level'] as int? ?? 1,
        );
      }).toList();

      entries.sort((a, b) => b.xp.compareTo(a.xp));

      return entries;
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  // Seed initial achievements (call once during setup)
  Future<void> seedAchievements() async {
    final achievements = [
      AchievementModel(
        id: 'first_marker',
        name: 'First Steps',
        description: 'Add your first marker',
        icon: 'pin_drop',
        xpReward: 50,
        condition: const AchievementCondition(
          type: AchievementConditionType.markersCount,
          value: 1,
        ),
      ),
      AchievementModel(
        id: 'explorer_10',
        name: 'Explorer',
        description: 'Add 10 markers',
        icon: 'explore',
        xpReward: 100,
        condition: const AchievementCondition(
          type: AchievementConditionType.markersCount,
          value: 10,
        ),
      ),
      AchievementModel(
        id: 'adventurer_50',
        name: 'Adventurer',
        description: 'Add 50 markers',
        icon: 'hiking',
        xpReward: 250,
        condition: const AchievementCondition(
          type: AchievementConditionType.markersCount,
          value: 50,
        ),
      ),
      AchievementModel(
        id: 'master_explorer_100',
        name: 'Master Explorer',
        description: 'Add 100 markers',
        icon: 'public',
        xpReward: 500,
        condition: const AchievementCondition(
          type: AchievementConditionType.markersCount,
          value: 100,
        ),
      ),
      AchievementModel(
        id: 'photographer_10',
        name: 'Photographer',
        description: 'Share 10 photos',
        icon: 'camera_alt',
        xpReward: 100,
        condition: const AchievementCondition(
          type: AchievementConditionType.photosCount,
          value: 10,
        ),
      ),
      AchievementModel(
        id: 'social_butterfly',
        name: 'Social Butterfly',
        description: 'Leave 25 comments',
        icon: 'comment',
        xpReward: 150,
        condition: const AchievementCondition(
          type: AchievementConditionType.commentsCount,
          value: 25,
        ),
      ),
      AchievementModel(
        id: 'level_5',
        name: 'Rising Star',
        description: 'Reach level 5',
        icon: 'star',
        xpReward: 200,
        condition: const AchievementCondition(
          type: AchievementConditionType.levelReached,
          value: 5,
        ),
      ),
      AchievementModel(
        id: 'level_10',
        name: 'Legendary',
        description: 'Reach level 10',
        icon: 'emoji_events',
        xpReward: 1000,
        condition: const AchievementCondition(
          type: AchievementConditionType.levelReached,
          value: 10,
        ),
      ),
    ];

    final batch = _firestore.batch();
    for (final achievement in achievements) {
      batch.set(
        _achievementsCollection.doc(achievement.id),
        achievement.toFirestore(),
      );
    }
    await batch.commit();
  }
}

class LeaderboardEntry {
  final String odinguserId;
  final int xp;
  final int level;

  const LeaderboardEntry({
    required this.odinguserId,
    required this.xp,
    required this.level,
  });
}
