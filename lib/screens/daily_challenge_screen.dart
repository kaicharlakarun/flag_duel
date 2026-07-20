import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../data/flag_facts.dart';
import '../models/country_model.dart';
import '../providers/game_provider.dart';
import '../services/daily_challenge_service.dart';
import '../services/notification_service.dart';
import '../widgets/flag_card.dart';
import '../widgets/answer_button.dart';
import 'results_screen.dart';

// ─────────────────────────────────────────────
// DAILY CHALLENGE SCREEN
// Features:
//  - Already-completed state with score + share
//  - Live countdown to next challenge
//  - 10 questions — date seeded, no backend
//  - Streak display
//  - Share result card
//  - No ads during challenge (rewards loyalty)
// ─────────────────────────────────────────────

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  bool _gameStarted = false;
  bool _navigatedToResults = false;
  bool _shouldShowLearnCard(GameProvider provider) {
  final q = provider.currentQuestion;

  if (q == null) return false;

  return q.isAnswered && !q.isCorrect;
}

  @override
  void initState() {
    super.initState();
    DailyChallengeService.instance.startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  void _init() {
    if (DailyChallengeService.instance.isCompletedToday) {
      // Show completed state — don't start game
      setState(() {});
      return;
    }
    _startChallenge();
  }

  void _startChallenge() {
    context.read<GameProvider>().startDailyChallenge();
    setState(() => _gameStarted = true);
  }

  void _onAnswerTap(int index) {
    final provider = context.read<GameProvider>();
    if (!provider.isPlaying) return;
    provider.answerQuestion(index);
    HapticFeedback.selectionClick();
  }

  void _navigateToResults(GameProvider provider)async {
    if (_navigatedToResults) return;
    _navigatedToResults = true;

    final result = provider.buildResult();
    final streak = DailyChallengeService.instance.currentStreak;
await NotificationService.instance.onDailyChallengeCompleted(streak);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ResultsScreen(result: result),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: AppDurations.slow,
      ),
    );
  }

  void _shareResult() {
    final score = DailyChallengeService.instance.todayScore ?? 0;
    final text = AppStrings.shareText.replaceAll('{score}', '$score');
    Share.share(text);
  }

  @override
  void dispose() {
    DailyChallengeService.instance.stopCountdown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Already completed today — show completed state
    if (DailyChallengeService.instance.isCompletedToday && !_gameStarted) {
      return _CompletedState(onShareTap: _shareResult);
    }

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
                  _DailyTopBar(
                    provider: provider,
                    onBackTap: () => Navigator.of(context).pop(),
                  ),

                  // Progress indicator
                  _DailyProgressDots(provider: provider),

                  VSpace(Responsive.spacing(context, 16)),

                  // Flag
                  if (provider.currentQuestion != null)
                    FlagCard(
                      country: provider.currentQuestion!.correctCountry,
                      showLabel: false,
                    ),

                  VSpace(Responsive.spacing(context, 12)),

                  // Question text
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.pagePadding(context).left,
                    ),
                    child: Text(
                      'Which country does this flag belong to?',
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 13),
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  VSpace(Responsive.spacing(context, 12)),

                  // Answer buttons
                 // Answer buttons
if (provider.currentQuestion != null)
  Expanded(
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Column(
        children: [
          Expanded(
            child: _DailyAnswerGrid(
              provider: provider,
              onAnswerTap: _onAnswerTap,
            ),
          ),

          if (_shouldShowLearnCard(provider))
            _DailyLearnCard(
              country:
                  provider.currentQuestion!.correctCountry,
            ),
        ],
      ),
    ),
  ),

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
// DAILY TOP BAR
// ─────────────────────────────────────────────

class _DailyTopBar extends StatelessWidget {
  const _DailyTopBar({
    required this.provider,
    required this.onBackTap,
  });

  final GameProvider provider;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    final streak = DailyChallengeService.instance.currentStreak;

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

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Challenge',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 16),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Question ${provider.currentIndex + 1} of '
                  '${provider.totalQuestions}',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 12),
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          // Streak badge
          if (streak > 0)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                '$streak 🔥',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 14),
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// DAILY PROGRESS DOTS
// 10 dots showing question progress
// ─────────────────────────────────────────────

class _DailyProgressDots extends StatelessWidget {
  const _DailyProgressDots({required this.provider});

  final GameProvider provider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          provider.totalQuestions,
          (i) {
            Color dotColor;
            if (i < provider.questions.length &&
                provider.questions[i].isAnswered) {
              dotColor = provider.questions[i].isCorrect
                  ? AppColors.accentGreen
                  : AppColors.accentRed;
            } else if (i == provider.currentIndex) {
              dotColor = AppColors.accent;
            } else {
              dotColor = AppColors.border;
            }

            return AnimatedContainer(
              duration: AppDurations.fast,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == provider.currentIndex ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// DAILY ANSWER GRID
// ─────────────────────────────────────────────

class _DailyAnswerGrid extends StatelessWidget {
  const _DailyAnswerGrid({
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
        (index) => Padding(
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
// COMPLETED STATE
// Shown when today's challenge is already done
// ─────────────────────────────────────────────

class _CompletedState extends StatelessWidget {
  const _CompletedState({required this.onShareTap});

  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    final score = DailyChallengeService.instance.todayScore ?? 0;
    final streak = DailyChallengeService.instance.currentStreak;
    const total = GameConfig.dailyChallengeQuestionCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Responsive.centerContent(
          context: context,
          child: Padding(
            padding: Responsive.pagePadding(context),
            child: Column(
              children: [
                // Back button
                Align(
                  alignment: Alignment.topLeft,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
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
                ),

                const Spacer(),

                // Completed icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentGreen.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppColors.accentGreen.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: const Center(
                    child: Text('✅', style: TextStyle(fontSize: 44)),
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.5, 0.5),
                      duration: AppDurations.slow,
                      curve: Curves.elasticOut,
                    )
                    .fade(duration: AppDurations.normal),

                const VSpace(24),

                Text(
                  'Challenge Complete!',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 28),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fade(
                      delay: const Duration(milliseconds: 200),
                      duration: AppDurations.normal,
                    )
                    .slideY(
                      begin: 0.2,
                      end: 0,
                      delay: const Duration(milliseconds: 200),
                      duration: AppDurations.normal,
                    ),

                const VSpace(8),

                Text(
                  DailyChallengeService.scoreLabel(score, total),
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 16),
                    color: AppColors.accentGreen,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fade(
                      delay: const Duration(milliseconds: 300),
                      duration: AppDurations.normal,
                    ),

                const VSpace(32),

                // Score display
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _CompletedStat(
                        label: 'Score',
                        value: '$score/$total',
                        color: AppColors.accentGreen,
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.border,
                      ),
                      _CompletedStat(
                        label: 'Streak',
                        value: '$streak 🔥',
                        color: AppColors.accent,
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.border,
                      ),
                      _CompletedStat(
                        label: 'Accuracy',
                        value:
                            '${((score / total) * 100).round()}%',
                        color: AppColors.accentBlue,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fade(
                      delay: const Duration(milliseconds: 400),
                      duration: AppDurations.normal,
                    )
                    .slideY(
                      begin: 0.2,
                      end: 0,
                      delay: const Duration(milliseconds: 400),
                      duration: AppDurations.normal,
                    ),

                const VSpace(24),

                // Countdown to next
                StreamBuilder<Duration>(
                  stream: DailyChallengeService.instance.countdownStream,
                  builder: (_, snap) {
                    final d = snap.data ?? Duration.zero;
                    return Column(
                      children: [
                        Text(
                          'Next challenge in',
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 13),
                            color: AppColors.textMuted,
                          ),
                        ),
                        const VSpace(4),
                        Text(
                          DailyChallengeService.formatCountdown(d),
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 28),
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    );
                  },
                )
                    .animate()
                    .fade(
                      delay: const Duration(milliseconds: 500),
                      duration: AppDurations.normal,
                    ),

                const Spacer(),

                // Share button
                SizedBox(
                  width: double.infinity,
                  height: Responsive.buttonHeight(context),
                  child: ElevatedButton.icon(
                    onPressed: onShareTap,
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: Text(
                      'Share My Score',
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 15),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGreen,
                      foregroundColor: AppColors.background,
                    ),
                  ),
                )
                    .animate()
                    .fade(
                      delay: const Duration(milliseconds: 600),
                      duration: AppDurations.normal,
                    ),

                VSpace(Responsive.safeAreaBottom(context) > 0 ? 8 : 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletedStat extends StatelessWidget {
  const _CompletedStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 20),
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const VSpace(4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 11),
            color: AppColors.textMuted,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}


class _DailyLearnCard extends StatelessWidget {
  const _DailyLearnCard({
    required this.country,
  });

  final Country country;

  @override
  Widget build(BuildContext context) {
    final fact = FlagFacts.get(country.code);

    if (fact == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              AppColors.accentGreen.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📚 Learn',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.accentGreen,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Capital: ${fact.capital}',
          ),

          const SizedBox(height: 6),

          Text(
            fact.funFact,
          ),
        ],
      ),
    );
  }
}