import 'dart:math';
import '../core/constants.dart';
import '../data/flag_data.dart';
import '../models/country_model.dart';
import '../models/question_model.dart';

// ─────────────────────────────────────────────
// QUESTION SERVICE
// Generates randomized quiz questions.
// Handles:
//  - Correct answer selection
//  - Wrong answer distractor generation
//    (similar-looking flags prioritized)
//  - Shuffle so correct answer isn't always
//    in the same position
//  - Difficulty filtering
//  - Continent filtering
//  - No repeat questions in same session
// ─────────────────────────────────────────────

class QuestionService {
  QuestionService._();

  static final QuestionService instance = QuestionService._();

  final Random _random = Random();

  // ─────────────────────────────────────────────
  // CLASSIC QUIZ
  // ─────────────────────────────────────────────

  /// Generate questions for a classic quiz round
  List<Question> generateClassicQuiz({
    required Continent continent,
    required Difficulty difficulty,
    int count = GameConfig.classicQuizQuestionCount,
  }) {
    final pool = FlagData.byContinentAndDifficulty(continent, difficulty);

    if (pool.length < GameConfig.answersPerQuestion) {
      // Fallback to all countries if pool too small
      return _generateQuestions(
        pool: FlagData.all,
        count: count,
      );
    }

    return _generateQuestions(
      pool: pool,
      count: count,
    );
  }

  // ─────────────────────────────────────────────
  // DUEL QUESTIONS
  // Generates an unlimited stream of questions
  // for the duel timer — fetched one at a time
  // ─────────────────────────────────────────────

  /// Generates a batch of duel questions
  /// Call again when batch is exhausted
  List<Question> generateDuelBatch({
    required Difficulty difficulty,
    int batchSize = 30,
    List<String> excludeCodes = const [],
  }) {
    var pool = FlagData.byDifficulty(difficulty);

    // Exclude recently seen flags if pool is large enough
    if (pool.length > batchSize + excludeCodes.length) {
      pool = pool
          .where((c) => !excludeCodes.contains(c.code))
          .toList();
    }

    return _generateQuestions(
      pool: pool,
      count: batchSize.clamp(1, pool.length),
    );
  }

  // ─────────────────────────────────────────────
  // DAILY CHALLENGE
  // Uses date seed for consistent questions
  // Same questions for everyone on same day
  // ─────────────────────────────────────────────

  /// Generate daily challenge questions
  /// Seeded by date so same questions appear all day
  List<Question> generateDailyChallenge({
    DateTime? date,
    int count = GameConfig.dailyChallengeQuestionCount,
  }) {
    final target = date ?? DateTime.now();

    // Create deterministic seed from date
    final seed = target.year * 10000 +
        target.month * 100 +
        target.day;

    final seededRandom = Random(seed);

    // Use all countries for daily challenge — expert level
    final pool = List<Country>.from(FlagData.all);
    _shuffleWithRandom(pool, seededRandom);

    final selected = pool.take(count).toList();

    return selected.map((country) {
      final distractors = _getDistractors(
        correct: country,
        pool: FlagData.all,
        random: seededRandom,
      );
      final options = [country, ...distractors];
      _shuffleWithRandom(options, seededRandom);
      return Question(
        correctCountry: country,
        options: options,
      );
    }).toList();
  }

  // ─────────────────────────────────────────────
  // CONTINENT CHALLENGE
  // ─────────────────────────────────────────────

  List<Question> generateContinentChallenge({
    required Continent continent,
    required Difficulty difficulty,
  }) {
    return generateClassicQuiz(
      continent: continent,
      difficulty: difficulty,
      count: GameConfig.classicQuizQuestionCount,
    );
  }

  // ─────────────────────────────────────────────
  // CORE GENERATOR
  // ─────────────────────────────────────────────

  List<Question> _generateQuestions({
    required List<Country> pool,
    required int count,
  }) {
    if (pool.isEmpty) return [];

    // Shuffle pool for random question order
    final shuffled = List<Country>.from(pool)..shuffle(_random);

    // Take requested count (or all if pool smaller)
    final selected = shuffled.take(count.clamp(1, shuffled.length)).toList();

    return selected.map((country) {
      final distractors = _getDistractors(
        correct: country,
        pool: pool,
        random: _random,
      );

      final options = [country, ...distractors];
      options.shuffle(_random);

      return Question(
        correctCountry: country,
        options: options,
      );
    }).toList();
  }

  // ─────────────────────────────────────────────
  // DISTRACTOR GENERATION
  // Picks 3 wrong answers that are:
  //  1. Same continent preferred (harder, more realistic)
  //  2. Similar difficulty preferred
  //  3. Never duplicates
  // ─────────────────────────────────────────────

  List<Country> _getDistractors({
    required Country correct,
    required List<Country> pool,
    required Random random,
  }) {
    // Remove correct answer from candidates
    final candidates = pool.where((c) => c.code != correct.code).toList();

    // Priority 1: Same continent, same difficulty
    final sameContinentSameDiff = candidates
        .where((c) =>
            c.continent == correct.continent &&
            c.difficulty == correct.difficulty)
        .toList();

    // Priority 2: Same continent, any difficulty
    final sameContinentAnyDiff = candidates
        .where((c) =>
            c.continent == correct.continent &&
            c.difficulty != correct.difficulty)
        .toList();

    // Priority 3: Different continent
    final differentContinent = candidates
        .where((c) => c.continent != correct.continent)
        .toList();

    final selected = <Country>[];
    const needed = GameConfig.answersPerQuestion - 1; // 3 distractors

    // Fill from priority pools
    _fillFromPool(
        sameContinentSameDiff, selected, needed, random);
    if (selected.length < needed) {
      _fillFromPool(
          sameContinentAnyDiff, selected, needed, random);
    }
    if (selected.length < needed) {
      _fillFromPool(
          differentContinent, selected, needed, random);
    }

    // Safety fallback — should never happen with 254 countries
    if (selected.length < needed) {
      final remaining = candidates
          .where((c) => !selected.contains(c))
          .toList()
        ..shuffle(random);
      selected.addAll(remaining.take(needed - selected.length));
    }

    return selected.take(needed).toList();
  }

  void _fillFromPool(
    List<Country> pool,
    List<Country> selected,
    int needed,
    Random random,
  ) {
    final available = pool
        .where((c) => !selected.contains(c))
        .toList()
      ..shuffle(random);

    final toTake = (needed - selected.length).clamp(0, available.length);
    selected.addAll(available.take(toTake));
  }

  // ─────────────────────────────────────────────
  // SHUFFLE UTILITY
  // ─────────────────────────────────────────────

  void _shuffleWithRandom<T>(List<T> list, Random random) {
    for (int i = list.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final temp = list[i];
      list[i] = list[j];
      list[j] = temp;
    }
  }

  // ─────────────────────────────────────────────
  // SINGLE QUESTION GENERATOR
  // Used in duel mode to get next question
  // ─────────────────────────────────────────────

  /// Get a single next question for duel mode
  /// [seenCodes] — codes already shown this session
  Question? getNextDuelQuestion({
    required Difficulty difficulty,
    required List<String> seenCodes,
  }) {
    var pool = FlagData.byDifficulty(difficulty);

    // Filter out recently seen
    final unseen = pool.where((c) => !seenCodes.contains(c.code)).toList();

    // If we've seen everything, reset
    final activePool = unseen.isNotEmpty ? unseen : pool;
    activePool.shuffle(_random);

    final correct = activePool.first;
    final distractors = _getDistractors(
      correct: correct,
      pool: pool,
      random: _random,
    );

    final options = [correct, ...distractors]..shuffle(_random);

    return Question(
      correctCountry: correct,
      options: options,
    );
  }

  // ─────────────────────────────────────────────
  // VALIDATION
  // ─────────────────────────────────────────────

  /// Returns true if enough countries exist
  /// for the requested continent + difficulty combo
  bool canGenerateQuiz({
    required Continent continent,
    required Difficulty difficulty,
    int minRequired = GameConfig.answersPerQuestion,
  }) {
    final pool = FlagData.byContinentAndDifficulty(continent, difficulty);
    return pool.length >= minRequired;
  }

  /// Returns minimum question count possible
  /// for a given continent + difficulty
  int maxQuestionsAvailable({
    required Continent continent,
    required Difficulty difficulty,
  }) {
    return FlagData.byContinentAndDifficulty(continent, difficulty).length;
  }
}