import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../models/marker_model.dart';
import '../models/marker_type.dart';

class MarkerRepository {
  final FirebaseFirestore _firestore;

  MarkerRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _markersCollection(String lobbyId) {
    return _firestore
        .collection(FirebaseCollections.lobbies)
        .doc(lobbyId)
        .collection(FirebaseCollections.markers);
  }

  Stream<List<MarkerModel>> markersStream(String lobbyId) {
    return _markersCollection(lobbyId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MarkerModel.fromFirestore(doc, lobbyId))
            .toList());
  }

  Stream<MarkerModel?> markerStream(String lobbyId, String markerId) {
    return _markersCollection(lobbyId)
        .doc(markerId)
        .snapshots()
        .map((doc) => doc.exists ? MarkerModel.fromFirestore(doc, lobbyId) : null);
  }

  Future<MarkerModel> createMarker({
    required String lobbyId,
    required String createdBy,
    required String createdByName,
    required double latitude,
    required double longitude,
    required String title,
    required String description,
    required String type,
    String? markerTypeId,
    int? rating,
    Map<String, dynamic>? customFields,
    String? placeId,
  }) async {
    try {
      final docRef = _markersCollection(lobbyId).doc();
      final now = DateTime.now();

      final marker = MarkerModel(
        id: docRef.id,
        lobbyId: lobbyId,
        createdBy: createdBy,
        createdByName: createdByName,
        createdAt: now,
        updatedAt: now,
        location: GeoPoint(latitude, longitude),
        placeId: placeId,
        title: title,
        description: description,
        type: MarkerType.fromString(type),
        markerTypeId: markerTypeId,
        rating: rating,
        customFields: customFields ?? {},
      );

      await docRef.set(marker.toFirestore());

      return marker;
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> updateMarker(MarkerModel marker) async {
    try {
      await _markersCollection(marker.lobbyId).doc(marker.id).update(
            marker.copyWith(updatedAt: DateTime.now()).toFirestore(),
          );
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> deleteMarker(String lobbyId, String markerId) async {
    try {
      await _markersCollection(lobbyId).doc(markerId).delete();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> addReaction({
    required String lobbyId,
    required String markerId,
    required String odinguserId,
    required String emoji,
  }) async {
    try {
      await _markersCollection(lobbyId).doc(markerId).update({
        'reactions.$odinguserId': emoji,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> removeReaction({
    required String lobbyId,
    required String markerId,
    required String odinguserId,
  }) async {
    try {
      await _markersCollection(lobbyId).doc(markerId).update({
        'reactions.$odinguserId': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> addComment({
    required String lobbyId,
    required String markerId,
    required MarkerComment comment,
  }) async {
    try {
      await _markersCollection(lobbyId).doc(markerId).update({
        'comments': FieldValue.arrayUnion([comment.toMap()]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> addPhoto({
    required String lobbyId,
    required String markerId,
    required String photoUrl,
  }) async {
    try {
      await _markersCollection(lobbyId).doc(markerId).update({
        'photos': FieldValue.arrayUnion([photoUrl]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> removePhoto({
    required String lobbyId,
    required String markerId,
    required String photoUrl,
  }) async {
    try {
      await _markersCollection(lobbyId).doc(markerId).update({
        'photos': FieldValue.arrayRemove([photoUrl]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<List<MarkerModel>> getMarkersInRadius({
    required String lobbyId,
    required double centerLat,
    required double centerLng,
    required double radiusInMeters,
  }) async {
    // Firestore doesn't support geospatial queries natively,
    // so we'll fetch all markers and filter client-side.
    // For production, consider using GeoFlutterFire or similar.
    try {
      final snapshot = await _markersCollection(lobbyId).get();
      final markers = snapshot.docs
          .map((doc) => MarkerModel.fromFirestore(doc, lobbyId))
          .toList();

      return markers.where((marker) {
        final distance = _calculateDistance(
          centerLat,
          centerLng,
          marker.latitude,
          marker.longitude,
        );
        return distance <= radiusInMeters;
      }).toList();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  // Haversine formula for distance calculation
  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000; // meters
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = _sin(dLat / 2) * _sin(dLat / 2) +
        _cos(_toRadians(lat1)) *
            _cos(_toRadians(lat2)) *
            _sin(dLon / 2) *
            _sin(dLon / 2);
    final c = 2 * _atan2(_sqrt(a), _sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degree) => degree * 3.141592653589793 / 180;
  double _sin(double x) => _sinTable(x);
  double _cos(double x) => _sinTable(x + 3.141592653589793 / 2);
  double _sqrt(double x) => x < 0 ? 0 : _sqrtNewton(x);
  double _atan2(double y, double x) {
    if (x > 0) return _atan(y / x);
    if (x < 0 && y >= 0) return _atan(y / x) + 3.141592653589793;
    if (x < 0 && y < 0) return _atan(y / x) - 3.141592653589793;
    if (x == 0 && y > 0) return 3.141592653589793 / 2;
    if (x == 0 && y < 0) return -3.141592653589793 / 2;
    return 0;
  }

  double _sinTable(double x) {
    x = x % (2 * 3.141592653589793);
    if (x < 0) x += 2 * 3.141592653589793;
    double result = x;
    double term = x;
    for (int i = 1; i < 10; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  double _sqrtNewton(double x) {
    if (x == 0) return 0;
    double guess = x / 2;
    for (int i = 0; i < 10; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }

  double _atan(double x) {
    if (x.abs() > 1) {
      return (x > 0 ? 1 : -1) * (3.141592653589793 / 2 - _atan(1 / x.abs()));
    }
    double result = x;
    double term = x;
    for (int i = 1; i < 20; i++) {
      term *= -x * x;
      result += term / (2 * i + 1);
    }
    return result;
  }
}
