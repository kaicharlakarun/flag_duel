import 'package:flutter/foundation.dart';
import '../core/constants.dart';
import '../data/achievements_data.dart';
import '../models/achievement_model.dart';
import '../models/question_model.dart';
import '../services/storage_service.dart';

// ─────────────────────────────────────────────
// PLAYER PROVIDER
// Manages all player-related state:
//  - XP and level progression
//  - Achievement tracking and unlocks
//  - Profile stats
//  - Settings
// Separate from GameProvider so profile/home
// screens don't rebuild during active gameplay
// ─────────────────────────────────────────────

class PlayerProvider extends ChangeNotifier {

  // ─────────────────────────────────────────────
  // STATE
  // ─────────────────────────────────────────────

  int _xp = 0;
  int _level = 1;
  int _totalGamesPlayed = 0;
  int _totalCorrectAnswers = 0;
  int _totalWrongAnswers = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;
  int _totalDuelsPlayed = 0;
  int _totalDuelsWon = 0;
  int _flagsMastered = 0;
  int _dailyChallengeStreak = 0;
  bool _isDailyCompletedToday = false;
  int _dailyChallengeScore = 0;
  List<String> _unlockedAchievementIds = [];
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  int _totalPerfectRounds = 0;
  Difficulty _selectedDifficulty = Difficulty.advanced;

  // Pending achievement notifications
  final List<AchievementNotification> _pendingNotifications = [];

  bool _isLoaded = false;

  // ─────────────────────────────────────────────
  // GETTERS
  // ─────────────────────────────────────────────

  int get xp => _xp;
  int get level => _level;
  int get totalGamesPlayed => _totalGamesPlayed;
  int get totalCorrectAnswers => _totalCorrectAnswers;
  int get totalWrongAnswers => _totalWrongAnswers;
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;
  int get totalDuelsPlayed => _totalDuelsPlayed;
  int get totalDuelsWon => _totalDuelsWon;
  int get flagsMastered => _flagsMastered;
  int get dailyChallengeStreak => _dailyChallengeStreak;
  bool get isDailyCompletedToday => _isDailyCompletedToday;
  int get dailyChallengeScore => _dailyChallengeScore;
  List<String> get unlockedAchievementIds =>
      List.unmodifiable(_unlockedAchievementIds);
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  int get totalPerfectRounds => _totalPerfectRounds;
  Difficulty get selectedDifficulty => _selectedDifficulty;
  bool get isLoaded => _isLoaded;

  List<AchievementNotification> get pendingNotifications =>
      List.unmodifiable(_pendingNotifications);

  // ── Derived getters ──────────────────────────

  String get levelTitle => LevelTitles.getTitle(_level);

  int get xpForCurrentLevel {
    final index = (_level - 1).clamp(0, GameConfig.levelThresholds.length - 1);
    return GameConfig.levelThresholds[index];
  }

  int get xpForNextLevel {
    if (_level >= GameConfig.maxLevel) return xpForCurrentLevel;
    final index = _level.clamp(0, GameConfig.levelThresholds.length - 1);
    return GameConfig.levelThresholds[index];
  }

  int get xpInCurrentLevel => _xp - xpForCurrentLevel;

  int get xpNeededForNextLevel {
    if (_level >= GameConfig.maxLevel) return 0;
    return xpForNextLevel - xpForCurrentLevel;
  }

  /// Progress within current level as 0.0–1.0
  double get levelProgressFraction {
    if (_level >= GameConfig.maxLevel) return 1.0;
    final needed = xpNeededForNextLevel;
    if (needed <= 0) return 1.0;
    return (xpInCurrentLevel / needed).clamp(0.0, 1.0);
  }

  bool get isMaxLevel => _level >= GameConfig.maxLevel;

  /// Win rate percentage string
  String get winRateString {
    if (_totalDuelsPlayed == 0) return '0%';
    return '${((_totalDuelsWon / _totalDuelsPlayed) * 100).round()}%';
  }

  /// Overall accuracy percentage string
  String get accuracyString {
    final total = _totalCorrectAnswers + _totalWrongAnswers;
    if (total == 0) return '0%';
    return '${((_totalCorrectAnswers / total) * 100).round()}%';
  }

  /// Total unlocked achievement count
  int get unlockedAchievementCount => _unlockedAchievementIds.length;

  /// Total achievement count
  int get totalAchievementCount => AchievementsData.all.length;

  /// All unlocked Achievement objects
  List<Achievement> get unlockedAchievements {
    return AchievementsData.all
        .where((a) => _unlockedAchievementIds.contains(a.id))
        .toList();
  }

  /// All locked Achievement objects
  List<Achievement> get lockedAchievements {
    return AchievementsData.all
        .where((a) => !_unlockedAchievementIds.contains(a.id))
        .toList();
  }

  bool isAchievementUnlocked(String id) =>
      _unlockedAchievementIds.contains(id);

  // ─────────────────────────────────────────────
  // INITIALIZATION
  // ─────────────────────────────────────────────

  /// Load all player data from storage
  /// Call once on app start from splash screen
  Future<void> load() async {
    await StorageService.instance.init();
    final snap = StorageService.instance.snapshot;
    _applySnapshot(snap);
    _isLoaded = true;
    notifyListeners();

    if (kDebugMode) {
      debugPrint('PlayerProvider: Loaded — '
          'Level $_level, XP $_xp, Games $_totalGamesPlayed');
    }
  }

  void _applySnapshot(PlayerSnapshot snap) {
    _xp = snap.xp;
    _level = snap.level;
    _totalGamesPlayed = snap.totalGamesPlayed;
    _totalCorrectAnswers = snap.totalCorrectAnswers;
    _totalWrongAnswers = snap.totalWrongAnswers;
    _currentStreak = snap.currentStreak;
    _bestStreak = snap.bestStreak;
    _totalDuelsPlayed = snap.totalDuelsPlayed;
    _totalDuelsWon = snap.totalDuelsWon;
    _flagsMastered = snap.flagsMastered;
    _dailyChallengeStreak = snap.dailyChallengeStreak;
    _isDailyCompletedToday = snap.isDailyCompletedToday;
    _dailyChallengeScore = snap.dailyChallengeScore;
    _unlockedAchievementIds = List.from(snap.unlockedAchievementIds);
    _soundEnabled = snap.soundEnabled;
    _vibrationEnabled = snap.vibrationEnabled;
    _totalPerfectRounds = snap.totalPerfectRounds;
    _selectedDifficulty = snap.selectedDifficulty;
  }

  // ─────────────────────────────────────────────
  // REFRESH
  // Call after GameProvider.saveResult() completes
  // to sync PlayerProvider with latest storage data
  // ─────────────────────────────────────────────

  Future<void> refresh() async {
    final snap = StorageService.instance.snapshot;
    _applySnapshot(snap);
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // ACHIEVEMENT CHECKING
  // Call after every game result is saved
  // ─────────────────────────────────────────────

  Future<List<AchievementNotification>> checkAndUnlockAchievements() async {
    final storage = StorageService.instance;

    // Get continent stars map
    final continentStars = <String, int>{};
    for (final continent in Continent.values) {
      continentStars[continent.name] =
          storage.getContinentStars(continent);
    }

    // Check which achievements are newly unlocked
    final newIds = AchievementsData.checkUnlocks(
      alreadyUnlocked: _unlockedAchievementIds,
      correctAnswers: _totalCorrectAnswers,
      gamesPlayed: _totalGamesPlayed,
      duelsPlayed: _totalDuelsPlayed,
      duelsWon: _totalDuelsWon,
      dailyChallengesCompleted: _isDailyCompletedToday ? 1 : 0,
      dailyStreak: _dailyChallengeStreak,
      perfectRounds: _totalPerfectRounds,
      continentStars: continentStars,
    );

    if (newIds.isEmpty) return [];

    // Save to storage
    await storage.addUnlockedAchievements(newIds);

    // Update local state
    _unlockedAchievementIds.addAll(newIds);

    // Build notifications
    final notifications = <AchievementNotification>[];
    for (final id in newIds) {
      final achievement = AchievementsData.byId(id);
      if (achievement != null) {
        final notification = AchievementNotification(
          achievement: achievement,
          xpEarned: achievement.xpReward,
        );
        notifications.add(notification);
        _pendingNotifications.add(notification);

        // Award bonus XP for achievement
        await storage.addXP(achievement.xpReward);
        _xp += achievement.xpReward;
      }
    }

    notifyListeners();

    if (kDebugMode && notifications.isNotEmpty) {
      debugPrint('PlayerProvider: Unlocked ${notifications.length} '
          'achievements — ${newIds.join(', ')}');
    }

    return notifications;
  }

  /// Clear pending notifications after they've been shown
  void clearPendingNotifications() {
    _pendingNotifications.clear();
  }

  // ─────────────────────────────────────────────
  // SETTINGS
  // ─────────────────────────────────────────────

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    await StorageService.instance.setSoundEnabled(value);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    _vibrationEnabled = value;
    await StorageService.instance.setVibrationEnabled(value);
    notifyListeners();
  }

  Future<void> setDifficulty(Difficulty difficulty) async {
    _selectedDifficulty = difficulty;
    await StorageService.instance.setSelectedDifficulty(difficulty);
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // CONTINENT UNLOCK
  // ─────────────────────────────────────────────

  bool isContinentUnlocked(Continent continent) {
    return StorageService.instance.isContinentUnlocked(continent);
  }

  Future<void> unlockContinent(Continent continent) async {
    await StorageService.instance.unlockContinent(continent);
    notifyListeners();
  }

  int getContinentStars(Continent continent) {
    return StorageService.instance.getContinentStars(continent);
  }

  // ─────────────────────────────────────────────
  // RESET
  // ─────────────────────────────────────────────

  Future<void> resetProgress() async {
    await StorageService.instance.resetProgress();
    await load();
    _pendingNotifications.clear();
    notifyListeners();

    if (kDebugMode) debugPrint('PlayerProvider: Progress reset');
  }

  // ─────────────────────────────────────────────
  // AFTER GAME FLOW
  // Call this after saveResult() in results screen
  // Handles refresh + achievement check in one call
  // ─────────────────────────────────────────────

  Future<List<AchievementNotification>> onGameComplete(
      QuizResult result) async {
    await refresh();
    final notifications = await checkAndUnlockAchievements();
    return notifications;
  }
}