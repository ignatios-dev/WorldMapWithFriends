import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

interface NotificationPayload {
  title: string;
  body: string;
  data?: Record<string, string>;
}

/**
 * Send push notification when a new marker is added.
 */
export const onNewMarker = functions.firestore
  .document('lobbies/{lobbyId}/markers/{markerId}')
  .onCreate(async (snapshot, context) => {
    const { lobbyId } = context.params;
    const markerData = snapshot.data();

    try {
      // Get lobby members
      const lobbyDoc = await db.collection('lobbies').doc(lobbyId).get();
      const lobbyData = lobbyDoc.data();

      if (!lobbyData?.members) return;

      const creatorId = markerData.createdBy;
      const memberIds = Object.keys(lobbyData.members).filter(
        (id) => id !== creatorId
      );

      if (memberIds.length === 0) return;

      // Get FCM tokens for members
      const tokens: string[] = [];
      for (const memberId of memberIds) {
        const userDoc = await db.collection('users').doc(memberId).get();
        const userData = userDoc.data();

        if (
          userData?.fcmToken &&
          userData?.settings?.notificationsEnabled !== false
        ) {
          tokens.push(userData.fcmToken);
        }
      }

      if (tokens.length === 0) return;

      // Send notification
      const message: admin.messaging.MulticastMessage = {
        tokens,
        notification: {
          title: `New marker in ${lobbyData.name}`,
          body: `${markerData.createdByName} added "${markerData.title}"`,
        },
        data: {
          type: 'newMarker',
          lobbyId,
          markerId: snapshot.id,
        },
      };

      const response = await admin.messaging().sendEachForMulticast(message);
      console.log(
        `Sent ${response.successCount} notifications for new marker`
      );

      // Handle failed tokens
      if (response.failureCount > 0) {
        const failedTokens: string[] = [];
        response.responses.forEach((resp, idx) => {
          if (!resp.success) {
            failedTokens.push(tokens[idx]);
          }
        });
        console.log('Failed tokens:', failedTokens);
      }
    } catch (error) {
      console.error('Error sending new marker notification:', error);
    }
  });

/**
 * Send push notification when someone comments on a marker.
 */
export const onNewComment = functions.firestore
  .document('lobbies/{lobbyId}/markers/{markerId}')
  .onUpdate(async (change, context) => {
    const { lobbyId, markerId } = context.params;
    const beforeData = change.before.data();
    const afterData = change.after.data();

    // Check if a comment was added
    const beforeComments = beforeData.comments || [];
    const afterComments = afterData.comments || [];

    if (afterComments.length <= beforeComments.length) return;

    const newComment = afterComments[afterComments.length - 1];
    const markerCreatorId = afterData.createdBy;
    const commenterId = newComment.userId;

    // Don't notify if the marker creator commented on their own marker
    if (markerCreatorId === commenterId) return;

    try {
      // Get marker creator's FCM token
      const userDoc = await db.collection('users').doc(markerCreatorId).get();
      const userData = userDoc.data();

      if (
        !userData?.fcmToken ||
        userData?.settings?.notificationsEnabled === false
      ) {
        return;
      }

      const message: admin.messaging.Message = {
        token: userData.fcmToken,
        notification: {
          title: 'New comment on your marker',
          body: `${newComment.userName} commented: "${newComment.text.substring(0, 50)}${
            newComment.text.length > 50 ? '...' : ''
          }"`,
        },
        data: {
          type: 'newComment',
          lobbyId,
          markerId,
        },
      };

      await admin.messaging().send(message);
      console.log(`Sent comment notification to ${markerCreatorId}`);
    } catch (error) {
      console.error('Error sending comment notification:', error);
    }
  });

/**
 * Send push notification when someone reacts to a marker.
 */
export const onNewReaction = functions.firestore
  .document('lobbies/{lobbyId}/markers/{markerId}')
  .onUpdate(async (change, context) => {
    const { lobbyId, markerId } = context.params;
    const beforeData = change.before.data();
    const afterData = change.after.data();

    // Check if a reaction was added
    const beforeReactions = beforeData.reactions || {};
    const afterReactions = afterData.reactions || {};

    const newReactors = Object.keys(afterReactions).filter(
      (key) => !beforeReactions[key]
    );

    if (newReactors.length === 0) return;

    const markerCreatorId = afterData.createdBy;

    // Don't notify if the marker creator reacted to their own marker
    if (newReactors.includes(markerCreatorId)) return;

    try {
      const userDoc = await db.collection('users').doc(markerCreatorId).get();
      const userData = userDoc.data();

      if (
        !userData?.fcmToken ||
        userData?.settings?.notificationsEnabled === false
      ) {
        return;
      }

      const emoji = afterReactions[newReactors[0]];

      const message: admin.messaging.Message = {
        token: userData.fcmToken,
        notification: {
          title: 'New reaction on your marker',
          body: `Someone reacted ${emoji} to "${afterData.title}"`,
        },
        data: {
          type: 'newReaction',
          lobbyId,
          markerId,
        },
      };

      await admin.messaging().send(message);
      console.log(`Sent reaction notification to ${markerCreatorId}`);
    } catch (error) {
      console.error('Error sending reaction notification:', error);
    }
  });

/**
 * Callable function to send a custom notification.
 */
export const sendNotification = functions.https.onCall(
  async (
    data: {
      userId: string;
      notification: NotificationPayload;
    },
    context
  ) => {
    // Verify auth
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Must be authenticated'
      );
    }

    const { userId, notification } = data;

    try {
      const userDoc = await db.collection('users').doc(userId).get();
      const userData = userDoc.data();

      if (!userData?.fcmToken) {
        return { success: false, error: 'No FCM token found' };
      }

      if (userData?.settings?.notificationsEnabled === false) {
        return { success: false, error: 'Notifications disabled' };
      }

      const message: admin.messaging.Message = {
        token: userData.fcmToken,
        notification: {
          title: notification.title,
          body: notification.body,
        },
        data: notification.data,
      };

      await admin.messaging().send(message);
      return { success: true };
    } catch (error) {
      console.error('Error sending notification:', error);
      throw new functions.https.HttpsError(
        'internal',
        'Failed to send notification'
      );
    }
  }
);
