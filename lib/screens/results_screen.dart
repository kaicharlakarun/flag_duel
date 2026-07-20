import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../core/ad_manager.dart';
import '../data/flag_facts.dart';
import '../models/question_model.dart';
import '../providers/game_provider.dart';
import '../providers/player_provider.dart';
import '../services/audio_service.dart';
import '../widgets/ad_banner_widget.dart';
import '../widgets/flag_card.dart';
import 'home_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.result});
  final QuizResult result;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with TickerProviderStateMixin {

  late final AnimationController _scoreRevealController;
  late final AnimationController _xpBarController;
  late final AnimationController _starsController;

  bool _xpDoubled = false;
  bool _adOfferShown = false;
  bool _resultSaved = false;
  int _displayedXP = 0;
  int _levelBefore = 1;
  int _levelAfter = 1;
  bool _leveledUp = false;

  late final AdBannerWidget _bannerAd;

  // Did You Know — pick one wrong answer country for the fact
  String? _didYouKnowCode;
  FlagFact? _didYouKnowFact;

  @override
  void initState() {
    super.initState();

    _scoreRevealController = AnimationController(
      vsync: this,
      duration: AppDurations.scoreReveal,
    );
    _xpBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _starsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _bannerAd = AdBannerWidget();
    _pickDidYouKnow();

    WidgetsBinding.instance.addPostFrameCallback((_) => _initResults());
  }

  // ── Pick a "Did You Know" country from wrong answers ──
  void _pickDidYouKnow() {
    // Prefer a question the user got wrong — more educational
    final wrongQuestions = widget.result.questions
        .where((q) => q.isWrong)
        .toList();

    final candidates = wrongQuestions.isNotEmpty
        ? wrongQuestions
        : widget.result.questions;

    for (final q in candidates) {
      final fact = FlagFacts.get(q.correctCountry.code);
      if (fact != null) {
        _didYouKnowCode = q.correctCountry.code;
        _didYouKnowFact = fact;

        // Find the country name
        _didYouKnowCountryName = q.correctCountry.name;
        break;
      }
    }
  }

  String _didYouKnowCountryName = '';

  Future<void> _initResults() async {
    if (!mounted) return;

    final playerProvider = context.read<PlayerProvider>();
    _levelBefore = playerProvider.level;
    _displayedXP = widget.result.xpEarned;

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _scoreRevealController.forward();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _starsController.forward();

    if (!widget.result.gameMode.isDailyChallenge && !_adOfferShown) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      _adOfferShown = true;
      await _showDoubleXPOffer();
    }

    await _saveResult();

    if (!mounted) return;
    _xpBarController.forward();
    HapticFeedback.mediumImpact();
  }

  Future<void> _showDoubleXPOffer() async {
    if (!mounted) return;

    final confirmed = await RewardedAdDialog.show(
      context,
      title: AppStrings.rewardedXPTitle,
      body: AppStrings.rewardedXPBody,
      rewardLabel: '+${widget.result.xpEarned} XP',
    );

    if (!confirmed || !mounted) return;

    await AdManager.instance.showRewarded(
      onRewarded: () {
        if (!mounted) return;
        setState(() {
          _xpDoubled = true;
          _displayedXP = widget.result.xpEarned * 2;
        });
        HapticFeedback.heavyImpact();
      },
      onFailed: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ad not available. Try again later.')),
        );
      },
    );
  }

  Future<void> _saveResult() async {
    if (_resultSaved || !mounted) return;
    _resultSaved = true;

    final gameProvider = context.read<GameProvider>();
    final playerProvider = context.read<PlayerProvider>();

    final finalResult = _xpDoubled ? _buildDoubledResult() : widget.result;

    await gameProvider.saveResult(finalResult);
    if (!mounted) return;

    final notifications = await playerProvider.onGameComplete(finalResult);
    if (!mounted) return;

    _levelAfter = playerProvider.level;
    _leveledUp = _levelAfter > _levelBefore;
    if (_leveledUp) AudioService.instance.playLevelUp();

    for (final notification in notifications) {
      if (!mounted) break;
      _showAchievementToast(notification);
      await Future.delayed(const Duration(milliseconds: 1500));
    }

    if (mounted) setState(() {});

    await AdManager.instance.tryShowInterstitial();
  }

  QuizResult _buildDoubledResult() {
    switch (widget.result.gameMode) {
      case GameMode.quickDuel:
        return QuizResult.fromDuel(
          questions: widget.result.questions,
          playerScore: widget.result.playerDuelScore ?? 0,
          aiScore: widget.result.aiDuelScore ?? 0,
          wasXPDoubled: true,
        );
      case GameMode.dailyChallenge:
        return QuizResult.fromDailyChallenge(
          questions: widget.result.questions,
          timeTakenSeconds: widget.result.timeTakenSeconds,
          wasXPDoubled: true,
        );
      case GameMode.classicQuiz:
      case GameMode.continentChallenge:
        return QuizResult.fromClassicQuiz(
          questions: widget.result.questions,
          timeTakenSeconds: widget.result.timeTakenSeconds,
          continent: widget.result.continent ?? Continent.world,
          difficulty: widget.result.difficulty ?? Difficulty.advanced,
          wasXPDoubled: true,
        );
    }
  }

  void _showAchievementToast(notification) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Text(notification.achievement.emoji,
                style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '🏆 Achievement Unlocked!',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 11),
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    notification.achievement.title,
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 13),
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '+${notification.xpEarned} XP',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 13),
                color: AppColors.accentGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: const BorderSide(color: AppColors.accent, width: 1),
        ),
      ),
    );
  }

  void _playAgain() => Navigator.of(context).pop();

  void _goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: AppDurations.slow,
      ),
      (route) => false,
    );
  }

  void _shareResult() {
    final mode = widget.result.gameMode.label;
    final score = '${widget.result.correctCount}/${widget.result.totalQuestions}';
    final accuracy = widget.result.accuracyString;
    Share.share(
      'I scored $score ($accuracy) in Flag Duel $mode! '
      'Can you beat me? 🏳️🌍 #FlagDuel',
    );
  }

  @override
  void dispose() {
    _scoreRevealController.dispose();
    _xpBarController.dispose();
    _starsController.dispose();
    _bannerAd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Responsive.centerContent(
              context: context,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: _ResultsHeader(result: widget.result),
                  ),

                  // Score reveal
                  SliverToBoxAdapter(
                    child: _ScoreReveal(
                      result: widget.result,
                      controller: _scoreRevealController,
                      starsController: _starsController,
                    ),
                  ),

                  // Duel scores
                  if (widget.result.gameMode == GameMode.quickDuel)
                    SliverToBoxAdapter(
                      child: _DuelScoreRow(result: widget.result),
                    ),

                  const SliverToBoxAdapter(child: VSpace(16)),

                  // XP earned
                  SliverToBoxAdapter(
                    child: _XPEarnedCard(
                      xpEarned: _displayedXP,
                      wasDoubled: _xpDoubled,
                      levelBefore: _levelBefore,
                      levelAfter: _levelAfter,
                      leveledUp: _leveledUp,
                      controller: _xpBarController,
                    ),
                  ),

                  const SliverToBoxAdapter(child: VSpace(16)),

                  // Answer breakdown
                  SliverToBoxAdapter(
                    child: _AnswerBreakdown(result: widget.result),
                  ),

                  const SliverToBoxAdapter(child: VSpace(16)),

                  // ── NEW: Did You Know card ──────────
                  if (_didYouKnowFact != null && _didYouKnowCode != null)
                    SliverToBoxAdapter(
                      child: _DidYouKnowCard(
                        countryCode: _didYouKnowCode!,
                        countryName: _didYouKnowCountryName,
                        fact: _didYouKnowFact!,
                        questions: widget.result.questions,
                      ),
                    ),

                  const SliverToBoxAdapter(child: VSpace(24)),

                  // Action buttons
                  SliverToBoxAdapter(
                    child: _ActionButtons(
                      onPlayAgain: _playAgain,
                      onGoHome: _goHome,
                      onShare: _shareResult,
                    ),
                  ),

                  // Banner space
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: Responsive.adBannerBottomPadding(context),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Banner ad pinned at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _bannerAd,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// RESULTS HEADER
// ─────────────────────────────────────────────

class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.result});
  final QuizResult result;

  String get _headline {
    if (result.gameMode == GameMode.quickDuel) {
      if (result.isDuelWin == true) return AppStrings.youWin;
      if (result.isDuelWin == false) return AppStrings.youLose;
      return AppStrings.draw;
    }
    if (result.isPerfect) return AppStrings.perfectScore;
    if (result.accuracy >= 0.8) return 'Great Job!';
    if (result.accuracy >= 0.6) return 'Good Effort!';
    return 'Keep Practicing!';
  }

  Color get _headlineColor {
    if (result.gameMode == GameMode.quickDuel) {
      if (result.isDuelWin == true) return AppColors.accentGreen;
      if (result.isDuelWin == false) return AppColors.accentRed;
      return AppColors.accent;
    }
    if (result.accuracy >= 0.8) return AppColors.accentGreen;
    if (result.accuracy >= 0.6) return AppColors.accent;
    return AppColors.accentRed;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
        vertical: Responsive.spacing(context, 16),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.textPrimary, size: 20),
            ),
          ),
          const HSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _headline,
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 24),
                    fontWeight: FontWeight.w800,
                    color: _headlineColor,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  result.gameMode.label,
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 12),
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fade(duration: AppDurations.normal);
  }
}

// ─────────────────────────────────────────────
// SCORE REVEAL
// ─────────────────────────────────────────────

class _ScoreReveal extends StatelessWidget {
  const _ScoreReveal({
    required this.result,
    required this.controller,
    required this.starsController,
  });

  final QuizResult result;
  final AnimationController controller;
  final AnimationController starsController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(Responsive.spacing(context, 24)),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            AnimatedBuilder(
              animation: controller,
              builder: (_, __) {
                final value = (controller.value * result.correctCount).round();
                return Text(
                  '$value',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.scoreFontSize(context),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.0,
                  ),
                );
              },
            ),
            Text(
              'out of ${result.totalQuestions}',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 14),
                color: AppColors.textMuted,
              ),
            ),
            const VSpace(16),
            Text(
              result.accuracyString,
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 28),
                fontWeight: FontWeight.w700,
                color: _accuracyColor(result.accuracy),
              ),
            ).animate().fade(
                  delay: const Duration(milliseconds: 500),
                  duration: AppDurations.normal,
                ),
            const VSpace(16),
            AnimatedBuilder(
              animation: starsController,
              builder: (_, __) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final earned = i < result.starsEarned;
                    final delay = i * 0.2;
                    final progress =
                        ((starsController.value - delay) / 0.6).clamp(0.0, 1.0);
                    return Transform.scale(
                      scale: earned
                          ? 1.0 +
                              (Curves.elasticOut.transform(progress) - 1.0) * 0.4
                          : 1.0,
                      child: Icon(
                        earned ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: earned ? AppColors.accent : AppColors.border,
                        size: Responsive.adaptive(
                          context,
                          normal: 36.0,
                          tablet: 44.0,
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    )
        .animate()
        .fade(
          delay: const Duration(milliseconds: 200),
          duration: AppDurations.normal,
        )
        .slideY(
          begin: 0.15,
          end: 0,
          delay: const Duration(milliseconds: 200),
          duration: AppDurations.normal,
          curve: Curves.easeOut,
        );
  }

  Color _accuracyColor(double accuracy) {
    if (accuracy >= 0.9) return AppColors.accentGreen;
    if (accuracy >= 0.7) return AppColors.accent;
    return AppColors.accentRed;
  }
}

// ─────────────────────────────────────────────
// DUEL SCORE ROW
// ─────────────────────────────────────────────

class _DuelScoreRow extends StatelessWidget {
  const _DuelScoreRow({required this.result});
  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
        vertical: 8,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _DuelScoreItem(
                label: 'YOU',
                score: result.playerDuelScore ?? 0,
                color: AppColors.accentGreen),
            Text(
              'VS',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 14),
                fontWeight: FontWeight.w800,
                color: AppColors.textMuted,
                letterSpacing: 2,
              ),
            ),
            _DuelScoreItem(
                label: 'AI',
                score: result.aiDuelScore ?? 0,
                color: AppColors.accentBlue),
          ],
        ),
      ),
    ).animate().fade(
          delay: const Duration(milliseconds: 400),
          duration: AppDurations.normal,
        );
  }
}

class _DuelScoreItem extends StatelessWidget {
  const _DuelScoreItem(
      {required this.label, required this.score, required this.color});
  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$score',
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 32),
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 11),
            color: AppColors.textMuted,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// XP EARNED CARD
// ─────────────────────────────────────────────

class _XPEarnedCard extends StatelessWidget {
  const _XPEarnedCard({
    required this.xpEarned,
    required this.wasDoubled,
    required this.levelBefore,
    required this.levelAfter,
    required this.leveledUp,
    required this.controller,
  });

  final int xpEarned;
  final bool wasDoubled;
  final int levelBefore;
  final int levelAfter;
  final bool leveledUp;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.accentGreen.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
              color: AppColors.accentGreen.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentGreen.withValues(alpha: 0.15),
              ),
              child: Center(
                child: Text(wasDoubled ? '⚡' : '✨',
                    style: const TextStyle(fontSize: 20)),
              ),
            ),
            const HSpace(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '+$xpEarned XP',
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 20),
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentGreen,
                        ),
                      ),
                      if (wasDoubled) ...[
                        const HSpace(8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            borderRadius:
                                BorderRadius.circular(AppRadius.full),
                            border: Border.all(
                                color:
                                    AppColors.accent.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            '2x',
                            style: TextStyle(
                              fontFamily: 'Syne',
                              fontSize: Responsive.fontSize(context, 11),
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (leveledUp) ...[
                    const VSpace(4),
                    Text(
                      '🎉 Level Up! $levelBefore → $levelAfter',
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 12),
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fade(
          delay: const Duration(milliseconds: 600),
          duration: AppDurations.normal,
        );
  }
}

// ─────────────────────────────────────────────
// ANSWER BREAKDOWN
// ─────────────────────────────────────────────

class _AnswerBreakdown extends StatelessWidget {
  const _AnswerBreakdown({required this.result});
  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BREAKDOWN',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 10),
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 2,
              ),
            ),
            const VSpace(12),
            Row(
              children: [
                _BreakdownItem(
                  label: 'Correct',
                  value: '${result.correctCount}',
                  color: AppColors.accentGreen,
                  icon: Icons.check_circle_rounded,
                ),
                const HSpace(12),
                _BreakdownItem(
                  label: 'Wrong',
                  value: '${result.wrongCount}',
                  color: AppColors.accentRed,
                  icon: Icons.cancel_rounded,
                ),
                const HSpace(12),
                _BreakdownItem(
                  label: 'Accuracy',
                  value: result.accuracyString,
                  color: AppColors.accentBlue,
                  icon: Icons.analytics_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fade(
          delay: const Duration(milliseconds: 700),
          duration: AppDurations.normal,
        );
  }
}

class _BreakdownItem extends StatelessWidget {
  const _BreakdownItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const VSpace(4),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 18),
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const VSpace(2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 10),
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// DID YOU KNOW CARD  ← NEW
// Shows after every game — picks a country
// from the round (preferring wrong answers)
// and displays its flag + a fun fact
// ─────────────────────────────────────────────

class _DidYouKnowCard extends StatelessWidget {
  const _DidYouKnowCard({
    required this.countryCode,
    required this.countryName,
    required this.fact,
    required this.questions,
  });

  final String countryCode;
  final String countryName;
  final FlagFact fact;
  final List<Question> questions;

  @override
  Widget build(BuildContext context) {
    // Find the country object from questions
    final country = questions
        .map((q) => q.correctCountry)
        .firstWhere(
          (c) => c.code == countryCode,
          orElse: () => questions.first.correctCountry,
        );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColors.accentBlue.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(
                        color: AppColors.accentBlue.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '🌍',
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 12),
                          ),
                        ),
                        const HSpace(4),
                        Text(
                          'Did You Know?',
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const VSpace(12),

            // Flag + country info row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Small flag
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    child: Image.asset(
                      country.flagAsset,
                      width: Responsive.adaptive(
                        context,
                        normal: 72.0,
                        tablet: 90.0,
                      ),
                      height: Responsive.adaptive(
                        context,
                        normal: 48.0,
                        tablet: 60.0,
                      ),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 72, height: 48,
                        color: AppColors.surface2,
                        child: const Center(
                          child: Text('🏳️',
                              style: TextStyle(fontSize: 24)),
                        ),
                      ),
                    ),
                  ),

                  const HSpace(14),

                  // Country name + capital
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          countryName,
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 15),
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const VSpace(3),
                        Row(
                          children: [
                            Text(
                              '🏛️ ',
                              style: TextStyle(
                                fontSize: Responsive.fontSize(context, 12),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                fact.capital,
                                style: TextStyle(
                                  fontFamily: 'Syne',
                                  fontSize: Responsive.fontSize(context, 12),
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const VSpace(2),
                        Row(
                          children: [
                            Text(
                              '${country.continent.emoji} ',
                              style: TextStyle(
                                fontSize: Responsive.fontSize(context, 12),
                              ),
                            ),
                            Text(
                              country.continent.label,
                              style: TextStyle(
                                fontFamily: 'Syne',
                                fontSize: Responsive.fontSize(context, 12),
                                color: country.continent.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const VSpace(12),

            // Divider
            const Divider(height: 1, color: AppColors.border),

            // Fun fact
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 14),
                    ),
                  ),
                  const HSpace(8),
                  Expanded(
                    child: Text(
                      fact.funFact,
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 12),
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fade(
          delay: const Duration(milliseconds: 750),
          duration: AppDurations.slow,
        )
        .slideY(
          begin: 0.1,
          end: 0,
          delay: const Duration(milliseconds: 750),
          duration: AppDurations.slow,
          curve: Curves.easeOut,
        );
  }
}

// ─────────────────────────────────────────────
// ACTION BUTTONS
// ─────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.onPlayAgain,
    required this.onGoHome,
    required this.onShare,
  });

  final VoidCallback onPlayAgain;
  final VoidCallback onGoHome;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: Responsive.buttonHeight(context),
            child: ElevatedButton(
              onPressed: onPlayAgain,
              child: Text(
                AppStrings.playAgain,
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 16),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const VSpace(10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: Responsive.buttonHeight(context),
                  child: OutlinedButton(
                    onPressed: onGoHome,
                    child: Text(
                      AppStrings.goHome,
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const HSpace(10),
              SizedBox(
                height: Responsive.buttonHeight(context),
                width: Responsive.buttonHeight(context),
                child: OutlinedButton(
                  onPressed: onShare,
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  child: Icon(
                    Icons.share_rounded,
                    size: Responsive.iconSize(context, base: 20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fade(
          delay: const Duration(milliseconds: 900),
          duration: AppDurations.normal,
        );
  }
}

// ─────────────────────────────────────────────
// EXTENSION
// ─────────────────────────────────────────────

extension on GameMode {
  bool get isDailyChallenge => this == GameMode.dailyChallenge;
}