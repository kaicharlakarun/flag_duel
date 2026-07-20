import 'package:flutter/material.dart';
import '../core/constants.dart';

// ─────────────────────────────────────────────
// ACHIEVEMENT MODEL
// Represents a single achievement/badge
// Used by AchievementsData and PlayerProvider
// ─────────────────────────────────────────────

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    required this.condition,
    required this.conditionValue,
    required this.xpReward,
    this.continentTarget,
  });

  /// Unique identifier — used as key in SharedPreferences
  final String id;

  /// Display title e.g. "Flag Rookie"
  final String title;

  /// Description of how to unlock e.g. "Complete your first quiz round"
  final String description;

  /// Emoji icon displayed on badge card
  final String emoji;

  /// Which category this achievement belongs to
  final AchievementCategory category;

  /// What stat triggers this achievement
  final AchievementCondition condition;

  /// The threshold value needed to unlock
  final int conditionValue;

  /// XP awarded when unlocked
  final int xpReward;

  /// Only used for continent-based achievements
  /// e.g. 'africa', 'asia', 'world'
  final String? continentTarget;

  // ── Computed properties ──────────────────────

  /// Human-readable progress description
  /// e.g. "Answer 100 questions correctly"
  String progressLabel(int currentValue) {
    final remaining = (conditionValue - currentValue).clamp(0, conditionValue);
    if (remaining == 0) return 'Completed!';

    switch (condition) {
      case AchievementCondition.correctAnswers:
        return '$currentValue / $conditionValue correct answers';
      case AchievementCondition.gamesPlayed:
        return '$currentValue / $conditionValue games played';
      case AchievementCondition.duelsPlayed:
        return '$currentValue / $conditionValue duels played';
      case AchievementCondition.duelsWon:
        return '$currentValue / $conditionValue duels won';
      case AchievementCondition.dailyChallengesCompleted:
        return '$currentValue / $conditionValue daily challenges';
      case AchievementCondition.dailyStreak:
        return '$currentValue / $conditionValue day streak';
      case AchievementCondition.perfectRounds:
        return '$currentValue / $conditionValue perfect rounds';
      case AchievementCondition.continentStars:
        return '$currentValue / $conditionValue stars earned';
    }
  }

  /// Progress as 0.0 – 1.0 for progress bar
  double progressFraction(int currentValue) {
    if (conditionValue <= 0) return 1.0;
    return (currentValue / conditionValue).clamp(0.0, 1.0);
  }

  // ── Equality & hashing ───────────────────────

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Achievement &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Achievement(id: $id, title: $title)';
}

// ─────────────────────────────────────────────
// UNLOCKED ACHIEVEMENT
// Wraps Achievement with unlock timestamp
// Stored in player progress
// ─────────────────────────────────────────────

class UnlockedAchievement {
  const UnlockedAchievement({
    required this.achievement,
    required this.unlockedAt,
  });

  final Achievement achievement;
  final DateTime unlockedAt;

  /// How long ago it was unlocked — for display
  String get timeAgo {
    final diff = DateTime.now().difference(unlockedAt);
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

// ─────────────────────────────────────────────
// ACHIEVEMENT CATEGORY ENUM
// Groups achievements in profile screen
// ─────────────────────────────────────────────

enum AchievementCategory {
  firstSteps,
  quizMaster,
  duelChampion,
  explorer,
  dedication;

  String get label {
    switch (this) {
      case AchievementCategory.firstSteps:
        return 'First Steps';
      case AchievementCategory.quizMaster:
        return 'Quiz Master';
      case AchievementCategory.duelChampion:
        return 'Duel Champion';
      case AchievementCategory.explorer:
        return 'Explorer';
      case AchievementCategory.dedication:
        return 'Dedication';
    }
  }

  String get emoji {
    switch (this) {
      case AchievementCategory.firstSteps:
        return '👶';
      case AchievementCategory.quizMaster:
        return '🎯';
      case AchievementCategory.duelChampion:
        return '⚔️';
      case AchievementCategory.explorer:
        return '🗺️';
      case AchievementCategory.dedication:
        return '🔥';
    }
  }

  Color get color {
    switch (this) {
      case AchievementCategory.firstSteps:
        return AppColors.accentGreen;
      case AchievementCategory.quizMaster:
        return AppColors.accent;
      case AchievementCategory.duelChampion:
        return AppColors.accentRed;
      case AchievementCategory.explorer:
        return AppColors.accentBlue;
      case AchievementCategory.dedication:
        return const Color(0xFFFF9F43);
    }
  }
}

// ─────────────────────────────────────────────
// ACHIEVEMENT CONDITION ENUM
// What stat triggers the achievement unlock
// ─────────────────────────────────────────────

enum AchievementCondition {
  correctAnswers,
  gamesPlayed,
  duelsPlayed,
  duelsWon,
  dailyChallengesCompleted,
  dailyStreak,
  perfectRounds,
  continentStars;

  /// Which player stat to read for progress tracking
  String get statKey {
    switch (this) {
      case AchievementCondition.correctAnswers:
        return AppKeys.totalCorrectAnswers;
      case AchievementCondition.gamesPlayed:
        return AppKeys.totalGamesPlayed;
      case AchievementCondition.duelsPlayed:
        return AppKeys.totalDuelsPlayed;
      case AchievementCondition.duelsWon:
        return AppKeys.totalDuelsWon;
      case AchievementCondition.dailyChallengesCompleted:
        return AppKeys.dailyChallengeCompleted;
      case AchievementCondition.dailyStreak:
        return AppKeys.dailyChallengeStreak;
      case AchievementCondition.perfectRounds:
        return AppKeys.totalCorrectAnswers; // tracked separately
      case AchievementCondition.continentStars:
        return AppKeys.continentAfricaStars; // per-continent
    }
  }
}

// ─────────────────────────────────────────────
// ACHIEVEMENT NOTIFICATION MODEL
// Shown in overlay when achievement is unlocked
// ─────────────────────────────────────────────

class AchievementNotification {
  const AchievementNotification({
    required this.achievement,
    required this.xpEarned,
  });

  final Achievement achievement;
  final int xpEarned;

  String get toastTitle => '🏆 Achievement Unlocked!';
  String get toastBody => '${achievement.emoji} ${achievement.title}';
  String get xpLabel => '+$xpEarned XP';
}