import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

interface XpEventConfig {
  type: string;
  xp: number;
}

const XP_EVENTS: Record<string, XpEventConfig> = {
  markerAdded: { type: 'markerAdded', xp: 10 },
  photoAdded: { type: 'photoAdded', xp: 5 },
  commentAdded: { type: 'commentAdded', xp: 3 },
  reactionReceived: { type: 'reactionReceived', xp: 1 },
  firstMarkerInLobby: { type: 'firstMarkerInLobby', xp: 20 },
  tenMarkersInLobby: { type: 'tenMarkersInLobby', xp: 50 },
  hundredMarkersInLobby: { type: 'hundredMarkersInLobby', xp: 200 },
};

/**
 * Triggered when a new marker is created.
 * Awards XP to the user who created the marker.
 */
export const onMarkerCreate = functions.firestore
  .document('lobbies/{lobbyId}/markers/{markerId}')
  .onCreate(async (snapshot, context) => {
    const { lobbyId } = context.params;
    const markerData = snapshot.data();
    const userId = markerData.createdBy;

    if (!userId) {
      console.log('No createdBy field found in marker');
      return;
    }

    try {
      // Get current XP
      const lobbyDoc = await db.collection('lobbies').doc(lobbyId).get();
      const lobbyData = lobbyDoc.data();

      if (!lobbyData?.members?.[userId]) {
        console.log(`User ${userId} not found in lobby ${lobbyId}`);
        return;
      }

      const currentXp = lobbyData.members[userId].xp || 0;
      let xpToAdd = XP_EVENTS.markerAdded.xp;

      // Check for milestone bonuses
      const markersSnapshot = await db
        .collection('lobbies')
        .doc(lobbyId)
        .collection('markers')
        .where('createdBy', '==', userId)
        .get();

      const markerCount = markersSnapshot.size;

      if (markerCount === 1) {
        xpToAdd += XP_EVENTS.firstMarkerInLobby.xp;
        console.log(`First marker bonus for user ${userId}`);
      } else if (markerCount === 10) {
        xpToAdd += XP_EVENTS.tenMarkersInLobby.xp;
        console.log(`10 markers milestone for user ${userId}`);
      } else if (markerCount === 100) {
        xpToAdd += XP_EVENTS.hundredMarkersInLobby.xp;
        console.log(`100 markers milestone for user ${userId}`);
      }

      const newXp = currentXp + xpToAdd;
      const newLevel = calculateLevel(newXp);

      // Update user's XP in lobby
      await db.collection('lobbies').doc(lobbyId).update({
        [`members.${userId}.xp`]: newXp,
        [`members.${userId}.level`]: newLevel,
      });

      // Log activity
      await logActivity(lobbyId, {
        userId,
        userName: markerData.createdByName,
        type: 'markerAdded',
        targetId: snapshot.id,
        targetTitle: markerData.title,
      });

      console.log(`Added ${xpToAdd} XP to user ${userId}. New total: ${newXp}`);
      return { xpAdded: xpToAdd, newXp, newLevel };
    } catch (error) {
      console.error('Error calculating XP:', error);
      throw error;
    }
  });

/**
 * Triggered when a comment is added to a marker.
 */
export const onCommentAdd = functions.firestore
  .document('lobbies/{lobbyId}/markers/{markerId}')
  .onUpdate(async (change, context) => {
    const { lobbyId } = context.params;
    const beforeData = change.before.data();
    const afterData = change.after.data();

    // Check if comments were added
    const beforeComments = beforeData.comments || [];
    const afterComments = afterData.comments || [];

    if (afterComments.length <= beforeComments.length) {
      return; // No new comments
    }

    const newComment = afterComments[afterComments.length - 1];
    const userId = newComment.userId;

    if (!userId) return;

    try {
      const lobbyDoc = await db.collection('lobbies').doc(lobbyId).get();
      const lobbyData = lobbyDoc.data();

      if (!lobbyData?.members?.[userId]) return;

      const currentXp = lobbyData.members[userId].xp || 0;
      const xpToAdd = XP_EVENTS.commentAdded.xp;
      const newXp = currentXp + xpToAdd;
      const newLevel = calculateLevel(newXp);

      await db.collection('lobbies').doc(lobbyId).update({
        [`members.${userId}.xp`]: newXp,
        [`members.${userId}.level`]: newLevel,
      });

      console.log(`Added ${xpToAdd} XP for comment to user ${userId}`);
    } catch (error) {
      console.error('Error adding XP for comment:', error);
    }
  });

/**
 * Calculate level from XP.
 * Formula: level = floor(sqrt(xp / 100)) + 1
 */
function calculateLevel(xp: number): number {
  return Math.floor(Math.sqrt(xp / 100)) + 1;
}

/**
 * Log an activity event.
 */
async function logActivity(
  lobbyId: string,
  data: {
    userId: string;
    userName: string;
    type: string;
    targetId?: string;
    targetTitle?: string;
  }
) {
  await db.collection('lobbies').doc(lobbyId).collection('activities').add({
    ...data,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}
