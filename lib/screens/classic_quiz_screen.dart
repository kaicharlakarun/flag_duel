import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../providers/game_provider.dart';
import '../providers/player_provider.dart';
import '../widgets/flag_card.dart';
import '../widgets/answer_button.dart';
import 'results_screen.dart';

// ─────────────────────────────────────────────
// CLASSIC QUIZ SCREEN
// Features:
//  - Continent + difficulty selection sheet
//  - Progress bar (Q 7 of 20)
//  - Flag display with question number
//  - 4 answer buttons with state
//  - Auto-advance after answer reveal
//  - Banner ad at bottom (results screen only)
// ─────────────────────────────────────────────

class ClassicQuizScreen extends StatefulWidget {
  const ClassicQuizScreen({
    super.key,
    this.preselectedContinent,
    this.preselectedDifficulty,
  });

  final Continent? preselectedContinent;
  final Difficulty? preselectedDifficulty;

  @override
  State<ClassicQuizScreen> createState() => _ClassicQuizScreenState();
}

class _ClassicQuizScreenState extends State<ClassicQuizScreen> {
  bool _gameStarted = false;
  bool _navigatedToResults = false;
  Continent _selectedContinent = Continent.world;
  Difficulty _selectedDifficulty = Difficulty.advanced;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  void _init() {
    final player = context.read<PlayerProvider>();
    _selectedDifficulty = player.selectedDifficulty;

    if (widget.preselectedContinent != null &&
        widget.preselectedDifficulty != null) {
      // Coming from continent screen — start directly
      _selectedContinent = widget.preselectedContinent!;
      _selectedDifficulty = widget.preselectedDifficulty!;
      _startGame();
    } else {
      // Show selection sheet
      _showSelectionSheet();
    }
  }

  void _showSelectionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      builder: (_) => _QuizSetupSheet(
        initialContinent: _selectedContinent,
        initialDifficulty: _selectedDifficulty,
        onStart: (continent, difficulty) {
          _selectedContinent = continent;
          _selectedDifficulty = difficulty;
          Navigator.pop(context);
          _startGame();
        },
        onCancel: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _startGame() {
    final provider = context.read<GameProvider>();
    provider.startClassicQuiz(
      continent: _selectedContinent,
      difficulty: _selectedDifficulty,
    );
    setState(() => _gameStarted = true);
  }

  void _onAnswerTap(int index) {
    final provider = context.read<GameProvider>();
    if (!provider.isPlaying) return;
    provider.answerQuestion(index);
    HapticFeedback.selectionClick();
  }

  void _navigateToResults(GameProvider provider) {
    if (_navigatedToResults) return;
    _navigatedToResults = true;

    final result = provider.buildResult();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ResultsScreen(result: result),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: AppDurations.slow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_gameStarted) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.accent,
            strokeWidth: 2,
          ),
        ),
      );
    }

    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        if (provider.isFinished && !_navigatedToResults) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _navigateToResults(provider),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            bottom: false,
            child: Responsive.centerContent(
              context: context,
              child: Column(
                children: [
                  // Top bar
                  _QuizTopBar(
                    provider: provider,
                    continent: _selectedContinent,
                    onBackTap: () => Navigator.of(context).pop(),
                  ),

                  // Progress bar
                  _QuizProgressBar(provider: provider),

                  VSpace(Responsive.spacing(context, 16)),

                  // Flag
                  if (provider.currentQuestion != null)
                    FlagCard(
                      country: provider.currentQuestion!.correctCountry,
                      showLabel: false,
                    ),

                  VSpace(Responsive.spacing(context, 12)),

                  // Question counter + difficulty badge
                  _QuestionMeta(
                    provider: provider,
                    difficulty: _selectedDifficulty,
                  ),

                  VSpace(Responsive.spacing(context, 12)),

                  // Answer buttons
                  if (provider.currentQuestion != null)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              Responsive.pagePadding(context).left,
                        ),
                        child: _QuizAnswerGrid(
                          provider: provider,
                          onAnswerTap: _onAnswerTap,
                        ),
                      ),
                    ),

                  // Banner ad space at bottom
                  SizedBox(
                    height: Responsive.adBannerBottomPadding(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// QUIZ TOP BAR
// ─────────────────────────────────────────────

class _QuizTopBar extends StatelessWidget {
  const _QuizTopBar({
    required this.provider,
    required this.continent,
    required this.onBackTap,
  });

  final GameProvider provider;
  final Continent continent;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
        vertical: Responsive.spacing(context, 12),
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: onBackTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),

          const HSpace(12),

          // Mode title + continent
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Classic Quiz',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 16),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${continent.emoji} ${continent.label}',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 12),
                    color: continent.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Correct count badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.accentGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: AppColors.accentGreen.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              '✓ ${provider.correctCount}',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 13),
                fontWeight: FontWeight.w700,
                color: AppColors.accentGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// QUIZ PROGRESS BAR
// ─────────────────────────────────────────────

class _QuizProgressBar extends StatelessWidget {
  const _QuizProgressBar({required this.provider});

  final GameProvider provider;

  @override
  Widget build(BuildContext context) {
    final progress = provider.totalQuestions > 0
        ? provider.currentIndex / provider.totalQuestions
        : 0.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${provider.currentIndex + 1}',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 12),
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                'of ${provider.totalQuestions}',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 12),
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const VSpace(6),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.surface2,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              minHeight: Responsive.xpBarHeight(context),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// QUESTION META
// ─────────────────────────────────────────────

class _QuestionMeta extends StatelessWidget {
  const _QuestionMeta({
    required this.provider,
    required this.difficulty,
  });

  final GameProvider provider;
  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Which country does this flag belong to?',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 13),
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// QUIZ ANSWER GRID
// ─────────────────────────────────────────────

class _QuizAnswerGrid extends StatelessWidget {
  const _QuizAnswerGrid({
    required this.provider,
    required this.onAnswerTap,
  });

  final GameProvider provider;
  final void Function(int) onAnswerTap;

  @override
  Widget build(BuildContext context) {
  final question = provider.currentQuestion;
  if (question == null) return const SizedBox.shrink();

  return SingleChildScrollView(
    child: Column(
      children: List.generate(
        GameConfig.answersPerQuestion,
        (index) => Padding(        // ← No more Expanded
          padding: const EdgeInsets.only(bottom: 8),
          child: AnswerButton(
            country: question.options[index],
            state: question.buttonState(index),
            onTap: provider.isPlaying ? () => onAnswerTap(index) : null,
            isCorrectAnswer: index == question.correctIndex,
            showLearnCard: true,
          ),
        ),
      ),
    ),
  );
}
}

// ─────────────────────────────────────────────
// QUIZ SETUP BOTTOM SHEET
// Shown before quiz starts
// User picks continent + difficulty
// ─────────────────────────────────────────────

class _QuizSetupSheet extends StatefulWidget {
  const _QuizSetupSheet({
    required this.initialContinent,
    required this.initialDifficulty,
    required this.onStart,
    required this.onCancel,
  });

  final Continent initialContinent;
  final Difficulty initialDifficulty;
  final void Function(Continent, Difficulty) onStart;
  final VoidCallback onCancel;

  @override
  State<_QuizSetupSheet> createState() => _QuizSetupSheetState();
}

class _QuizSetupSheetState extends State<_QuizSetupSheet> {
  late Continent _continent;
  late Difficulty _difficulty;

  @override
  void initState() {
    super.initState();
    _continent = widget.initialContinent;
    _difficulty = widget.initialDifficulty;
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),

          const VSpace(20),

          Text(
            'Set Up Quiz',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 22),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),

          const VSpace(20),

          // Continent label
          Text(
            'CONTINENT',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 10),
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 2,
            ),
          ),

          const VSpace(10),

          // Continent chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Continent.values.map((c) {
              final isSelected = _continent == c;
              return GestureDetector(
                onTap: () => setState(() => _continent = c),
                child: AnimatedContainer(
                  duration: AppDurations.fast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? c.color.withValues(alpha: 0.15)
                        : AppColors.surface2,
                    borderRadius:
                        BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: isSelected
                          ? c.color.withValues(alpha: 0.6)
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '${c.emoji} ${c.label}',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 13),
                      fontWeight: FontWeight.w600,
                      color: isSelected ? c.color : AppColors.textMuted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const VSpace(20),

          // Difficulty label
          Text(
            'DIFFICULTY',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 10),
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 2,
            ),
          ),

          const VSpace(10),

          // Difficulty chips
          Row(
            children: Difficulty.values.map((d) {
              final isSelected = _difficulty == d;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _difficulty = d),
                    child: AnimatedContainer(
                      duration: AppDurations.fast,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? d.color.withValues(alpha: 0.12)
                            : AppColors.surface2,
                        borderRadius:
                            BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: isSelected
                              ? d.color.withValues(alpha: 0.5)
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        d.label,
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 12),
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? d.color
                              : AppColors.textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const VSpace(24),

          // Start button
          SizedBox(
            width: double.infinity,
            height: Responsive.buttonHeight(context),
            child: ElevatedButton(
              onPressed: () => widget.onStart(_continent, _difficulty),
              child: Text(
                'Start Quiz',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 16),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const VSpace(10),

          // Cancel
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: widget.onCancel,
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 14),
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}