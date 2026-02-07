import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../models/activity_model.dart';

class SocialRepository {
  final FirebaseFirestore _firestore;

  SocialRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _activitiesCollection(
    String lobbyId,
  ) {
    return _firestore
        .collection(FirebaseCollections.lobbies)
        .doc(lobbyId)
        .collection(FirebaseCollections.activities);
  }

  Stream<List<ActivityModel>> activitiesStream(String lobbyId, {int limit = 50}) {
    return _activitiesCollection(lobbyId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ActivityModel.fromFirestore(doc))
            .toList());
  }

  Future<void> addActivity({
    required String lobbyId,
    required String odinguserId,
    required String userName,
    String? userPhotoUrl,
    required ActivityType type,
    String? targetId,
    String? targetTitle,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _activitiesCollection(lobbyId).add(ActivityModel(
        id: '',
        odinguserId: odinguserId,
        userName: userName,
        userPhotoUrl: userPhotoUrl,
        type: type,
        createdAt: DateTime.now(),
        targetId: targetId,
        targetTitle: targetTitle,
        metadata: metadata ?? {},
      ).toFirestore());
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<List<ActivityModel>> getRecentActivities(
    String lobbyId, {
    int limit = 20,
  }) async {
    try {
      final snapshot = await _activitiesCollection(lobbyId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ActivityModel.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<List<ActivityModel>> getUserActivities(
    String lobbyId,
    String odinguserId, {
    int limit = 20,
  }) async {
    try {
      final snapshot = await _activitiesCollection(lobbyId)
          .where('odinguserId', isEqualTo: odinguserId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ActivityModel.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }
}
