import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';

// ─────────────────────────────────────────────
// STORAGE SERVICE
// Typed wrapper around SharedPreferences.
// Single source of truth for all local data.
// Never call SharedPreferences directly anywhere
// else in the app — always use this service.
// ─────────────────────────────────────────────

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  SharedPreferences? _prefs;

  // ── Initialization ───────────────────────────

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    assert(_prefs != null,
        'StorageService not initialized. Call init() first.');
    return _prefs!;
  }

  // ─────────────────────────────────────────────
  // ONBOARDING
  // ─────────────────────────────────────────────

  bool get isFirstLaunch => _p.getBool(AppKeys.isFirstLaunch) ?? true;

  Future<void> setFirstLaunchDone() async {
    await _p.setBool(AppKeys.isFirstLaunch, false);
  }

  Difficulty get selectedDifficulty {
    final value = _p.getString(AppKeys.selectedDifficulty);
    if (value == null) return Difficulty.advanced;
    return Difficulty.values.firstWhere(
      (d) => d.name == value,
      orElse: () => Difficulty.advanced,
    );
  }

  Future<void> setSelectedDifficulty(Difficulty difficulty) async {
    await _p.setString(AppKeys.selectedDifficulty, difficulty.name);
  }

  // ─────────────────────────────────────────────
  // PLAYER PROGRESS
  // ─────────────────────────────────────────────

  int get playerXP => _p.getInt(AppKeys.playerXP) ?? 0;

  Future<void> setPlayerXP(int xp) async {
    await _p.setInt(AppKeys.playerXP, xp.clamp(0, 999999));
  }

  Future<void> addXP(int amount) async {
    await setPlayerXP(playerXP + amount);
  }

  int get playerLevel => _p.getInt(AppKeys.playerLevel) ?? 1;

  Future<void> setPlayerLevel(int level) async {
    await _p.setInt(
        AppKeys.playerLevel, level.clamp(1, GameConfig.maxLevel));
  }

  int get totalGamesPlayed => _p.getInt(AppKeys.totalGamesPlayed) ?? 0;

  Future<void> incrementGamesPlayed() async {
    await _p.setInt(AppKeys.totalGamesPlayed, totalGamesPlayed + 1);
  }

  int get totalCorrectAnswers =>
      _p.getInt(AppKeys.totalCorrectAnswers) ?? 0;

  Future<void> addCorrectAnswers(int count) async {
    await _p.setInt(
        AppKeys.totalCorrectAnswers, totalCorrectAnswers + count);
  }

  int get totalWrongAnswers => _p.getInt(AppKeys.totalWrongAnswers) ?? 0;

  Future<void> addWrongAnswers(int count) async {
    await _p.setInt(
        AppKeys.totalWrongAnswers, totalWrongAnswers + count);
  }

  int get currentStreak => _p.getInt(AppKeys.currentStreak) ?? 0;

  Future<void> setCurrentStreak(int streak) async {
    await _p.setInt(AppKeys.currentStreak, streak);
    // Update best streak if needed
    if (streak > bestStreak) {
      await _p.setInt(AppKeys.bestStreak, streak);
    }
  }

  int get bestStreak => _p.getInt(AppKeys.bestStreak) ?? 0;

  int get totalDuelsPlayed => _p.getInt(AppKeys.totalDuelsPlayed) ?? 0;

  Future<void> incrementDuelsPlayed() async {
    await _p.setInt(AppKeys.totalDuelsPlayed, totalDuelsPlayed + 1);
  }

  int get totalDuelsWon => _p.getInt(AppKeys.totalDuelsWon) ?? 0;

  Future<void> incrementDuelsWon() async {
    await _p.setInt(AppKeys.totalDuelsWon, totalDuelsWon + 1);
  }

  int get flagsMastered => _p.getInt(AppKeys.flagsMastered) ?? 0;

  Future<void> setFlagsMastered(int count) async {
    await _p.setInt(AppKeys.flagsMastered, count);
  }

  // ─────────────────────────────────────────────
  // DAILY CHALLENGE
  // ─────────────────────────────────────────────

  String? get lastDailyChallengeDate =>
      _p.getString(AppKeys.lastDailyChallengeDate);

  Future<void> setLastDailyChallengeDate(String date) async {
    await _p.setString(AppKeys.lastDailyChallengeDate, date);
  }

  /// Today's date string in yyyy-MM-dd format
  static String get todayString {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  /// Whether the daily challenge has been completed today
  bool get isDailyCompletedToday {
    return lastDailyChallengeDate == todayString;
  }

  int get dailyChallengeStreak =>
      _p.getInt(AppKeys.dailyChallengeStreak) ?? 0;

  Future<void> incrementDailyChallengeStreak() async {
    final newStreak = dailyChallengeStreak + 1;
    await _p.setInt(AppKeys.dailyChallengeStreak, newStreak);
    // Also update main streak
    await setCurrentStreak(newStreak);
  }

  Future<void> resetDailyChallengeStreak() async {
    await _p.setInt(AppKeys.dailyChallengeStreak, 0);
  }

  int get dailyChallengeScore =>
      _p.getInt(AppKeys.dailyChallengeScore) ?? 0;

  Future<void> setDailyChallengeScore(int score) async {
    await _p.setInt(AppKeys.dailyChallengeScore, score);
  }

  /// Call when daily challenge is completed
  Future<void> completeDailyChallenge(int score) async {
    final today = todayString;
    final yesterday = _getYesterdayString();

    // Check if streak should continue or reset
    if (lastDailyChallengeDate == yesterday) {
      await incrementDailyChallengeStreak();
    } else if (lastDailyChallengeDate != today) {
      // Missed a day — reset streak
      await _p.setInt(AppKeys.dailyChallengeStreak, 1);
      await setCurrentStreak(1);
    }

    await setLastDailyChallengeDate(today);
    await setDailyChallengeScore(score);
  }

  String _getYesterdayString() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-'
        '${yesterday.day.toString().padLeft(2, '0')}';
  }

  // ─────────────────────────────────────────────
  // CONTINENT PROGRESS
  // ─────────────────────────────────────────────

  int getContinentStars(Continent continent) {
    final key = _continentStarsKey(continent);
    return _p.getInt(key) ?? 0;
  }

  Future<void> setContinentStars(Continent continent, int stars) async {
    final key = _continentStarsKey(continent);
    final current = getContinentStars(continent);
    // Only save if new score is better
    if (stars > current) {
      await _p.setInt(key, stars.clamp(0, 3));
    }
  }

  bool isContinentUnlocked(Continent continent) {
    switch (continent) {
      case Continent.africa:
      case Continent.asia:
      case Continent.europe:
        return true; // Always unlocked
      case Continent.americas:
        return _p.getBool(AppKeys.continentAmericasUnlocked) ?? false ||
            playerXP >= GameConfig.americasUnlockXP;
      case Continent.oceania:
        return _p.getBool(AppKeys.continentOceaniaUnlocked) ?? false ||
            playerXP >= GameConfig.oceaniaUnlockXP;
      case Continent.world:
        return _p.getBool(AppKeys.continentWorldUnlocked) ?? false ||
            playerXP >= GameConfig.worldUnlockXP;
    }
  }

  Future<void> unlockContinent(Continent continent) async {
    switch (continent) {
      case Continent.americas:
        await _p.setBool(AppKeys.continentAmericasUnlocked, true);
        break;
      case Continent.oceania:
        await _p.setBool(AppKeys.continentOceaniaUnlocked, true);
        break;
      case Continent.world:
        await _p.setBool(AppKeys.continentWorldUnlocked, true);
        break;
      default:
        break; // Already unlocked by default
    }
  }

  String _continentStarsKey(Continent continent) {
    switch (continent) {
      case Continent.africa:
        return AppKeys.continentAfricaStars;
      case Continent.asia:
        return AppKeys.continentAsiaStars;
      case Continent.europe:
        return AppKeys.continentEuropeStars;
      case Continent.americas:
        return AppKeys.continentAmericasStars;
      case Continent.oceania:
        return AppKeys.continentOceaniaStars;
      case Continent.world:
        return AppKeys.continentWorldStars;
    }
  }

  // ─────────────────────────────────────────────
  // ACHIEVEMENTS
  // ─────────────────────────────────────────────

  /// Returns list of unlocked achievement IDs
  List<String> get unlockedAchievementIds {
    final raw = _p.getString(AppKeys.achievementsUnlocked);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  /// Add newly unlocked achievement IDs
  Future<void> addUnlockedAchievements(List<String> newIds) async {
    if (newIds.isEmpty) return;
    final current = unlockedAchievementIds;
    final merged = {...current, ...newIds}.toList();
    await _p.setString(AppKeys.achievementsUnlocked, jsonEncode(merged));
  }

  bool isAchievementUnlocked(String id) {
    return unlockedAchievementIds.contains(id);
  }

  int get totalAchievementsUnlocked => unlockedAchievementIds.length;

  // ─────────────────────────────────────────────
  // SETTINGS
  // ─────────────────────────────────────────────

  bool get soundEnabled => _p.getBool(AppKeys.soundEnabled) ?? true;

  Future<void> setSoundEnabled(bool value) async {
    await _p.setBool(AppKeys.soundEnabled, value);
  }

  bool get vibrationEnabled =>
      _p.getBool(AppKeys.vibrationEnabled) ?? true;

  Future<void> setVibrationEnabled(bool value) async {
    await _p.setBool(AppKeys.vibrationEnabled, value);
  }

  // ─────────────────────────────────────────────
  // PERFECT ROUNDS TRACKING
  // ─────────────────────────────────────────────

  int get totalPerfectRounds =>
      _p.getInt('total_perfect_rounds') ?? 0;

  Future<void> incrementPerfectRounds() async {
    await _p.setInt('total_perfect_rounds', totalPerfectRounds + 1);
  }

  // ─────────────────────────────────────────────
  // RESET
  // ─────────────────────────────────────────────

  /// Full progress reset — called from Settings screen
  /// Keeps onboarding flag and difficulty preference
  Future<void> resetProgress() async {
    if (kDebugMode) debugPrint('StorageService: Resetting all progress');

    final difficulty = selectedDifficulty;

    await _p.clear();

    // Restore non-progress settings
    await setFirstLaunchDone();
    await setSelectedDifficulty(difficulty);
  }

  // ─────────────────────────────────────────────
  // SNAPSHOT — for providers
  // Returns all player stats in one call
  // Avoids multiple async reads in providers
  // ─────────────────────────────────────────────

  PlayerSnapshot get snapshot => PlayerSnapshot(
        xp: playerXP,
        level: playerLevel,
        totalGamesPlayed: totalGamesPlayed,
        totalCorrectAnswers: totalCorrectAnswers,
        totalWrongAnswers: totalWrongAnswers,
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        totalDuelsPlayed: totalDuelsPlayed,
        totalDuelsWon: totalDuelsWon,
        flagsMastered: flagsMastered,
        dailyChallengeStreak: dailyChallengeStreak,
        isDailyCompletedToday: isDailyCompletedToday,
        dailyChallengeScore: dailyChallengeScore,
        unlockedAchievementIds: unlockedAchievementIds,
        soundEnabled: soundEnabled,
        vibrationEnabled: vibrationEnabled,
        totalPerfectRounds: totalPerfectRounds,
        selectedDifficulty: selectedDifficulty,
      );
}

// ─────────────────────────────────────────────
// PLAYER SNAPSHOT
// Immutable snapshot of all player data
// Used to initialize providers without
// multiple async SharedPreferences reads
// ─────────────────────────────────────────────

class PlayerSnapshot {
  const PlayerSnapshot({
    required this.xp,
    required this.level,
    required this.totalGamesPlayed,
    required this.totalCorrectAnswers,
    required this.totalWrongAnswers,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalDuelsPlayed,
    required this.totalDuelsWon,
    required this.flagsMastered,
    required this.dailyChallengeStreak,
    required this.isDailyCompletedToday,
    required this.dailyChallengeScore,
    required this.unlockedAchievementIds,
    required this.soundEnabled,
    required this.vibrationEnabled,
    required this.totalPerfectRounds,
    required this.selectedDifficulty,
  });

  final int xp;
  final int level;
  final int totalGamesPlayed;
  final int totalCorrectAnswers;
  final int totalWrongAnswers;
  final int currentStreak;
  final int bestStreak;
  final int totalDuelsPlayed;
  final int totalDuelsWon;
  final int flagsMastered;
  final int dailyChallengeStreak;
  final bool isDailyCompletedToday;
  final int dailyChallengeScore;
  final List<String> unlockedAchievementIds;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final int totalPerfectRounds;
  final Difficulty selectedDifficulty;

  /// Win rate as percentage string
  String get winRateString {
    if (totalDuelsPlayed == 0) return '0%';
    return '${((totalDuelsWon / totalDuelsPlayed) * 100).round()}%';
  }

  /// Accuracy as percentage string
  String get accuracyString {
    final total = totalCorrectAnswers + totalWrongAnswers;
    if (total == 0) return '0%';
    return '${((totalCorrectAnswers / total) * 100).round()}%';
  }
}