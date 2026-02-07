import 'package:cloud_firestore/cloud_firestore.dart';

import 'marker_type.dart';

class MarkerModel {
  final String id;
  final String lobbyId;
  final String createdBy;
  final String createdByName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final GeoPoint location;
  final String? placeId;
  final String title;
  final String description;
  final MarkerType type;
  final String? markerTypeId;
  final int? rating;
  final List<String> photos;
  final Map<String, dynamic> customFields;
  final Map<String, String> reactions;
  final List<MarkerComment> comments;

  const MarkerModel({
    required this.id,
    required this.lobbyId,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
    required this.updatedAt,
    required this.location,
    this.placeId,
    required this.title,
    this.description = '',
    this.type = MarkerType.visited,
    this.markerTypeId,
    this.rating,
    this.photos = const [],
    this.customFields = const {},
    this.reactions = const {},
    this.comments = const [],
  });

  factory MarkerModel.fromFirestore(DocumentSnapshot doc, String lobbyId) {
    final data = doc.data() as Map<String, dynamic>;

    final commentsData = data['comments'] as List<dynamic>? ?? [];
    final comments = commentsData
        .map((e) => MarkerComment.fromMap(e as Map<String, dynamic>))
        .toList();

    final reactionsData = data['reactions'] as Map<String, dynamic>? ?? {};
    final reactions = reactionsData.map(
      (key, value) => MapEntry(key, value as String),
    );

    return MarkerModel(
      id: doc.id,
      lobbyId: lobbyId,
      createdBy: data['createdBy'] as String? ?? '',
      createdByName: data['createdByName'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      location: data['location'] as GeoPoint? ?? const GeoPoint(0, 0),
      placeId: data['placeId'] as String?,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      type: MarkerType.fromString(data['type'] as String? ?? 'visited'),
      markerTypeId: data['markerTypeId'] as String?,
      rating: data['rating'] as int?,
      photos: List<String>.from(data['photos'] ?? []),
      customFields: Map<String, dynamic>.from(data['customFields'] ?? {}),
      reactions: reactions,
      comments: comments,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'createdBy': createdBy,
      'createdByName': createdByName,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'location': location,
      'placeId': placeId,
      'title': title,
      'description': description,
      'type': type.name,
      'markerTypeId': markerTypeId,
      'rating': rating,
      'photos': photos,
      'customFields': customFields,
      'reactions': reactions,
      'comments': comments.map((c) => c.toMap()).toList(),
    };
  }

  MarkerModel copyWith({
    String? id,
    String? lobbyId,
    String? createdBy,
    String? createdByName,
    DateTime? createdAt,
    DateTime? updatedAt,
    GeoPoint? location,
    String? placeId,
    String? title,
    String? description,
    MarkerType? type,
    String? markerTypeId,
    int? rating,
    List<String>? photos,
    Map<String, dynamic>? customFields,
    Map<String, String>? reactions,
    List<MarkerComment>? comments,
  }) {
    return MarkerModel(
      id: id ?? this.id,
      lobbyId: lobbyId ?? this.lobbyId,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      location: location ?? this.location,
      placeId: placeId ?? this.placeId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      markerTypeId: markerTypeId ?? this.markerTypeId,
      rating: rating ?? this.rating,
      photos: photos ?? this.photos,
      customFields: customFields ?? this.customFields,
      reactions: reactions ?? this.reactions,
      comments: comments ?? this.comments,
    );
  }

  double get latitude => location.latitude;
  double get longitude => location.longitude;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MarkerModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class MarkerComment {
  final String userId;
  final String userName;
  final String text;
  final DateTime createdAt;

  const MarkerComment({
    required this.userId,
    required this.userName,
    required this.text,
    required this.createdAt,
  });

  factory MarkerComment.fromMap(Map<String, dynamic> map) {
    return MarkerComment(
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      text: map['text'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
