class LevelModel {
  final int level;
  final int minXp;
  final int maxXp;
  final String title;

  const LevelModel({
    required this.level,
    required this.minXp,
    required this.maxXp,
    required this.title,
  });

  static const List<LevelModel> levels = [
    LevelModel(level: 1, minXp: 0, maxXp: 99, title: 'Newbie Explorer'),
    LevelModel(level: 2, minXp: 100, maxXp: 399, title: 'Curious Wanderer'),
    LevelModel(level: 3, minXp: 400, maxXp: 899, title: 'Local Guide'),
    LevelModel(level: 4, minXp: 900, maxXp: 1599, title: 'City Expert'),
    LevelModel(level: 5, minXp: 1600, maxXp: 2499, title: 'Regional Master'),
    LevelModel(level: 6, minXp: 2500, maxXp: 3599, title: 'National Hero'),
    LevelModel(level: 7, minXp: 3600, maxXp: 4899, title: 'Continental Pioneer'),
    LevelModel(level: 8, minXp: 4900, maxXp: 6399, title: 'World Traveler'),
    LevelModel(level: 9, minXp: 6400, maxXp: 8099, title: 'Globe Trotter'),
    LevelModel(level: 10, minXp: 8100, maxXp: 999999, title: 'Legendary Explorer'),
  ];

  static LevelModel fromXp(int xp) {
    for (final level in levels.reversed) {
      if (xp >= level.minXp) {
        return level;
      }
    }
    return levels.first;
  }

  static int xpForLevel(int level) {
    final levelModel = levels.firstWhere(
      (l) => l.level == level,
      orElse: () => levels.last,
    );
    return levelModel.minXp;
  }

  static int xpToNextLevel(int currentXp) {
    final currentLevel = fromXp(currentXp);
    if (currentLevel.level >= 10) return 0;
    return currentLevel.maxXp + 1 - currentXp;
  }

  static double progressToNextLevel(int currentXp) {
    final currentLevel = fromXp(currentXp);
    if (currentLevel.level >= 10) return 1.0;
    final xpIntoLevel = currentXp - currentLevel.minXp;
    final levelRange = currentLevel.maxXp - currentLevel.minXp + 1;
    return xpIntoLevel / levelRange;
  }
}
