import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../core/ad_manager.dart';
import '../providers/game_provider.dart';
import '../providers/player_provider.dart';
import '../services/audio_service.dart';
import '../widgets/flag_card.dart';
import '../widgets/answer_button.dart';
import 'results_screen.dart';

// ─────────────────────────────────────────────
// DUEL SCREEN
// Quick Duel vs AI — 60 second battle
// Features:
//  - 3-2-1 countdown before start
//  - Live score: You vs AI
//  - Animated timer with urgency state
//  - AI opponent with realistic delay
//  - Rewarded ad for +15 seconds
//  - Auto-navigate to results when time ends
// ─────────────────────────────────────────────

class DuelScreen extends StatefulWidget {
  const DuelScreen({super.key});

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen>
    with TickerProviderStateMixin {

  late final AnimationController _countdownController;
  late final AnimationController _timerPulseController;
  late final AnimationController _scoreController;

  int _countdownValue = 3;
  Timer? _countdownTimer;
  bool _navigatedToResults = false;

  @override
  void initState() {
    super.initState();

    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _timerPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _scoreController = AnimationController(
      vsync: this,
      duration: AppDurations.fast,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _startGame());
  }

  void _startGame() {
    final provider = context.read<GameProvider>();
    final player = context.read<PlayerProvider>();
    provider.startDuel(difficulty: player.selectedDifficulty);
    _startCountdown();
  }

  void _startCountdown() {
    _countdownValue = 3;
    _countdownController.forward(from: 0);
AudioService.instance.playCountdownTick(); // ADD THIS

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _countdownValue--);

      if (_countdownValue > 0) {
        _countdownController.forward(from: 0);
        HapticFeedback.lightImpact();
      } else {
        timer.cancel();
        _beginDuel();
      }
    });
  }

  void _beginDuel() {
    if (!mounted) return;
    context.read<GameProvider>().beginDuelAfterCountdown();
    HapticFeedback.mediumImpact();
  }

  void _onAnswerTap(int index) {
    final provider = context.read<GameProvider>();
    if (!provider.isPlaying) return;

    provider.answerQuestion(index);
    HapticFeedback.selectionClick();

    // Animate score update
    _scoreController.forward(from: 0);
  }

  // AFTER — timer pauses while ad plays
Future<void> _onExtraTimeTap() async {
  final provider = context.read<GameProvider>();
  if (provider.duelExtraTimeUsed) return;

  // Pause timer before showing dialog
  provider.pauseDuelTimer();

  final confirmed = await RewardedAdDialog.show(
    context,
    title: AppStrings.rewardedDuelTitle,
    body: AppStrings.rewardedDuelBody,
    rewardLabel: '+15 Seconds',
  );

  if (!confirmed || !mounted) {
    // User dismissed — resume without extra time
    provider.resumeDuelTimer();
    return;
  }

  await AdManager.instance.showRewarded(
    onRewarded: () {
      if (!mounted) return;
      // Add time first then resume
      context.read<GameProvider>().addExtraDuelTime();
      context.read<GameProvider>().resumeDuelTimer();
      HapticFeedback.heavyImpact();
    },
    onFailed: () {
      if (!mounted) return;
      // Ad failed — resume without extra time
      context.read<GameProvider>().resumeDuelTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ad not available. Try again later.')),
      );
    },
    onDismissed: () {
      if (!mounted) return;
      // User closed ad without watching — resume
      context.read<GameProvider>().resumeDuelTimer();
    },
  );
}

  void _navigateToResults() {
    if (_navigatedToResults) return;
    _navigatedToResults = true;

    final provider = context.read<GameProvider>();
    final result = provider.buildResult();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ResultsScreen(result: result),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: AppDurations.slow,
      ),
    );
  }

  @override
  void dispose() {
    _countdownController.dispose();
    _timerPulseController.dispose();
    _scoreController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        // Navigate to results when game finishes
        if (provider.isFinished && !_navigatedToResults) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _navigateToResults(),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              // Main game content
              SafeArea(
                child: Responsive.centerContent(
                  context: context,
                  child: Column(
                    children: [
                      // Top bar — back + timer + extra time
                      _DuelTopBar(
                        provider: provider,
                        timerPulseController: _timerPulseController,
                        onExtraTimeTap: _onExtraTimeTap,
                        onBackTap: () => Navigator.of(context).pop(),
                      ),

                      // Score board
                      _ScoreBoard(
                        provider: provider,
                        scoreController: _scoreController,
                      ),

                      VSpace(Responsive.spacing(context, 12)),

                      // Flag display
                      if (provider.currentQuestion != null)
                        FlagCard(
                          country: provider.currentQuestion!.correctCountry,
                          showLabel: false,
                        ),

                      VSpace(Responsive.spacing(context, 16)),

                      // Question counter
                      Text(
                        'Flag #${provider.currentIndex + 1}',
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 12),
                          color: AppColors.textMuted,
                          letterSpacing: 1,
                        ),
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
                            child: _AnswerGrid(
                              provider: provider,
                              onAnswerTap: _onAnswerTap,
                            ),
                          ),
                        ),

                      VSpace(Responsive.spacing(context, 8)),
                    ],
                  ),
                ),
              ),

              // Countdown overlay
              if (provider.isCountdown)
                _CountdownOverlay(
                  value: _countdownValue,
                  controller: _countdownController,
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// DUEL TOP BAR
// ─────────────────────────────────────────────

class _DuelTopBar extends StatelessWidget {
  const _DuelTopBar({
    required this.provider,
    required this.timerPulseController,
    required this.onExtraTimeTap,
    required this.onBackTap,
  });

  final GameProvider provider;
  final AnimationController timerPulseController;
  final VoidCallback onExtraTimeTap;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    final isUrgent = provider.duelTimerIsUrgent;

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

          const Spacer(),

          // Timer
          AnimatedBuilder(
            animation: timerPulseController,
            builder: (_, child) {
              return Transform.scale(
                scale: isUrgent
                    ? 1.0 + (timerPulseController.value * 0.08)
                    : 1.0,
                child: child,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isUrgent
                    ? AppColors.accentRed.withValues(alpha: 0.15)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: isUrgent
                      ? AppColors.accentRed.withValues(alpha: 0.6)
                      : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    color:
                        isUrgent ? AppColors.accentRed : AppColors.textMuted,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    provider.duelTimerDisplay,
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.timerFontSize(context) * 0.5,
                      fontWeight: FontWeight.w800,
                      color: isUrgent
                          ? AppColors.accentRed
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // Extra time button
          GestureDetector(
            onTap: provider.duelExtraTimeUsed ? null : onExtraTimeTap,
            child: AnimatedOpacity(
              opacity: provider.duelExtraTimeUsed ? 0.3 : 1.0,
              duration: AppDurations.normal,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SCORE BOARD
// ─────────────────────────────────────────────

class _ScoreBoard extends StatelessWidget {
  const _ScoreBoard({
    required this.provider,
    required this.scoreController,
  });

  final GameProvider provider;
  final AnimationController scoreController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Responsive.spacing(context, 12),
          horizontal: Responsive.spacing(context, 16),
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Player score
            Expanded(
              child: _ScoreColumn(
                label: AppStrings.you,
                score: provider.playerScore,
                color: AppColors.accentGreen,
                isPlayer: true,
                controller: scoreController,
              ),
            ),

            // VS divider
            Column(
              children: [
                Text(
                  AppStrings.vs,
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 13),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMuted,
                    letterSpacing: 2,
                  ),
                ),
                const VSpace(4),
                Container(
                  width: 1,
                  height: Responsive.duelPlayerBoxHeight(context) * 0.4,
                  color: AppColors.border,
                ),
              ],
            ),

            // AI score
            Expanded(
              child: _ScoreColumn(
                label: AppStrings.ai,
                score: provider.aiScore,
                color: AppColors.accentBlue,
                isPlayer: false,
                controller: scoreController,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreColumn extends StatelessWidget {
  const _ScoreColumn({
    required this.label,
    required this.score,
    required this.color,
    required this.isPlayer,
    required this.controller,
  });

  final String label;
  final int score;
  final Color color;
  final bool isPlayer;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 11),
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 2,
          ),
        ),
        const VSpace(6),
        AnimatedBuilder(
          animation: controller,
          builder: (_, child) {
            return Transform.scale(
              scale: isPlayer
                  ? 1.0 + (controller.value * 0.15)
                  : 1.0,
              child: child,
            );
          },
          child: Text(
            '$score',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 36),
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.0,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// ANSWER GRID
// ─────────────────────────────────────────────

class _AnswerGrid extends StatelessWidget {
  const _AnswerGrid({
    required this.provider,
    required this.onAnswerTap,
  });

  final GameProvider provider;
  final void Function(int) onAnswerTap;

  @override
  Widget build(BuildContext context) {
    final question = provider.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    return Column(
      children: List.generate(
        GameConfig.answersPerQuestion,
        (index) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: // In _QuizAnswerGrid / _DailyAnswerGrid
AnswerButton(
  country: question.options[index],
  state: question.buttonState(index),
  onTap: provider.isPlaying ? () => onAnswerTap(index) : null,
  isCorrectAnswer: index == question.correctIndex,  // ADD THIS
  showLearnCard: false,  // false for duel mode
)
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// COUNTDOWN OVERLAY
// Shown before duel starts — 3, 2, 1, GO!
// ─────────────────────────────────────────────

class _CountdownOverlay extends StatelessWidget {
  const _CountdownOverlay({
    required this.value,
    required this.controller,
  });

  final int value;
  final AnimationController controller;

  String get _displayText {
    if (value <= 0) return 'GO!';
    return '$value';
  }

  Color get _displayColor {
    if (value <= 0) return AppColors.accentGreen;
    if (value == 1) return AppColors.accentRed;
    return AppColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: AppColors.background.withValues(alpha: 0.92),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: controller,
                builder: (_, child) {
                  final scale = Tween<double>(begin: 1.4, end: 1.0)
                      .animate(CurvedAnimation(
                    parent: controller,
                    curve: Curves.elasticOut,
                  ))
                      .value;

                  final opacity = Tween<double>(begin: 0.0, end: 1.0)
                      .animate(CurvedAnimation(
                    parent: controller,
                    curve: const Interval(0.0, 0.3),
                  ))
                      .value;

                  return Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _displayText,
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 96),
                    fontWeight: FontWeight.w800,
                    color: _displayColor,
                    height: 1.0,
                  ),
                ),
              ),

              const VSpace(16),

              Text(
                value > 0 ? 'Get Ready...' : 'Guess the flags!',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 16),
                  color: AppColors.textMuted,
                  letterSpacing: 1,
                ),
              ).animate().fade(duration: AppDurations.normal),
            ],
          ),
        ),
      ),
    );
  }
}