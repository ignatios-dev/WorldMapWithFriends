import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final String? currentLobbyId;
  final List<String> lobbies;
  final UserSettings settings;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.createdAt,
    this.currentLobbyId,
    this.lobbies = const [],
    this.settings = const UserSettings(),
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      currentLobbyId: data['currentLobbyId'] as String?,
      lobbies: List<String>.from(data['lobbies'] ?? []),
      settings: UserSettings.fromMap(data['settings'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'currentLobbyId': currentLobbyId,
      'lobbies': lobbies,
      'settings': settings.toMap(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    String? currentLobbyId,
    List<String>? lobbies,
    UserSettings? settings,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      currentLobbyId: currentLobbyId ?? this.currentLobbyId,
      lobbies: lobbies ?? this.lobbies,
      settings: settings ?? this.settings,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class UserSettings {
  final double defaultRadius;
  final bool notificationsEnabled;

  const UserSettings({
    this.defaultRadius = 5000,
    this.notificationsEnabled = true,
  });

  factory UserSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const UserSettings();
    return UserSettings(
      defaultRadius: (map['defaultRadius'] as num?)?.toDouble() ?? 5000,
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'defaultRadius': defaultRadius,
      'notificationsEnabled': notificationsEnabled,
    };
  }

  UserSettings copyWith({
    double? defaultRadius,
    bool? notificationsEnabled,
  }) {
    return UserSettings(
      defaultRadius: defaultRadius ?? this.defaultRadius,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
