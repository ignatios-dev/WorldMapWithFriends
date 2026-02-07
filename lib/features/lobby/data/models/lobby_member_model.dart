import 'package:cloud_firestore/cloud_firestore.dart';

enum LobbyRole {
  admin,
  member;

  static LobbyRole fromString(String value) {
    return LobbyRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => LobbyRole.member,
    );
  }
}

class LobbyMemberModel {
  final String odinguserId;
  final LobbyRole role;
  final DateTime joinedAt;
  final int xp;
  final int level;

  const LobbyMemberModel({
    required this.odinguserId,
    required this.role,
    required this.joinedAt,
    this.xp = 0,
    this.level = 1,
  });

  factory LobbyMemberModel.fromMap(String odinguserId, Map<String, dynamic> map) {
    return LobbyMemberModel(
      odinguserId: odinguserId,
      role: LobbyRole.fromString(map['role'] as String? ?? 'member'),
      joinedAt: (map['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      xp: map['xp'] as int? ?? 0,
      level: map['level'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'role': role.name,
      'joinedAt': Timestamp.fromDate(joinedAt),
      'xp': xp,
      'level': level,
    };
  }

  LobbyMemberModel copyWith({
    String? odinguserId,
    LobbyRole? role,
    DateTime? joinedAt,
    int? xp,
    int? level,
  }) {
    return LobbyMemberModel(
      odinguserId: odinguserId ?? this.odinguserId,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      xp: xp ?? this.xp,
      level: level ?? this.level,
    );
  }

  bool get isAdmin => role == LobbyRole.admin;
}
