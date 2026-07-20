import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/constants.dart';
import '../models/country_model.dart';
import '../models/question_model.dart';
import '../services/audio_service.dart';
import '../services/question_service.dart';
import '../services/storage_service.dart';

// ─────────────────────────────────────────────
// GAME PROVIDER
// Single ChangeNotifier managing ALL game state.
// Handles:
//  - Classic Quiz
//  - Quick Duel vs AI
//  - Daily Challenge
//  - Continent Challenge
// UI rebuilds only when notifyListeners() fires.
// ─────────────────────────────────────────────

enum GamePhase {
  idle,        // Not in a game
  countdown,   // 3-2-1 before duel starts
  playing,     // Active gameplay
  answerShown, // Brief pause after answer revealed
  finished,    // Game over — show results
}

class GameProvider extends ChangeNotifier {

  // ─────────────────────────────────────────────
  // STATE
  // ─────────────────────────────────────────────

  GameMode _gameMode = GameMode.classicQuiz;
  GamePhase _phase = GamePhase.idle;
  Difficulty _difficulty = Difficulty.advanced;
  Continent _continent = Continent.world;

  List<Question> _questions = [];
  int _currentIndex = 0;
  bool _wasXPDoubled = false;

  // Duel-specific state
  int _playerScore = 0;
  int _aiScore = 0;
  int _duelSecondsRemaining = GameConfig.duelDurationSeconds;
  Timer? _duelTimer;
  Timer? _aiTimer;
  bool _duelExtraTimeUsed = false;
  final List<String> _seenFlagCodes = [];

  // Answer reveal timing
  Timer? _answerRevealTimer;
  static const int _answerRevealMs = 900;       // Duel mode — fast pace
  static const int _learnRevealMs = 3500;        // Quiz/Daily — time to read fact

  // ─────────────────────────────────────────────
  // GETTERS
  // ─────────────────────────────────────────────

  GameMode get gameMode => _gameMode;
  GamePhase get phase => _phase;
  Difficulty get difficulty => _difficulty;
  Continent get continent => _continent;
  List<Question> get questions => List.unmodifiable(_questions);
  int get currentIndex => _currentIndex;
  bool get wasXPDoubled => _wasXPDoubled;
  int get playerScore => _playerScore;
  int get aiScore => _aiScore;
  int get duelSecondsRemaining => _duelSecondsRemaining;
  bool get duelExtraTimeUsed => _duelExtraTimeUsed;

  // ── Derived getters ──────────────────────────

  bool get isPlaying => _phase == GamePhase.playing;
  bool get isFinished => _phase == GamePhase.finished;
  bool get isIdle => _phase == GamePhase.idle;
  bool get isCountdown => _phase == GamePhase.countdown;
  bool get isAnswerShown => _phase == GamePhase.answerShown;

  bool get hasQuestions => _questions.isNotEmpty;

  Question? get currentQuestion =>
      _currentIndex < _questions.length ? _questions[_currentIndex] : null;

  int get totalQuestions => _questions.length;

  int get answeredCount =>
      _questions.where((q) => q.isAnswered).length;

  int get correctCount =>
      _questions.where((q) => q.isCorrect).length;

  int get wrongCount =>
      _questions.where((q) => q.isWrong).length;

  bool get isLastQuestion => _currentIndex >= _questions.length - 1;

  double get progressFraction =>
      _questions.isEmpty ? 0.0 : _currentIndex / _questions.length;

  bool get isDuel => _gameMode == GameMode.quickDuel;
  bool get isClassic => _gameMode == GameMode.classicQuiz;
  bool get isDaily => _gameMode == GameMode.dailyChallenge;
  bool get isContinent => _gameMode == GameMode.continentChallenge;

  String get duelTimerDisplay {
    final m = (_duelSecondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (_duelSecondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get duelTimerIsUrgent => _duelSecondsRemaining <= 10;

  // ─────────────────────────────────────────────
  // GAME INITIALIZATION
  // ─────────────────────────────────────────────

  /// Start a Classic Quiz
  void startClassicQuiz({
    required Continent continent,
    required Difficulty difficulty,
  }) {
    _reset();
    _gameMode = GameMode.classicQuiz;
    _continent = continent;
    _difficulty = difficulty;

    _questions = QuestionService.instance.generateClassicQuiz(
      continent: continent,
      difficulty: difficulty,
    );

    _phase = GamePhase.playing;
    notifyListeners();
  }

  /// Start a Quick Duel
  void startDuel({required Difficulty difficulty}) {
    _reset();
    _gameMode = GameMode.quickDuel;
    _difficulty = difficulty;
    _playerScore = 0;
    _aiScore = 0;
    _duelSecondsRemaining = GameConfig.duelDurationSeconds;
    _duelExtraTimeUsed = false;

    _loadNextDuelQuestion();
    _phase = GamePhase.countdown;
    notifyListeners();
  }

  /// Called after countdown finishes — begin actual duel
  void beginDuelAfterCountdown() {
    _phase = GamePhase.playing;
    _startDuelTimer();
    _scheduleAiAnswer();
    notifyListeners();
  }

  /// Start Daily Challenge
  void startDailyChallenge() {
    _reset();
    _gameMode = GameMode.dailyChallenge;
    _difficulty = Difficulty.expert;

    _questions = QuestionService.instance.generateDailyChallenge();
    _phase = GamePhase.playing;
    notifyListeners();
  }

  /// Start Continent Challenge
  void startContinentChallenge({
    required Continent continent,
    required Difficulty difficulty,
  }) {
    _reset();
    _gameMode = GameMode.continentChallenge;
    _continent = continent;
    _difficulty = difficulty;

    _questions = QuestionService.instance.generateContinentChallenge(
      continent: continent,
      difficulty: difficulty,
    );

    _phase = GamePhase.playing;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // ANSWER HANDLING
  // ─────────────────────────────────────────────

  /// Called when user taps an answer button
  void answerQuestion(int optionIndex) {
    if (_phase != GamePhase.playing) return;
    if (currentQuestion == null) return;
    if (currentQuestion!.isAnswered) return;

    // Apply answer to current question
    _questions[_currentIndex] =
        _questions[_currentIndex].withAnswer(optionIndex);
        // Play sound based on answer
if (_questions[_currentIndex].isCorrect) {
  AudioService.instance.playCorrect();
} else {
  AudioService.instance.playWrong();
}

    final isCorrect = _questions[_currentIndex].isCorrect;

    if (isDuel) {
      if (isCorrect) _playerScore++;
      // Cancel pending AI answer for this question
      _aiTimer?.cancel();
    }

    _phase = GamePhase.answerShown;
    notifyListeners();

    // Auto-advance after reveal
    // Duel: 900ms (fast pace, no learn card)
    // Quiz/Daily: 3500ms (time to read learn card)
    _answerRevealTimer?.cancel();
    final revealMs = isDuel ? _answerRevealMs : _learnRevealMs;
    _answerRevealTimer = Timer(
      Duration(milliseconds: revealMs),
      () => _advanceAfterAnswer(),
    );
  }

  void _advanceAfterAnswer() {
    if (isDuel) {
      _loadNextDuelQuestion();
      _phase = GamePhase.playing;
      _scheduleAiAnswer();
    } else {
      if (isLastQuestion) {
        _finishGame();
      } else {
        _currentIndex++;
        _phase = GamePhase.playing;
      }
    }
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // DUEL MECHANICS
  // ─────────────────────────────────────────────

  void _loadNextDuelQuestion() {
    final next = QuestionService.instance.getNextDuelQuestion(
      difficulty: _difficulty,
      seenCodes: _seenFlagCodes,
    );

    if (next == null) return;

    _seenFlagCodes.add(next.correctCountry.code);
    _questions.add(next);
    _currentIndex = _questions.length - 1;
  }

  void _startDuelTimer() {
    _duelTimer?.cancel();
    _duelTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_duelSecondsRemaining <= 0) {
        _duelTimer?.cancel();
        _aiTimer?.cancel();
        _finishGame();
        return;
      }
      _duelSecondsRemaining--;
      notifyListeners();
    });
  }

  /// Pause duel timer — call before showing rewarded ad dialog
  void pauseDuelTimer() {
    _duelTimer?.cancel();
    _duelTimer = null;
    _aiTimer?.cancel();
    _aiTimer = null;
  }

  /// Resume duel timer — call after rewarded ad completes or dismisses
  void resumeDuelTimer() {
    if (!isDuel || _phase == GamePhase.finished) return;
    _startDuelTimer();
    _scheduleAiAnswer();
    notifyListeners();
  }

  void _scheduleAiAnswer() {
    if (!isDuel || _phase != GamePhase.playing) return;

    _aiTimer?.cancel();

    // AI responds after random delay based on difficulty
    final rate = _getAiCorrectRate();
    final delay = _randomAiDelay();

    _aiTimer = Timer(delay, () {
      if (_phase != GamePhase.playing || !isDuel) return;
      if (currentQuestion == null || currentQuestion!.isAnswered) return;

      // AI answers correctly based on difficulty rate
      final random = Random();
      final aiCorrect = random.nextDouble() < rate;

      if (aiCorrect) {
        _aiScore++;
      }

      // Reveal current question as answered by AI
      _questions[_currentIndex] =
          _questions[_currentIndex].withRevealed();

      _phase = GamePhase.answerShown;
      notifyListeners();

      // Load next after brief pause
      _answerRevealTimer?.cancel();
      _answerRevealTimer = Timer(
        Duration(milliseconds: _answerRevealMs),
        () {
          _loadNextDuelQuestion();
          _phase = GamePhase.playing;
          _scheduleAiAnswer();
          notifyListeners();
        },
      );
    });
  }

  double _getAiCorrectRate() {
    switch (_difficulty) {
      case Difficulty.beginner:
        return GameConfig.aiEasyCorrectRate;
      case Difficulty.advanced:
        return GameConfig.aiMediumCorrectRate;
      case Difficulty.expert:
        return GameConfig.aiHardCorrectRate;
    }
  }

  Duration _randomAiDelay() {
    final random = Random();
    final ms = GameConfig.aiMinDelayMs +
        random.nextInt(
            GameConfig.aiMaxDelayMs - GameConfig.aiMinDelayMs);
    return Duration(milliseconds: ms);
  }

  /// Add extra time after rewarded ad
  void addExtraDuelTime() {
    if (_duelExtraTimeUsed) return;
    _duelSecondsRemaining += GameConfig.duelExtraTimeRewardSeconds;
    _duelExtraTimeUsed = true;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // GAME COMPLETION
  // ─────────────────────────────────────────────

  void _finishGame() {
    _duelTimer?.cancel();
    _aiTimer?.cancel();
    _answerRevealTimer?.cancel();
    _phase = GamePhase.finished;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // RESULT GENERATION
  // ─────────────────────────────────────────────

  QuizResult buildResult({bool wasXPDoubled = false}) {
    _wasXPDoubled = wasXPDoubled;

    switch (_gameMode) {
      case GameMode.quickDuel:
        return QuizResult.fromDuel(
          questions: _questions,
          playerScore: _playerScore,
          aiScore: _aiScore,
          wasXPDoubled: wasXPDoubled,
        );

      case GameMode.dailyChallenge:
        return QuizResult.fromDailyChallenge(
          questions: _questions,
          timeTakenSeconds: 0,
          wasXPDoubled: wasXPDoubled,
        );

      case GameMode.classicQuiz:
      case GameMode.continentChallenge:
        return QuizResult.fromClassicQuiz(
          questions: _questions,
          timeTakenSeconds: 0,
          continent: _continent,
          difficulty: _difficulty,
          wasXPDoubled: wasXPDoubled,
        );
    }
  }

  // ─────────────────────────────────────────────
  // XP DOUBLE
  // ─────────────────────────────────────────────

  void setXPDoubled(bool value) {
    _wasXPDoubled = value;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // SAVE RESULT
  // ─────────────────────────────────────────────

  Future<void> saveResult(QuizResult result) async {
    final storage = StorageService.instance;

    await storage.incrementGamesPlayed();
    await storage.addCorrectAnswers(result.correctCount);
    await storage.addWrongAnswers(result.wrongCount);
    await storage.addXP(result.xpEarned);

    if (result.isPerfect) {
      await storage.incrementPerfectRounds();
    }

    if (isDuel) {
      await storage.incrementDuelsPlayed();
      if (result.isDuelWin == true) {
        await storage.incrementDuelsWon();
      }
    }

    if (isDaily) {
      await storage.completeDailyChallenge(result.correctCount);
    }

    if (isContinent || isClassic) {
      await storage.setContinentStars(_continent, result.starsEarned);
    }

    // Recalculate level
    final newXP = storage.playerXP;
    final newLevel = _calculateLevel(newXP);
    await storage.setPlayerLevel(newLevel);

    if (kDebugMode) {
      debugPrint('GameProvider: Saved result — '
          '${result.correctCount}/${result.totalQuestions} correct, '
          '+${result.xpEarned} XP, level $newLevel');
    }
  }

  int _calculateLevel(int xp) {
    int level = 1;
    for (int i = 0; i < GameConfig.levelThresholds.length; i++) {
      if (xp >= GameConfig.levelThresholds[i]) {
        level = i + 1;
      } else {
        break;
      }
    }
    return level.clamp(1, GameConfig.maxLevel);
  }

  // ─────────────────────────────────────────────
  // RESET
  // ─────────────────────────────────────────────

  void _reset() {
    _duelTimer?.cancel();
    _aiTimer?.cancel();
    _answerRevealTimer?.cancel();
    _questions = [];
    _currentIndex = 0;
    _playerScore = 0;
    _aiScore = 0;
    _duelSecondsRemaining = GameConfig.duelDurationSeconds;
    _duelExtraTimeUsed = false;
    _wasXPDoubled = false;
    _seenFlagCodes.clear();
    _phase = GamePhase.idle;
  }

  /// Full reset — call when returning to home screen
  void resetGame() {
    _reset();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // DISPOSE
  // ─────────────────────────────────────────────

  @override
  void dispose() {
    _duelTimer?.cancel();
    _aiTimer?.cancel();
    _answerRevealTimer?.cancel();
    super.dispose();
  }
}