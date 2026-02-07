import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementModel {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int xpReward;
  final AchievementCondition condition;

  const AchievementModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.xpReward,
    required this.condition,
  });

  factory AchievementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AchievementModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      icon: data['icon'] as String? ?? 'star',
      xpReward: data['xpReward'] as int? ?? 0,
      condition: AchievementCondition.fromMap(
        data['condition'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'icon': icon,
      'xpReward': xpReward,
      'condition': condition.toMap(),
    };
  }
}

class AchievementCondition {
  final AchievementConditionType type;
  final int value;

  const AchievementCondition({
    required this.type,
    required this.value,
  });

  factory AchievementCondition.fromMap(Map<String, dynamic> map) {
    return AchievementCondition(
      type: AchievementConditionType.fromString(map['type'] as String? ?? ''),
      value: map['value'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'value': value,
    };
  }
}

enum AchievementConditionType {
  markersCount,
  visitsCount,
  lobbyCount,
  requestsCount,
  commentsCount,
  reactionsCount,
  photosCount,
  levelReached;

  static AchievementConditionType fromString(String value) {
    return AchievementConditionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AchievementConditionType.markersCount,
    );
  }

  String get displayName {
    switch (this) {
      case AchievementConditionType.markersCount:
        return 'Markers Added';
      case AchievementConditionType.visitsCount:
        return 'Places Visited';
      case AchievementConditionType.lobbyCount:
        return 'Lobbies Joined';
      case AchievementConditionType.requestsCount:
        return 'Requests Made';
      case AchievementConditionType.commentsCount:
        return 'Comments Left';
      case AchievementConditionType.reactionsCount:
        return 'Reactions Given';
      case AchievementConditionType.photosCount:
        return 'Photos Shared';
      case AchievementConditionType.levelReached:
        return 'Level Reached';
    }
  }
}

class UserAchievement {
  final String odinguserId;
  final String achievementId;
  final DateTime unlockedAt;

  const UserAchievement({
    required this.odinguserId,
    required this.achievementId,
    required this.unlockedAt,
  });

  factory UserAchievement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserAchievement(
      odinguserId: data['odinguserId'] as String? ?? '',
      achievementId: doc.id,
      unlockedAt: (data['unlockedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'unlockedAt': Timestamp.fromDate(unlockedAt),
    };
  }
}
