import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// COLORS
// ─────────────────────────────────────────────

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF080B12);
  static const Color surface = Color(0xFF0F1420);
  static const Color surface2 = Color(0xFF161D2E);
  static const Color surface3 = Color(0xFF1C2438);

  // Borders
  static const Color border = Color(0xFF1E2A40);
  static const Color borderLight = Color(0xFF2A3A55);

  // Accents
  static const Color accent = Color(0xFFF5A623);       // Orange — primary CTA
  static const Color accentGreen = Color(0xFF4FFFB0);  // Green — correct answer
  static const Color accentRed = Color(0xFFFF6B6B);    // Red — wrong answer
  static const Color accentBlue = Color(0xFF6C8FFF);   // Blue — info / AI player

  // Text
  static const Color textPrimary = Color(0xFFE8EAF0);
  static const Color textSecondary = Color(0xFF9BA3BA);
  static const Color textMuted = Color(0xFF6B7A99);

  // Overlays
  static const Color overlayDark = Color(0xCC080B12);
  static const Color overlayLight = Color(0x1AF5A623);

  // Continent colors
  static const Color continentAfrica = Color(0xFFFF9F43);
  static const Color continentAsia = Color(0xFFEE5A24);
  static const Color continentEurope = Color(0xFF0652DD);
  static const Color continentAmericas = Color(0xFF1289A7);
  static const Color continentOceania = Color(0xFF6F1E51);
  static const Color continentWorld = Color(0xFF4FFFB0);

  // XP / Level colors
  static const Color xpBar = Color(0xFFF5A623);
  static const Color xpBarBg = Color(0xFF1E2A40);

  // Ad banner background
  static const Color adBackground = Color(0xFF0A0E18);

  // Gradient helpers
  static const List<Color> accentGradient = [
    Color(0xFFF5A623),
    Color(0xFFE8920F),
  ];

  static const List<Color> greenGradient = [
    Color(0xFF4FFFB0),
    Color(0xFF00D68F),
  ];

  static const List<Color> redGradient = [
    Color(0xFFFF6B6B),
    Color(0xFFE84040),
  ];

  static const List<Color> blueGradient = [
    Color(0xFF6C8FFF),
    Color(0xFF4A6FE8),
  ];

  static const List<Color> backgroundGradient = [
    Color(0xFF080B12),
    Color(0xFF0C1220),
  ];
}

// ─────────────────────────────────────────────
// SPACING
// ─────────────────────────────────────────────

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 48.0;
  static const double massive = 64.0;
}

// ─────────────────────────────────────────────
// BORDER RADIUS
// ─────────────────────────────────────────────

class AppRadius {
  AppRadius._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double full = 999.0;
}

// ─────────────────────────────────────────────
// SHARED PREFERENCES KEYS
// ─────────────────────────────────────────────

class AppKeys {
  AppKeys._();

  // Onboarding
  static const String isFirstLaunch = 'is_first_launch';
  static const String selectedDifficulty = 'selected_difficulty';

  // Player progress
  static const String playerXP = 'player_xp';
  static const String playerLevel = 'player_level';
  static const String totalGamesPlayed = 'total_games_played';
  static const String totalCorrectAnswers = 'total_correct_answers';
  static const String totalWrongAnswers = 'total_wrong_answers';
  static const String currentStreak = 'current_streak';
  static const String bestStreak = 'best_streak';
  static const String totalDuelsPlayed = 'total_duels_played';
  static const String totalDuelsWon = 'total_duels_won';
  static const String flagsMastered = 'flags_mastered';

  // Daily challenge
  static const String lastDailyChallengeDate = 'last_daily_challenge_date';
  static const String dailyChallengeStreak = 'daily_challenge_streak';
  static const String dailyChallengeCompleted = 'daily_challenge_completed';
  static const String dailyChallengeScore = 'daily_challenge_score';

  // Continent progress
  static const String continentAfricaStars = 'continent_africa_stars';
  static const String continentAsiaStars = 'continent_asia_stars';
  static const String continentEuropeStars = 'continent_europe_stars';
  static const String continentAmericasStars = 'continent_americas_stars';
  static const String continentOceaniaStars = 'continent_oceania_stars';
  static const String continentWorldStars = 'continent_world_stars';
  static const String continentAmericasUnlocked = 'continent_americas_unlocked';
  static const String continentOceaniaUnlocked = 'continent_oceania_unlocked';
  static const String continentWorldUnlocked = 'continent_world_unlocked';

  // Achievements
  static const String achievementsUnlocked = 'achievements_unlocked';

  // Settings
  static const String soundEnabled = 'sound_enabled';
  static const String vibrationEnabled = 'vibration_enabled';

  // Ads
  static const String lastInterstitialTime = 'last_interstitial_time';
  static const String roundsPlayedSinceAd = 'rounds_played_since_ad';
  static const String appOpenAdShownToday = 'app_open_ad_shown_today';
  static const String lastAppOpenAdDate = 'last_app_open_ad_date';
}

// ─────────────────────────────────────────────
// GAME CONSTANTS
// ─────────────────────────────────────────────

class GameConfig {
  GameConfig._();

  // Quiz settings
  static const int classicQuizQuestionCount = 20;
  static const int dailyChallengeQuestionCount = 10;
  static const int duelQuestionCount = 999; // unlimited — time-based
  static const int answersPerQuestion = 4;

  // Duel settings
  static const int duelDurationSeconds = 60;
  static const int duelExtraTimeRewardSeconds = 15;

  // XP rewards
  static const int xpPerCorrectAnswer = 10;
  static const int xpPerDuelWin = 50;
  static const int xpPerDailyChallengeComplete = 30;
  static const int xpPerPerfectRound = 25; // bonus for 100% correct
  static const int xpDoubleMultiplier = 2;

  // Level thresholds — XP needed to reach each level
  static const List<int> levelThresholds = [
    0,     // Level 1
    100,   // Level 2
    250,   // Level 3
    450,   // Level 4
    700,   // Level 5
    1000,  // Level 6
    1400,  // Level 7
    1900,  // Level 8
    2500,  // Level 9
    3200,  // Level 10
    4000,  // Level 11
    5000,  // Level 12
    6200,  // Level 13
    7600,  // Level 14
    9200,  // Level 15
    11000, // Level 16
    13000, // Level 17
    15500, // Level 18
    18500, // Level 19
    22000, // Level 20 — max
  ];

  static const int maxLevel = 20;

  // Continent unlock XP requirements
  static const int americasUnlockXP = 250;
  static const int oceaniaUnlockXP = 700;
  static const int worldUnlockXP = 1400;

  // Star rating thresholds (percentage correct)
  static const double oneStarThreshold = 0.40;   // 40%+
  static const double twoStarThreshold = 0.70;   // 70%+
  static const double threeStarThreshold = 0.90; // 90%+

  // Ad frequency
  static const int interstitialAfterRounds = 3;
  static const int minSecondsBetweenInterstitials = 60;

  // AI difficulty — probability AI answers correctly per second
  static const double aiEasyCorrectRate = 0.3;
  static const double aiMediumCorrectRate = 0.55;
  static const double aiHardCorrectRate = 0.75;

  // AI response delay range in milliseconds
  static const int aiMinDelayMs = 800;
  static const int aiMaxDelayMs = 4000;
}

// ─────────────────────────────────────────────
// DIFFICULTY ENUM
// ─────────────────────────────────────────────

enum Difficulty {
  beginner,
  advanced,
  expert;

  String get label {
    switch (this) {
      case Difficulty.beginner:
        return 'Beginner';
      case Difficulty.advanced:
        return 'Advanced';
      case Difficulty.expert:
        return 'Expert';
    }
  }

  String get description {
    switch (this) {
      case Difficulty.beginner:
        return 'Major world flags only';
      case Difficulty.advanced:
        return 'All continents included';
      case Difficulty.expert:
        return 'Every flag on earth';
    }
  }

  Color get color {
    switch (this) {
      case Difficulty.beginner:
        return AppColors.accentGreen;
      case Difficulty.advanced:
        return AppColors.accent;
      case Difficulty.expert:
        return AppColors.accentRed;
    }
  }
}

// ─────────────────────────────────────────────
// CONTINENT ENUM
// ─────────────────────────────────────────────

enum Continent {
  africa,
  asia,
  europe,
  americas,
  oceania,
  world;

  String get label {
    switch (this) {
      case Continent.africa:
        return 'Africa';
      case Continent.asia:
        return 'Asia';
      case Continent.europe:
        return 'Europe';
      case Continent.americas:
        return 'Americas';
      case Continent.oceania:
        return 'Oceania';
      case Continent.world:
        return 'World';
    }
  }

  String get emoji {
    switch (this) {
      case Continent.africa:
        return '🌍';
      case Continent.asia:
        return '🌏';
      case Continent.europe:
        return '🏰';
      case Continent.americas:
        return '🌎';
      case Continent.oceania:
        return '🏝️';
      case Continent.world:
        return '🌐';
    }
  }

  Color get color {
    switch (this) {
      case Continent.africa:
        return AppColors.continentAfrica;
      case Continent.asia:
        return AppColors.continentAsia;
      case Continent.europe:
        return AppColors.continentEurope;
      case Continent.americas:
        return AppColors.continentAmericas;
      case Continent.oceania:
        return AppColors.continentOceania;
      case Continent.world:
        return AppColors.continentWorld;
    }
  }

  bool get isLockedByDefault {
    return this == Continent.americas ||
        this == Continent.oceania ||
        this == Continent.world;
  }

  int get unlockXP {
    switch (this) {
      case Continent.americas:
        return GameConfig.americasUnlockXP;
      case Continent.oceania:
        return GameConfig.oceaniaUnlockXP;
      case Continent.world:
        return GameConfig.worldUnlockXP;
      default:
        return 0;
    }
  }
}

// ─────────────────────────────────────────────
// GAME MODE ENUM
// ─────────────────────────────────────────────

enum GameMode {
  classicQuiz,
  quickDuel,
  dailyChallenge,
  continentChallenge;

  String get label {
    switch (this) {
      case GameMode.classicQuiz:
        return 'Classic Quiz';
      case GameMode.quickDuel:
        return 'Quick Duel';
      case GameMode.dailyChallenge:
        return 'Daily Challenge';
      case GameMode.continentChallenge:
        return 'Continent';
    }
  }
}

// ─────────────────────────────────────────────
// ANSWER STATE ENUM
// ─────────────────────────────────────────────

enum AnswerState {
  idle,
  correct,
  wrong,
  revealed; // show correct answer after wrong selection
}

// ─────────────────────────────────────────────
// RESPONSIVE BREAKPOINTS
// ─────────────────────────────────────────────

class AppBreakpoints {
  AppBreakpoints._();

  static const double smallPhone = 360.0;  // Small Android phones
  static const double phone = 414.0;       // Standard phones
  static const double largePhone = 480.0;  // Large phones / phablets
  static const double tablet = 600.0;      // Small tablets
  static const double largeTablet = 840.0; // Large tablets / iPads
}

// ─────────────────────────────────────────────
// ADMOB TEST IDs (replace with real IDs before release)
// ─────────────────────────────────────────────

class AdUnitIds {
  AdUnitIds._();

  // ⚠️ IMPORTANT: Replace with your real AdMob unit IDs before publishing
  // These are Google's official test IDs — safe to use during development

  static const String bannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String rewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const String appOpenAndroid =
      'ca-app-pub-3940256099942544/9257395921';

  // iOS test IDs (for future iOS release)
  static const String bannerIOS =
      'ca-app-pub-3940256099942544/2934735716';
  static const String interstitialIOS =
      'ca-app-pub-3940256099942544/4411468910';
  static const String rewardedIOS =
      'ca-app-pub-3940256099942544/1712485313';
  static const String appOpenIOS =
      'ca-app-pub-3940256099942544/5575463023';
}

// ─────────────────────────────────────────────
// ANIMATION DURATIONS
// ─────────────────────────────────────────────

class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);
  static const Duration splash = Duration(milliseconds: 1200);
  static const Duration answerReveal = Duration(milliseconds: 600);
  static const Duration pageTransition = Duration(milliseconds: 250);
  static const Duration scoreReveal = Duration(milliseconds: 1000);
}

// ─────────────────────────────────────────────
// LEVEL TITLES
// ─────────────────────────────────────────────

class LevelTitles {
  LevelTitles._();

  static const List<String> titles = [
    'Rookie',       // 1
    'Explorer',     // 2
    'Traveler',     // 3
    'Navigator',    // 4
    'Pathfinder',   // 5
    'Scout',        // 6
    'Ranger',       // 7
    'Cartographer', // 8
    'Geographer',   // 9
    'Diplomat',     // 10
    'Ambassador',   // 11
    'Consul',       // 12
    'Envoy',        // 13
    'Attaché',      // 14
    'Chancellor',   // 15
    'Statesman',    // 16
    'Viceroy',      // 17
    'Sovereign',    // 18
    'Grandmaster',  // 19
    'World Master', // 20
  ];

  static String getTitle(int level) {
    final index = (level - 1).clamp(0, titles.length - 1);
    return titles[index];
  }
}

// ─────────────────────────────────────────────
// APP STRINGS
// ─────────────────────────────────────────────

class AppStrings {
  AppStrings._();

  static const String appName = 'Flag Duel';
  static const String appTagline = 'World Quiz Battle';

  // Onboarding
  static const String onboarding1Title = 'Duel the AI';
  static const String onboarding1Body =
      'Race against our AI in a 60-second flag frenzy. Every second counts.';

  static const String onboarding2Title = 'Conquer Continents';
  static const String onboarding2Body =
      'Unlock Africa, Asia, Europe and beyond. Master every flag on Earth.';

  static const String onboarding3Title = 'Daily Challenge';
  static const String onboarding3Body =
      'A fresh 10-flag challenge every day. Build your streak and dominate.';

  // Game UI
  static const String vs = 'VS';
  static const String you = 'YOU';
  static const String ai = 'AI';
  static const String correct = 'Correct!';
  static const String wrong = 'Wrong!';
  static const String timeUp = "Time's Up!";
  static const String youWin = 'You Win!';
  static const String youLose = 'You Lose!';
  static const String draw = 'Draw!';
  static const String perfectScore = 'Perfect Score!';

  // Buttons
  static const String playAgain = 'Play Again';
  static const String nextQuestion = 'Next';
  static const String goHome = 'Home';
  static const String watchAd = 'Watch Ad';
  static const String skipAd = 'Skip';
  static const String unlock = 'Unlock';
  static const String continueLabel = 'Continue';
  static const String getStarted = 'Get Started';

  // Rewarded ad prompts
  static const String rewardedDuelTitle = '+15 Seconds';
  static const String rewardedDuelBody = 'Watch a short ad to get extra time';
  static const String rewardedXPTitle = 'Double XP';
  static const String rewardedXPBody = 'Watch a short ad to double your XP earned';
  static const String rewardedUnlockTitle = 'Unlock Continent';
  static const String rewardedUnlockBody = 'Watch a short ad to unlock this continent';

  // Daily challenge
  static const String dailyChallengeTitle = 'Daily Challenge';
  static const String nextChallengeIn = 'Next challenge in';
  static const String alreadyCompleted = 'Already completed today';
  static const String comeBackTomorrow = 'Come back tomorrow!';

  // Share
  static const String shareText =
      'I scored {score}/10 on today\'s Flag Duel Daily Challenge! Can you beat me? 🏳️🌍';
}