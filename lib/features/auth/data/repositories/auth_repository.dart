import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(FirebaseCollections.users);

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await _getOrCreateUser(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<UserModel> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user!.updateDisplayName(displayName);

      return await _createUser(
        credential.user!,
        displayName: displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<UserModel> signInWithGoogle() async {
    try {
      UserCredential credential;

      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider();
        credential = await _auth.signInWithPopup(googleProvider);
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          throw const AuthException(message: 'Google sign-in cancelled');
        }

        final googleAuth = await googleUser.authentication;
        final authCredential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        credential = await _auth.signInWithCredential(authCredential);
      }

      return await _getOrCreateUser(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<UserModel> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final credential = await _auth.signInWithCredential(oauthCredential);

      String? displayName;
      if (appleCredential.givenName != null) {
        displayName =
            '${appleCredential.givenName} ${appleCredential.familyName ?? ''}'
                .trim();
      }

      return await _getOrCreateUser(
        credential.user!,
        displayName: displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<UserModel> _getOrCreateUser(
    User firebaseUser, {
    String? displayName,
  }) async {
    final doc = await _usersCollection.doc(firebaseUser.uid).get();

    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }

    return await _createUser(
      firebaseUser,
      displayName: displayName,
    );
  }

  Future<UserModel> _createUser(
    User firebaseUser, {
    String? displayName,
  }) async {
    final user = UserModel(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName:
          displayName ?? firebaseUser.displayName ?? firebaseUser.email ?? '',
      photoUrl: firebaseUser.photoURL,
      createdAt: DateTime.now(),
      lobbies: [],
    );

    await _usersCollection.doc(user.id).set(user.toFirestore());

    return user;
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Stream<UserModel?> userStream(String userId) {
    return _usersCollection
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _usersCollection.doc(user.id).update(user.toFirestore());
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> setCurrentLobby(String userId, String? lobbyId) async {
    try {
      await _usersCollection.doc(userId).update({
        'currentLobbyId': lobbyId,
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> addLobbyToUser(String userId, String lobbyId) async {
    try {
      await _usersCollection.doc(userId).update({
        'lobbies': FieldValue.arrayUnion([lobbyId]),
        'currentLobbyId': lobbyId,
      });
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }

  Future<void> removeLobbyFromUser(String userId, String lobbyId) async {
    try {
      final user = await getUser(userId);
      if (user == null) return;

      final updates = <String, dynamic>{
        'lobbies': FieldValue.arrayRemove([lobbyId]),
      };

      if (user.currentLobbyId == lobbyId) {
        final remainingLobbies =
            user.lobbies.where((id) => id != lobbyId).toList();
        updates['currentLobbyId'] =
            remainingLobbies.isNotEmpty ? remainingLobbies.first : null;
      }

      await _usersCollection.doc(userId).update(updates);
    } on FirebaseException catch (e) {
      throw FirestoreException.fromFirebase(e);
    }
  }
}
