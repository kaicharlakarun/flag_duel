import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/question_model.dart';
import '../services/question_service.dart';
import '../services/storage_service.dart';

// ─────────────────────────────────────────────
// DAILY CHALLENGE SERVICE
// Manages daily challenge state:
//  - Whether today's challenge is available
//  - Countdown to next challenge
//  - Question generation with date seed
//  - Streak tracking
//  - Score persistence
// No backend needed — all local + date-seeded
// ─────────────────────────────────────────────

class DailyChallengeService {
  DailyChallengeService._();

  static final DailyChallengeService instance = DailyChallengeService._();

  Timer? _countdownTimer;
  final _countdownController =
      StreamController<Duration>.broadcast();

  // ── Public stream ────────────────────────────

  /// Stream of time remaining until next challenge
  /// Emits every second when countdown is active
  Stream<Duration> get countdownStream => _countdownController.stream;

  // ─────────────────────────────────────────────
  // STATE CHECKS
  // ─────────────────────────────────────────────

  /// Whether the user can play today's challenge
  bool get isAvailableToday {
    return !StorageService.instance.isDailyCompletedToday;
  }

  /// Whether today's challenge is already done
  bool get isCompletedToday {
    return StorageService.instance.isDailyCompletedToday;
  }

  /// Today's score if completed, null if not played
  int? get todayScore {
    if (!isCompletedToday) return null;
    return StorageService.instance.dailyChallengeScore;
  }

  /// Current daily streak count
  int get currentStreak {
    return StorageService.instance.dailyChallengeStreak;
  }

  // ─────────────────────────────────────────────
  // QUESTION GENERATION
  // ─────────────────────────────────────────────

  /// Get today's challenge questions
  /// Same questions every time called today (date-seeded)
  List<Question> getTodaysQuestions() {
    return QuestionService.instance.generateDailyChallenge(
      date: DateTime.now(),
    );
  }

  /// Preview questions for a specific date (testing/debug)
  List<Question> getQuestionsForDate(DateTime date) {
    return QuestionService.instance.generateDailyChallenge(date: date);
  }

  // ─────────────────────────────────────────────
  // COMPLETION
  // ─────────────────────────────────────────────

  /// Call when user completes today's challenge
  Future<void> completeChallenge(int score) async {
    await StorageService.instance.completeDailyChallenge(score);
    if (kDebugMode) {
      debugPrint(
          'DailyChallengeService: Completed with score $score, '
          'streak: $currentStreak');
    }
  }

  // ─────────────────────────────────────────────
  // COUNTDOWN TIMER
  // ─────────────────────────────────────────────

  /// Start streaming countdown to midnight (next challenge)
  void startCountdown() {
    _countdownTimer?.cancel();

    // Emit immediately
    _countdownController.add(_timeUntilMidnight());

    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        final remaining = _timeUntilMidnight();
        _countdownController.add(remaining);

        // Auto-stop at midnight
        if (remaining.inSeconds <= 0) {
          _countdownTimer?.cancel();
        }
      },
    );
  }

  /// Stop countdown stream
  void stopCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  /// Time remaining until midnight local time
  Duration _timeUntilMidnight() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final remaining = midnight.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  // ─────────────────────────────────────────────
  // FORMATTING HELPERS
  // ─────────────────────────────────────────────

  /// Format duration as HH:MM:SS
  static String formatCountdown(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Format duration as human readable
  /// e.g. "3h 24m" or "45m" or "30s"
  static String formatCountdownHuman(Duration duration) {
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    }
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    }
    return '${duration.inSeconds}s';
  }

  /// Streak message based on count
  static String streakMessage(int streak) {
    if (streak == 0) return 'Start your streak today!';
    if (streak == 1) return '1 day streak — keep going!';
    if (streak < 7) return '$streak day streak 🔥';
    if (streak < 14) return '$streak day streak 🔥 One week strong!';
    if (streak < 30) return '$streak day streak 🔥 Incredible!';
    return '$streak day streak 🏆 Legendary!';
  }

  /// Score label for display
  static String scoreLabel(int score, int total) {
    final pct = total > 0 ? (score / total * 100).round() : 0;
    if (pct == 100) return 'Perfect! $score/$total 🌟';
    if (pct >= 80) return 'Great! $score/$total';
    if (pct >= 60) return 'Good! $score/$total';
    return '$score/$total — Try again tomorrow!';
  }

  // ─────────────────────────────────────────────
  // DISPOSE
  // ─────────────────────────────────────────────

  void dispose() {
    _countdownTimer?.cancel();
    _countdownController.close();
  }
}