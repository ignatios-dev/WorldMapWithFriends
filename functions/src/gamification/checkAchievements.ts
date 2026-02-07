import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

interface Achievement {
  id: string;
  name: string;
  description: string;
  icon: string;
  xpReward: number;
  condition: {
    type: string;
    value: number;
  };
}

/**
 * Check achievements when XP is updated.
 */
export const checkAchievements = functions.firestore
  .document('lobbies/{lobbyId}')
  .onUpdate(async (change, context) => {
    const { lobbyId } = context.params;
    const beforeData = change.before.data();
    const afterData = change.after.data();

    // Find users whose XP or level changed
    const usersToCheck: string[] = [];

    for (const userId of Object.keys(afterData.members || {})) {
      const beforeMember = beforeData.members?.[userId];
      const afterMember = afterData.members?.[userId];

      if (!beforeMember || !afterMember) continue;

      if (
        beforeMember.xp !== afterMember.xp ||
        beforeMember.level !== afterMember.level
      ) {
        usersToCheck.push(userId);
      }
    }

    if (usersToCheck.length === 0) return;

    try {
      // Get all achievements
      const achievementsSnapshot = await db.collection('achievements').get();
      const achievements: Achievement[] = achievementsSnapshot.docs.map(
        (doc) => ({
          id: doc.id,
          ...(doc.data() as Omit<Achievement, 'id'>),
        })
      );

      for (const userId of usersToCheck) {
        await checkUserAchievements(
          userId,
          lobbyId,
          afterData.members[userId],
          achievements
        );
      }
    } catch (error) {
      console.error('Error checking achievements:', error);
    }
  });

async function checkUserAchievements(
  userId: string,
  lobbyId: string,
  memberData: { xp: number; level: number },
  achievements: Achievement[]
) {
  // Get user's unlocked achievements
  const userAchievementsSnapshot = await db
    .collection('users')
    .doc(userId)
    .collection('achievements')
    .get();

  const unlockedIds = new Set(userAchievementsSnapshot.docs.map((doc) => doc.id));

  // Get user's stats
  const stats = await getUserStats(userId, lobbyId);

  for (const achievement of achievements) {
    if (unlockedIds.has(achievement.id)) continue;

    const shouldUnlock = checkCondition(achievement.condition, stats, memberData);

    if (shouldUnlock) {
      await unlockAchievement(userId, lobbyId, achievement, memberData);
    }
  }
}

async function getUserStats(
  userId: string,
  lobbyId: string
): Promise<Record<string, number>> {
  const stats: Record<string, number> = {};

  // Count markers
  const markersSnapshot = await db
    .collection('lobbies')
    .doc(lobbyId)
    .collection('markers')
    .where('createdBy', '==', userId)
    .get();

  stats.markersCount = markersSnapshot.size;

  // Count visited markers
  const visitedSnapshot = await db
    .collection('lobbies')
    .doc(lobbyId)
    .collection('markers')
    .where('createdBy', '==', userId)
    .where('type', '==', 'visited')
    .get();

  stats.visitsCount = visitedSnapshot.size;

  // Count requests
  const requestsSnapshot = await db
    .collection('lobbies')
    .doc(lobbyId)
    .collection('markers')
    .where('createdBy', '==', userId)
    .where('type', '==', 'request')
    .get();

  stats.requestsCount = requestsSnapshot.size;

  return stats;
}

function checkCondition(
  condition: { type: string; value: number },
  stats: Record<string, number>,
  memberData: { xp: number; level: number }
): boolean {
  switch (condition.type) {
    case 'markersCount':
      return stats.markersCount >= condition.value;
    case 'visitsCount':
      return stats.visitsCount >= condition.value;
    case 'requestsCount':
      return stats.requestsCount >= condition.value;
    case 'levelReached':
      return memberData.level >= condition.value;
    default:
      return false;
  }
}

async function unlockAchievement(
  userId: string,
  lobbyId: string,
  achievement: Achievement,
  memberData: { xp: number; level: number }
) {
  const batch = db.batch();

  // Add to user's achievements
  const achievementRef = db
    .collection('users')
    .doc(userId)
    .collection('achievements')
    .doc(achievement.id);

  batch.set(achievementRef, {
    unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // Add XP reward
  const newXp = memberData.xp + achievement.xpReward;
  const newLevel = Math.floor(Math.sqrt(newXp / 100)) + 1;

  const lobbyRef = db.collection('lobbies').doc(lobbyId);
  batch.update(lobbyRef, {
    [`members.${userId}.xp`]: newXp,
    [`members.${userId}.level`]: newLevel,
  });

  // Log activity
  const activityRef = db
    .collection('lobbies')
    .doc(lobbyId)
    .collection('activities')
    .doc();

  batch.set(activityRef, {
    userId,
    type: 'achievementUnlocked',
    targetId: achievement.id,
    targetTitle: achievement.name,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await batch.commit();

  console.log(`User ${userId} unlocked achievement: ${achievement.name}`);
}
