import '../models/achievement_model.dart';

// ─────────────────────────────────────────────
// ACHIEVEMENTS DATA
// 20 achievements across 5 categories:
//  1. First Steps    (4) — beginner milestones
//  2. Quiz Master    (4) — quiz performance
//  3. Duel Champion  (4) — duel victories
//  4. Explorer       (4) — continent mastery
//  5. Dedication     (4) — streak & consistency
// ─────────────────────────────────────────────

class AchievementsData {
  AchievementsData._();

  static final List<Achievement> all = [
    // ── Category 1: First Steps ──────────────────

    const Achievement(
      id: 'first_flag',
      title: 'First Flag',
      description: 'Answer your first question correctly',
      emoji: '🏳️',
      category: AchievementCategory.firstSteps,
      condition: AchievementCondition.correctAnswers,
      conditionValue: 1,
      xpReward: 20,
    ),

    const Achievement(
      id: 'flag_rookie',
      title: 'Flag Rookie',
      description: 'Complete your first quiz round',
      emoji: '🎮',
      category: AchievementCategory.firstSteps,
      condition: AchievementCondition.gamesPlayed,
      conditionValue: 1,
      xpReward: 30,
    ),

    const Achievement(
      id: 'first_duel',
      title: 'First Blood',
      description: 'Play your first duel against the AI',
      emoji: '⚔️',
      category: AchievementCategory.firstSteps,
      condition: AchievementCondition.duelsPlayed,
      conditionValue: 1,
      xpReward: 30,
    ),

    const Achievement(
      id: 'daily_starter',
      title: 'Daily Starter',
      description: 'Complete your first daily challenge',
      emoji: '📅',
      category: AchievementCategory.firstSteps,
      condition: AchievementCondition.dailyChallengesCompleted,
      conditionValue: 1,
      xpReward: 40,
    ),

    // ── Category 2: Quiz Master ──────────────────

    const Achievement(
      id: 'sharpshooter',
      title: 'Sharpshooter',
      description: 'Answer 50 questions correctly',
      emoji: '🎯',
      category: AchievementCategory.quizMaster,
      condition: AchievementCondition.correctAnswers,
      conditionValue: 50,
      xpReward: 60,
    ),

    const Achievement(
      id: 'century',
      title: 'Century',
      description: 'Answer 100 questions correctly',
      emoji: '💯',
      category: AchievementCategory.quizMaster,
      condition: AchievementCondition.correctAnswers,
      conditionValue: 100,
      xpReward: 100,
    ),

    const Achievement(
      id: 'perfect_round',
      title: 'Flawless',
      description: 'Complete a quiz round with 100% correct answers',
      emoji: '✨',
      category: AchievementCategory.quizMaster,
      condition: AchievementCondition.perfectRounds,
      conditionValue: 1,
      xpReward: 80,
    ),

    const Achievement(
      id: 'flag_scholar',
      title: 'Flag Scholar',
      description: 'Answer 500 questions correctly',
      emoji: '🎓',
      category: AchievementCategory.quizMaster,
      condition: AchievementCondition.correctAnswers,
      conditionValue: 500,
      xpReward: 200,
    ),

    // ── Category 3: Duel Champion ────────────────

    const Achievement(
      id: 'first_victory',
      title: 'First Victory',
      description: 'Win your first duel against the AI',
      emoji: '🏆',
      category: AchievementCategory.duelChampion,
      condition: AchievementCondition.duelsWon,
      conditionValue: 1,
      xpReward: 50,
    ),

    const Achievement(
      id: 'duel_veteran',
      title: 'Duel Veteran',
      description: 'Win 10 duels against the AI',
      emoji: '🥇',
      category: AchievementCategory.duelChampion,
      condition: AchievementCondition.duelsWon,
      conditionValue: 10,
      xpReward: 120,
    ),

    const Achievement(
      id: 'ai_slayer',
      title: 'AI Slayer',
      description: 'Win 25 duels against the AI',
      emoji: '🤖',
      category: AchievementCategory.duelChampion,
      condition: AchievementCondition.duelsWon,
      conditionValue: 25,
      xpReward: 200,
    ),

    const Achievement(
      id: 'undefeated',
      title: 'Undefeated',
      description: 'Win 50 duels against the AI',
      emoji: '👑',
      category: AchievementCategory.duelChampion,
      condition: AchievementCondition.duelsWon,
      conditionValue: 50,
      xpReward: 350,
    ),

    // ── Category 4: Explorer ─────────────────────

    const Achievement(
      id: 'africa_explorer',
      title: 'Africa Explorer',
      description: 'Earn at least 1 star in the Africa continent challenge',
      emoji: '🌍',
      category: AchievementCategory.explorer,
      condition: AchievementCondition.continentStars,
      conditionValue: 1,
      xpReward: 60,
      continentTarget: 'africa',
    ),

    const Achievement(
      id: 'asia_explorer',
      title: 'Asia Explorer',
      description: 'Earn at least 1 star in the Asia continent challenge',
      emoji: '🌏',
      category: AchievementCategory.explorer,
      condition: AchievementCondition.continentStars,
      conditionValue: 1,
      xpReward: 60,
      continentTarget: 'asia',
    ),

    const Achievement(
      id: 'europe_explorer',
      title: 'Europe Explorer',
      description: 'Earn at least 1 star in the Europe continent challenge',
      emoji: '🏰',
      category: AchievementCategory.explorer,
      condition: AchievementCondition.continentStars,
      conditionValue: 1,
      xpReward: 60,
      continentTarget: 'europe',
    ),

    const Achievement(
      id: 'world_conqueror',
      title: 'World Conqueror',
      description: 'Earn 3 stars in the World challenge',
      emoji: '🌐',
      category: AchievementCategory.explorer,
      condition: AchievementCondition.continentStars,
      conditionValue: 3,
      xpReward: 400,
      continentTarget: 'world',
    ),

    // ── Category 5: Dedication ───────────────────

    const Achievement(
      id: 'on_a_roll',
      title: 'On a Roll',
      description: 'Maintain a 3-day daily challenge streak',
      emoji: '🔥',
      category: AchievementCategory.dedication,
      condition: AchievementCondition.dailyStreak,
      conditionValue: 3,
      xpReward: 60,
    ),

    const Achievement(
      id: 'week_warrior',
      title: 'Week Warrior',
      description: 'Maintain a 7-day daily challenge streak',
      emoji: '📆',
      category: AchievementCategory.dedication,
      condition: AchievementCondition.dailyStreak,
      conditionValue: 7,
      xpReward: 150,
    ),

    const Achievement(
      id: 'dedicated',
      title: 'Dedicated',
      description: 'Play 30 total games',
      emoji: '💪',
      category: AchievementCategory.dedication,
      condition: AchievementCondition.gamesPlayed,
      conditionValue: 30,
      xpReward: 120,
    ),

    const Achievement(
      id: 'flag_addict',
      title: 'Flag Addict',
      description: 'Maintain a 30-day daily challenge streak',
      emoji: '🏅',
      category: AchievementCategory.dedication,
      condition: AchievementCondition.dailyStreak,
      conditionValue: 30,
      xpReward: 500,
    ),
  ];

  // ── Getters ──────────────────────────────────

  /// Get achievement by ID
  static Achievement? byId(String id) {
    try {
      return all.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get all achievements in a category
  static List<Achievement> byCategory(AchievementCategory category) {
    return all.where((a) => a.category == category).toList();
  }

  /// Check which achievements were newly unlocked
  /// Returns list of newly unlocked achievement IDs
  static List<String> checkUnlocks({
    required List<String> alreadyUnlocked,
    required int correctAnswers,
    required int gamesPlayed,
    required int duelsPlayed,
    required int duelsWon,
    required int dailyChallengesCompleted,
    required int dailyStreak,
    required int perfectRounds,
    required Map<String, int> continentStars,
  }) {
    final newlyUnlocked = <String>[];

    for (final achievement in all) {
      // Skip already unlocked
      if (alreadyUnlocked.contains(achievement.id)) continue;

      bool unlocked = false;

      switch (achievement.condition) {
        case AchievementCondition.correctAnswers:
          unlocked = correctAnswers >= achievement.conditionValue;
          break;

        case AchievementCondition.gamesPlayed:
          unlocked = gamesPlayed >= achievement.conditionValue;
          break;

        case AchievementCondition.duelsPlayed:
          unlocked = duelsPlayed >= achievement.conditionValue;
          break;

        case AchievementCondition.duelsWon:
          unlocked = duelsWon >= achievement.conditionValue;
          break;

        case AchievementCondition.dailyChallengesCompleted:
          unlocked = dailyChallengesCompleted >= achievement.conditionValue;
          break;

        case AchievementCondition.dailyStreak:
          unlocked = dailyStreak >= achievement.conditionValue;
          break;

        case AchievementCondition.perfectRounds:
          unlocked = perfectRounds >= achievement.conditionValue;
          break;

        case AchievementCondition.continentStars:
          if (achievement.continentTarget != null) {
            final stars =
                continentStars[achievement.continentTarget] ?? 0;
            unlocked = stars >= achievement.conditionValue;
          }
          break;
      }

      if (unlocked) {
        newlyUnlocked.add(achievement.id);
      }
    }

    return newlyUnlocked;
  }
}