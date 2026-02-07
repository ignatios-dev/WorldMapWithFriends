import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

interface LevelInfo {
  level: number;
  title: string;
  minXp: number;
  maxXp: number;
}

const LEVELS: LevelInfo[] = [
  { level: 1, title: 'Newbie Explorer', minXp: 0, maxXp: 99 },
  { level: 2, title: 'Curious Wanderer', minXp: 100, maxXp: 399 },
  { level: 3, title: 'Local Guide', minXp: 400, maxXp: 899 },
  { level: 4, title: 'City Expert', minXp: 900, maxXp: 1599 },
  { level: 5, title: 'Regional Master', minXp: 1600, maxXp: 2499 },
  { level: 6, title: 'National Hero', minXp: 2500, maxXp: 3599 },
  { level: 7, title: 'Continental Pioneer', minXp: 3600, maxXp: 4899 },
  { level: 8, title: 'World Traveler', minXp: 4900, maxXp: 6399 },
  { level: 9, title: 'Globe Trotter', minXp: 6400, maxXp: 8099 },
  { level: 10, title: 'Legendary Explorer', minXp: 8100, maxXp: 999999 },
];

/**
 * Detect and handle level up events.
 */
export const onLevelUp = functions.firestore
  .document('lobbies/{lobbyId}')
  .onUpdate(async (change, context) => {
    const { lobbyId } = context.params;
    const beforeData = change.before.data();
    const afterData = change.after.data();

    // Find users who leveled up
    for (const userId of Object.keys(afterData.members || {})) {
      const beforeMember = beforeData.members?.[userId];
      const afterMember = afterData.members?.[userId];

      if (!beforeMember || !afterMember) continue;

      const beforeLevel = beforeMember.level || 1;
      const afterLevel = afterMember.level || 1;

      if (afterLevel > beforeLevel) {
        await handleLevelUp(userId, lobbyId, beforeLevel, afterLevel);
      }
    }
  });

async function handleLevelUp(
  userId: string,
  lobbyId: string,
  oldLevel: number,
  newLevel: number
) {
  try {
    const levelInfo = getLevelInfo(newLevel);

    // Log activity
    await db.collection('lobbies').doc(lobbyId).collection('activities').add({
      userId,
      type: 'levelUp',
      metadata: {
        oldLevel,
        newLevel,
        title: levelInfo.title,
      },
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Get user's FCM token for push notification
    const userDoc = await db.collection('users').doc(userId).get();
    const userData = userDoc.data();

    if (userData?.fcmToken && userData?.settings?.notificationsEnabled) {
      await admin.messaging().send({
        token: userData.fcmToken,
        notification: {
          title: 'Level Up!',
          body: `Congratulations! You've reached level ${newLevel}: ${levelInfo.title}`,
        },
        data: {
          type: 'levelUp',
          level: String(newLevel),
          title: levelInfo.title,
        },
      });
    }

    console.log(`User ${userId} leveled up from ${oldLevel} to ${newLevel}`);
  } catch (error) {
    console.error('Error handling level up:', error);
  }
}

function getLevelInfo(level: number): LevelInfo {
  return LEVELS.find((l) => l.level === level) || LEVELS[LEVELS.length - 1];
}

/**
 * Calculate XP needed for next level.
 */
export const getXpForNextLevel = functions.https.onCall(
  async (data: { currentXp: number }) => {
    const { currentXp } = data;
    const currentLevel = Math.floor(Math.sqrt(currentXp / 100)) + 1;
    const currentLevelInfo = getLevelInfo(currentLevel);

    if (currentLevel >= 10) {
      return {
        currentLevel,
        currentTitle: currentLevelInfo.title,
        xpToNextLevel: 0,
        progress: 1,
        isMaxLevel: true,
      };
    }

    const xpIntoLevel = currentXp - currentLevelInfo.minXp;
    const levelRange = currentLevelInfo.maxXp - currentLevelInfo.minXp + 1;
    const progress = xpIntoLevel / levelRange;
    const xpToNextLevel = currentLevelInfo.maxXp + 1 - currentXp;

    return {
      currentLevel,
      currentTitle: currentLevelInfo.title,
      xpToNextLevel,
      progress,
      isMaxLevel: false,
    };
  }
);
