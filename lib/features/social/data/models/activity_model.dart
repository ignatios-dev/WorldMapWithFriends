import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityType {
  markerAdded,
  markerVisited,
  markerRequested,
  commentAdded,
  reactionAdded,
  achievementUnlocked,
  levelUp,
  lobbyJoined;

  static ActivityType fromString(String value) {
    return ActivityType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ActivityType.markerAdded,
    );
  }

  String get displayText {
    switch (this) {
      case ActivityType.markerAdded:
        return 'added a new marker';
      case ActivityType.markerVisited:
        return 'visited a place';
      case ActivityType.markerRequested:
        return 'wants to visit';
      case ActivityType.commentAdded:
        return 'commented on';
      case ActivityType.reactionAdded:
        return 'reacted to';
      case ActivityType.achievementUnlocked:
        return 'unlocked an achievement';
      case ActivityType.levelUp:
        return 'reached a new level';
      case ActivityType.lobbyJoined:
        return 'joined the lobby';
    }
  }

  String get icon {
    switch (this) {
      case ActivityType.markerAdded:
        return 'add_location';
      case ActivityType.markerVisited:
        return 'check_circle';
      case ActivityType.markerRequested:
        return 'bookmark';
      case ActivityType.commentAdded:
        return 'comment';
      case ActivityType.reactionAdded:
        return 'favorite';
      case ActivityType.achievementUnlocked:
        return 'emoji_events';
      case ActivityType.levelUp:
        return 'arrow_upward';
      case ActivityType.lobbyJoined:
        return 'group_add';
    }
  }
}

class ActivityModel {
  final String id;
  final String odinguserId;
  final String userName;
  final String? userPhotoUrl;
  final ActivityType type;
  final DateTime createdAt;
  final String? targetId;
  final String? targetTitle;
  final Map<String, dynamic> metadata;

  const ActivityModel({
    required this.id,
    required this.odinguserId,
    required this.userName,
    this.userPhotoUrl,
    required this.type,
    required this.createdAt,
    this.targetId,
    this.targetTitle,
    this.metadata = const {},
  });

  factory ActivityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActivityModel(
      id: doc.id,
      odinguserId: data['odinguserId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userPhotoUrl: data['userPhotoUrl'] as String?,
      type: ActivityType.fromString(data['type'] as String? ?? ''),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      targetId: data['targetId'] as String?,
      targetTitle: data['targetTitle'] as String?,
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'odinguserId': odinguserId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'type': type.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'targetId': targetId,
      'targetTitle': targetTitle,
      'metadata': metadata,
    };
  }
}
