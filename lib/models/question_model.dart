import 'country_model.dart';
import '../core/constants.dart';

// ─────────────────────────────────────────────
// QUESTION MODEL
// Represents a single quiz question with:
//  - The correct country (flag to display)
//  - 4 answer options (1 correct + 3 wrong)
//  - Current answer state (idle/correct/wrong/revealed)
// ─────────────────────────────────────────────

class Question {
  Question({
    required this.correctCountry,
    required this.options,
    this.selectedIndex,
    this.state = AnswerState.idle,
  }) : assert(
          options.length == GameConfig.answersPerQuestion,
          'Question must have exactly ${GameConfig.answersPerQuestion} options',
        ),
        assert(
          options.contains(correctCountry),
          'Options must contain the correct country',
        );

  /// The country whose flag is being shown
  final Country correctCountry;

  /// All 4 answer options — shuffled order
  /// Always contains correctCountry exactly once
  final List<Country> options;

  /// Which option index the user tapped (null if unanswered)
  final int? selectedIndex;

  /// Current visual state of this question
  final AnswerState state;

  // ── Computed properties ──────────────────────

  /// Asset path for the flag to display
  String get flagAsset => correctCountry.flagAsset;

  /// Index of the correct answer in options list
  int get correctIndex =>
      options.indexWhere((c) => c.code == correctCountry.code);

  /// Whether the user has answered this question
  bool get isAnswered => selectedIndex != null;

  /// Whether the user answered correctly
  bool get isCorrect =>
      isAnswered && selectedIndex == correctIndex;

  /// Whether the user answered incorrectly
  bool get isWrong =>
      isAnswered && selectedIndex != correctIndex;

  /// The country the user selected (null if unanswered)
  Country? get selectedCountry =>
      selectedIndex != null ? options[selectedIndex!] : null;

  // ── State transitions ────────────────────────

  /// Returns a new Question with the user's answer applied
  Question withAnswer(int tappedIndex) {
    if (isAnswered) return this; // ignore double-taps

    final correct = tappedIndex == correctIndex;
    return Question(
      correctCountry: correctCountry,
      options: options,
      selectedIndex: tappedIndex,
      state: correct ? AnswerState.correct : AnswerState.wrong,
    );
  }

  /// Returns a new Question with correct answer revealed
  /// Used when time runs out or hint is shown
  Question withRevealed() {
    return Question(
      correctCountry: correctCountry,
      options: options,
      selectedIndex: selectedIndex,
      state: AnswerState.revealed,
    );
  }

  /// Returns a fresh unanswered copy
  Question reset() {
    return Question(
      correctCountry: correctCountry,
      options: options,
      selectedIndex: null,
      state: AnswerState.idle,
    );
  }

  // ── Answer button state helpers ──────────────

  /// Get the visual state for a specific answer button index
  AnswerButtonState buttonState(int index) {
    if (state == AnswerState.idle) {
      return AnswerButtonState.idle;
    }

    if (index == correctIndex) {
      return AnswerButtonState.correct;
    }

    if (index == selectedIndex && state == AnswerState.wrong) {
      return AnswerButtonState.wrong;
    }

    return AnswerButtonState.dimmed;
  }

  // ── Equality & hashing ───────────────────────

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question &&
          runtimeType == other.runtimeType &&
          correctCountry == other.correctCountry;

  @override
  int get hashCode => correctCountry.hashCode;

  @override
  String toString() =>
      'Question(correct: ${correctCountry.name}, state: $state)';

  // ── copyWith ─────────────────────────────────

  Question copyWith({
    Country? correctCountry,
    List<Country>? options,
    int? selectedIndex,
    AnswerState? state,
    bool clearSelectedIndex = false,
  }) {
    return Question(
      correctCountry: correctCountry ?? this.correctCountry,
      options: options ?? this.options,
      selectedIndex:
          clearSelectedIndex ? null : (selectedIndex ?? this.selectedIndex),
      state: state ?? this.state,
    );
  }
}

// ─────────────────────────────────────────────
// ANSWER BUTTON STATE
// Visual state for each answer button
// Separate from AnswerState which is per-question
// ─────────────────────────────────────────────

enum AnswerButtonState {
  /// Default — no answer selected yet
  idle,

  /// This button is the correct answer (show green)
  correct,

  /// This button was selected but is wrong (show red)
  wrong,

  /// Another button was selected — dim this one
  dimmed,
}

// ─────────────────────────────────────────────
// QUIZ RESULT MODEL
// Summary of a completed quiz round
// Passed to ResultsScreen
// ─────────────────────────────────────────────

class QuizResult {
  const QuizResult({
    required this.gameMode,
    required this.questions,
    required this.correctCount,
    required this.wrongCount,
    required this.totalQuestions,
    required this.xpEarned,
    required this.starsEarned,
    required this.timeTakenSeconds,
    this.isDuelWin,
    this.playerDuelScore,
    this.aiDuelScore,
    this.continent,
    this.difficulty,
    this.wasXPDoubled = false,
  });

  final GameMode gameMode;
  final List<Question> questions;
  final int correctCount;
  final int wrongCount;
  final int totalQuestions;
  final int xpEarned;
  final int starsEarned;
  final int timeTakenSeconds;

  // Duel-specific
  final bool? isDuelWin;
  final int? playerDuelScore;
  final int? aiDuelScore;

  // Context
  final Continent? continent;
  final Difficulty? difficulty;
  final bool wasXPDoubled;

  // ── Computed properties ──────────────────────

  /// Percentage of correct answers (0.0 – 1.0)
  double get accuracy =>
      totalQuestions > 0 ? correctCount / totalQuestions : 0.0;

  /// Whether the user got every question right
  bool get isPerfect => correctCount == totalQuestions && wrongCount == 0;

  /// Human-readable accuracy string e.g. "85%"
  String get accuracyString =>
      '${(accuracy * 100).round()}%';

  /// Whether this result qualifies for a perfect score badge
  bool get earnedPerfectBadge => isPerfect && totalQuestions >= 10;

  // ── Factory constructors ─────────────────────

  factory QuizResult.fromClassicQuiz({
    required List<Question> questions,
    required int timeTakenSeconds,
    required Continent continent,
    required Difficulty difficulty,
    required bool wasXPDoubled,
  }) {
    final correct = questions.where((q) => q.isCorrect).length;
    final wrong = questions.where((q) => q.isWrong).length;
    final accuracy = questions.isNotEmpty ? correct / questions.length : 0.0;
    final stars = _calculateStars(accuracy);
    final baseXP = correct * GameConfig.xpPerCorrectAnswer;
    final bonusXP = accuracy == 1.0 ? GameConfig.xpPerPerfectRound : 0;
    final totalXP = (baseXP + bonusXP) * (wasXPDoubled ? 2 : 1);

    return QuizResult(
      gameMode: GameMode.classicQuiz,
      questions: questions,
      correctCount: correct,
      wrongCount: wrong,
      totalQuestions: questions.length,
      xpEarned: totalXP,
      starsEarned: stars,
      timeTakenSeconds: timeTakenSeconds,
      continent: continent,
      difficulty: difficulty,
      wasXPDoubled: wasXPDoubled,
    );
  }

  factory QuizResult.fromDuel({
    required List<Question> questions,
    required int playerScore,
    required int aiScore,
    required bool wasXPDoubled,
  }) {
    final isWin = playerScore > aiScore;
    final isDraw = playerScore == aiScore;
    final correct = questions.where((q) => q.isCorrect).length;
    final baseXP = correct * GameConfig.xpPerCorrectAnswer;
    final winBonus = isWin ? GameConfig.xpPerDuelWin : 0;
    final totalXP = (baseXP + winBonus) * (wasXPDoubled ? 2 : 1);

    return QuizResult(
      gameMode: GameMode.quickDuel,
      questions: questions,
      correctCount: correct,
      wrongCount: questions.where((q) => q.isWrong).length,
      totalQuestions: questions.length,
      xpEarned: totalXP,
      starsEarned: isWin ? 3 : (isDraw ? 1 : 0),
      timeTakenSeconds: GameConfig.duelDurationSeconds,
      isDuelWin: isWin,
      playerDuelScore: playerScore,
      aiDuelScore: aiScore,
      wasXPDoubled: wasXPDoubled,
    );
  }

  factory QuizResult.fromDailyChallenge({
    required List<Question> questions,
    required int timeTakenSeconds,
    required bool wasXPDoubled,
  }) {
    final correct = questions.where((q) => q.isCorrect).length;
    final wrong = questions.where((q) => q.isWrong).length;
    final accuracy = questions.isNotEmpty ? correct / questions.length : 0.0;
    final stars = _calculateStars(accuracy);
    final baseXP = correct * GameConfig.xpPerCorrectAnswer +
        GameConfig.xpPerDailyChallengeComplete;
    final bonusXP = accuracy == 1.0 ? GameConfig.xpPerPerfectRound : 0;
    final totalXP = (baseXP + bonusXP) * (wasXPDoubled ? 2 : 1);

    return QuizResult(
      gameMode: GameMode.dailyChallenge,
      questions: questions,
      correctCount: correct,
      wrongCount: wrong,
      totalQuestions: questions.length,
      xpEarned: totalXP,
      starsEarned: stars,
      timeTakenSeconds: timeTakenSeconds,
      wasXPDoubled: wasXPDoubled,
    );
  }

  // ── Helpers ──────────────────────────────────

  static int _calculateStars(double accuracy) {
    if (accuracy >= GameConfig.threeStarThreshold) return 3;
    if (accuracy >= GameConfig.twoStarThreshold) return 2;
    if (accuracy >= GameConfig.oneStarThreshold) return 1;
    return 0;
  }
}