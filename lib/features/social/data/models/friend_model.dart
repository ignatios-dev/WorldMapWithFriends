import 'package:cloud_firestore/cloud_firestore.dart';

class FriendModel {
  final String odinguserId;
  final String displayName;
  final String? photoUrl;
  final DateTime addedAt;
  final bool isOnline;

  const FriendModel({
    required this.odinguserId,
    required this.displayName,
    this.photoUrl,
    required this.addedAt,
    this.isOnline = false,
  });

  factory FriendModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FriendModel(
      odinguserId: doc.id,
      displayName: data['displayName'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isOnline: data['isOnline'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'photoUrl': photoUrl,
      'addedAt': Timestamp.fromDate(addedAt),
      'isOnline': isOnline,
    };
  }
}
