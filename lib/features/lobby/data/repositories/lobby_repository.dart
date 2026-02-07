import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/utils/helpers.dart';
import '../models/lobby_model.dart';
import '../models/lobby_member_model.dart';

class LobbyRepository {
  final FirebaseFirestore _firestore;

  LobbyRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _lobbiesCollection =>
      _firestore.collection(FirebaseCollections.lobbies);

  Future<LobbyModel> createLobby({
    required String name,
    required String createdBy,
  }) async {
    try {
      // Generate unique code
      String code;
      bool codeExists = true;
      int attempts = 0;

      do {
        code = Helpers.generateLobbyCode();
        final existing = await _lobbiesCollection
            .where('code', isEqualTo: code)
            .limit(1)
            .get();
        codeExists = existing.docs.isNotEmpty;
        attempts++;
      } while (codeExists && attempts < 10);

      if (codeExists) {
        throw const LobbyException(
          message: 'Could not generate a unique lobby code. Please try again.',
        );
      }

      final docRef = _lobbiesCollection.doc();
      final lobby = LobbyModel(
        id: docRef.id,
        name: name,
        code: code,
        createdBy: createdBy,
        createdAt: DateTime.now(),
        members: {
          createdBy: LobbyMemberModel(
            odinguserId: createdBy,
            role: LobbyRole.admin,
            joinedAt: DateTime.now(),
          ),
        },
      );

      await docRef.set(lobby.toFirestore());

      return lobby;
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<LobbyModel?> getLobbyByCode(String code) async {
    try {
      final query = await _lobbiesCollection
          .where('code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;

      return LobbyModel.fromFirestore(query.docs.first);
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<LobbyModel?> getLobby(String lobbyId) async {
    try {
      final doc = await _lobbiesCollection.doc(lobbyId).get();
      if (!doc.exists) return null;
      return LobbyModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Stream<LobbyModel?> lobbyStream(String lobbyId) {
    return _lobbiesCollection
        .doc(lobbyId)
        .snapshots()
        .map((doc) => doc.exists ? LobbyModel.fromFirestore(doc) : null);
  }

  Stream<List<LobbyModel>> userLobbiesStream(List<String> lobbyIds) {
    if (lobbyIds.isEmpty) return Stream.value([]);

    return _lobbiesCollection
        .where(FieldPath.documentId, whereIn: lobbyIds)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => LobbyModel.fromFirestore(doc)).toList());
  }

  Future<void> joinLobby({
    required String lobbyId,
    required String userId,
  }) async {
    try {
      final memberData = LobbyMemberModel(
        odinguserId: userId,
        role: LobbyRole.member,
        joinedAt: DateTime.now(),
      );

      await _lobbiesCollection.doc(lobbyId).update({
        'members.$userId': memberData.toMap(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> leaveLobby({
    required String lobbyId,
    required String userId,
  }) async {
    try {
      await _lobbiesCollection.doc(lobbyId).update({
        'members.$userId': FieldValue.delete(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> updateLobby(LobbyModel lobby) async {
    try {
      await _lobbiesCollection.doc(lobby.id).update(lobby.toFirestore());
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> deleteLobby(String lobbyId) async {
    try {
      // Delete all markers subcollection first
      final markersSnapshot = await _lobbiesCollection
          .doc(lobbyId)
          .collection(FirebaseCollections.markers)
          .get();

      final batch = _firestore.batch();
      for (final doc in markersSnapshot.docs) {
        batch.delete(doc.reference);
      }

      batch.delete(_lobbiesCollection.doc(lobbyId));
      await batch.commit();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> updateMemberRole({
    required String lobbyId,
    required String userId,
    required LobbyRole role,
  }) async {
    try {
      await _lobbiesCollection.doc(lobbyId).update({
        'members.$userId.role': role.name,
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> updateMemberXp({
    required String lobbyId,
    required String userId,
    required int xp,
    required int level,
  }) async {
    try {
      await _lobbiesCollection.doc(lobbyId).update({
        'members.$userId.xp': xp,
        'members.$userId.level': level,
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> addCustomMarkerType({
    required String lobbyId,
    required CustomMarkerType markerType,
  }) async {
    try {
      await _lobbiesCollection.doc(lobbyId).update({
        'customMarkerTypes': FieldValue.arrayUnion([markerType.toMap()]),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> removeCustomMarkerType({
    required String lobbyId,
    required String markerTypeId,
  }) async {
    try {
      final lobby = await getLobby(lobbyId);
      if (lobby == null) return;

      final updatedTypes = lobby.customMarkerTypes
          .where((type) => type.id != markerTypeId)
          .toList();

      await _lobbiesCollection.doc(lobbyId).update({
        'customMarkerTypes': updatedTypes.map((e) => e.toMap()).toList(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }
}
