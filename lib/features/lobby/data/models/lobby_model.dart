import 'package:cloud_firestore/cloud_firestore.dart';

import 'lobby_member_model.dart';

class LobbyModel {
  final String id;
  final String name;
  final String code;
  final String createdBy;
  final DateTime createdAt;
  final Map<String, LobbyMemberModel> members;
  final List<CustomMarkerType> customMarkerTypes;
  final LobbySettings settings;

  const LobbyModel({
    required this.id,
    required this.name,
    required this.code,
    required this.createdBy,
    required this.createdAt,
    this.members = const {},
    this.customMarkerTypes = const [],
    this.settings = const LobbySettings(),
  });

  factory LobbyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final membersData = data['members'] as Map<String, dynamic>? ?? {};
    final members = membersData.map(
      (key, value) => MapEntry(
        key,
        LobbyMemberModel.fromMap(key, value as Map<String, dynamic>),
      ),
    );

    final customTypesData = data['customMarkerTypes'] as List<dynamic>? ?? [];
    final customMarkerTypes = customTypesData
        .map((e) => CustomMarkerType.fromMap(e as Map<String, dynamic>))
        .toList();

    return LobbyModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      code: data['code'] as String? ?? '',
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      members: members,
      customMarkerTypes: customMarkerTypes,
      settings: LobbySettings.fromMap(data['settings'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'code': code,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'members': members.map((key, value) => MapEntry(key, value.toMap())),
      'customMarkerTypes': customMarkerTypes.map((e) => e.toMap()).toList(),
      'settings': settings.toMap(),
    };
  }

  LobbyModel copyWith({
    String? id,
    String? name,
    String? code,
    String? createdBy,
    DateTime? createdAt,
    Map<String, LobbyMemberModel>? members,
    List<CustomMarkerType>? customMarkerTypes,
    LobbySettings? settings,
  }) {
    return LobbyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      members: members ?? this.members,
      customMarkerTypes: customMarkerTypes ?? this.customMarkerTypes,
      settings: settings ?? this.settings,
    );
  }

  bool isAdmin(String userId) => members[userId]?.role == LobbyRole.admin;

  int get memberCount => members.length;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LobbyModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class LobbySettings {
  final bool isPublic;
  final int maxMembers;

  const LobbySettings({
    this.isPublic = false,
    this.maxMembers = 50,
  });

  factory LobbySettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const LobbySettings();
    return LobbySettings(
      isPublic: map['isPublic'] as bool? ?? false,
      maxMembers: map['maxMembers'] as int? ?? 50,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'isPublic': isPublic,
      'maxMembers': maxMembers,
    };
  }

  LobbySettings copyWith({
    bool? isPublic,
    int? maxMembers,
  }) {
    return LobbySettings(
      isPublic: isPublic ?? this.isPublic,
      maxMembers: maxMembers ?? this.maxMembers,
    );
  }
}

class CustomMarkerType {
  final String id;
  final String name;
  final String icon;
  final String color;
  final List<CustomField> customFields;

  const CustomMarkerType({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.customFields = const [],
  });

  factory CustomMarkerType.fromMap(Map<String, dynamic> map) {
    final fieldsData = map['customFields'] as List<dynamic>? ?? [];
    final customFields = fieldsData
        .map((e) => CustomField.fromMap(e as Map<String, dynamic>))
        .toList();

    return CustomMarkerType(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      icon: map['icon'] as String? ?? 'place',
      color: map['color'] as String? ?? '#6366F1',
      customFields: customFields,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'customFields': customFields.map((e) => e.toMap()).toList(),
    };
  }

  CustomMarkerType copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    List<CustomField>? customFields,
  }) {
    return CustomMarkerType(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      customFields: customFields ?? this.customFields,
    );
  }
}

class CustomField {
  final String name;
  final CustomFieldType type;

  const CustomField({
    required this.name,
    required this.type,
  });

  factory CustomField.fromMap(Map<String, dynamic> map) {
    return CustomField(
      name: map['name'] as String? ?? '',
      type: CustomFieldType.fromString(map['type'] as String? ?? 'text'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
    };
  }
}

enum CustomFieldType {
  text,
  rating,
  boolean,
  number;

  static CustomFieldType fromString(String value) {
    return CustomFieldType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CustomFieldType.text,
    );
  }
}
