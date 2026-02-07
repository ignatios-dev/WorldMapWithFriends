import * as admin from 'firebase-admin';

admin.initializeApp();

// Export functions from different modules
export * from './auth/onUserCreate';
export * from './gamification/calculateXp';
export * from './gamification/checkAchievements';
export * from './gamification/levelUp';
export * from './notifications/sendPushNotification';
