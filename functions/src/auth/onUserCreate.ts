import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

/**
 * Triggered when a new user is created in Firebase Auth.
 * Creates a corresponding user document in Firestore.
 */
export const onUserCreate = functions.auth.user().onCreate(async (user) => {
  const { uid, email, displayName, photoURL } = user;

  try {
    await db.collection('users').doc(uid).set({
      email: email || '',
      displayName: displayName || email?.split('@')[0] || 'User',
      photoUrl: photoURL || null,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      currentLobbyId: null,
      lobbies: [],
      settings: {
        defaultRadius: 5000,
        notificationsEnabled: true,
      },
    });

    console.log(`Created user document for ${uid}`);
    return { success: true };
  } catch (error) {
    console.error(`Error creating user document for ${uid}:`, error);
    throw error;
  }
});

/**
 * Triggered when a user is deleted from Firebase Auth.
 * Cleans up user data from Firestore.
 */
export const onUserDelete = functions.auth.user().onDelete(async (user) => {
  const { uid } = user;

  try {
    // Get user's lobbies
    const userDoc = await db.collection('users').doc(uid).get();
    const userData = userDoc.data();

    if (userData?.lobbies) {
      // Remove user from all lobbies
      const batch = db.batch();

      for (const lobbyId of userData.lobbies) {
        const lobbyRef = db.collection('lobbies').doc(lobbyId);
        batch.update(lobbyRef, {
          [`members.${uid}`]: admin.firestore.FieldValue.delete(),
        });
      }

      await batch.commit();
    }

    // Delete user document
    await db.collection('users').doc(uid).delete();

    // Delete user achievements subcollection
    const achievementsSnapshot = await db
      .collection('users')
      .doc(uid)
      .collection('achievements')
      .get();

    const deletePromises = achievementsSnapshot.docs.map((doc) =>
      doc.ref.delete()
    );
    await Promise.all(deletePromises);

    console.log(`Deleted user data for ${uid}`);
    return { success: true };
  } catch (error) {
    console.error(`Error deleting user data for ${uid}:`, error);
    throw error;
  }
});
