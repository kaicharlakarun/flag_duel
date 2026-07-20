import 'package:flag_duel/services/notification_permission_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../providers/player_provider.dart';
import '../providers/game_provider.dart';
import '../services/daily_challenge_service.dart';
import '../services/notification_service.dart';
import '../widgets/xp_bar.dart';
import 'classic_quiz_screen.dart';
import 'duel_screen.dart';
import 'daily_challenge_screen.dart';
import 'continent_screen.dart';
import 'profile_screen.dart';

// ─────────────────────────────────────────────
// HOME SCREEN
// Main game hub. Shows:
//  - Player level + XP bar
//  - Daily challenge with countdown
//  - 4 game mode buttons
//  - Quick stats row
//  - Settings + Profile navigation
// ─────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initProviders();
    DailyChallengeService.instance.startCountdown();
  }

  Future<void> _initProviders() async {
    await NotificationPermissionDialog.showIfNeeded(context);
    if (!mounted) return;
    final playerProvider = context.read<PlayerProvider>();
    if (!playerProvider.isLoaded) {
      await playerProvider.load();
    }
    if (!mounted) return;
    context.read<GameProvider>().resetGame();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh daily challenge state when app comes back to foreground
      setState(() {});
      DailyChallengeService.instance.startCountdown();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DailyChallengeService.instance.stopCountdown();
    super.dispose();
  }

  void _navigateTo(Widget screen) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: AppDurations.pageTransition,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background gradient
          _HomeBackground(),

          // Main scrollable content
          SafeArea(
            bottom: false,
            child: Responsive.centerContent(
              context: context,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Top bar — level + settings
                  SliverToBoxAdapter(
                    child: _TopBar(
                      onProfileTap: () =>
                          _navigateTo(const ProfileScreen()),
                    ),
                  ),

                  // XP bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            Responsive.pagePadding(context).left,
                      ),
                      child: const PlayerXPBar(),
                    ),
                  ),

                  const SliverToBoxAdapter(child: VSpace(20)),

                  // Daily challenge card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            Responsive.pagePadding(context).left,
                      ),
                      child: _DailyChallengeCard(
                        onTap: () => _navigateTo(
                          const DailyChallengeScreen(),
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: VSpace(20)),

                  // Section label
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            Responsive.pagePadding(context).left,
                      ),
                      child: Text(
                        'GAME MODES',
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 11),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 2.5,
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: VSpace(12)),

                  // Game mode buttons
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          Responsive.pagePadding(context).left,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _GameModeButton(
                          emoji: '⚔️',
                          title: 'Quick Duel',
                          subtitle: 'Race the AI in 60 seconds',
                          accentColor: AppColors.accentRed,
                          delay: 0,
                          onTap: () => _navigateTo(const DuelScreen()),
                        ),
                        const VSpace(10),
                        _GameModeButton(
                          emoji: '🌍',
                          title: 'Classic Quiz',
                          subtitle: '20 flags — pick your continent',
                          accentColor: AppColors.accent,
                          delay: 60,
                          onTap: () =>
                              _navigateTo(const ClassicQuizScreen()),
                        ),
                        const VSpace(10),
                        _GameModeButton(
                          emoji: '🗺️',
                          title: 'Continent Mode',
                          subtitle: 'Conquer Africa, Asia, Europe...',
                          accentColor: AppColors.accentBlue,
                          delay: 120,
                          onTap: () =>
                              _navigateTo(const ContinentScreen()),
                        ),
                        const VSpace(10),
                      ]),
                    ),
                  ),

                  // Quick stats
                  const SliverToBoxAdapter(child: VSpace(8)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            Responsive.pagePadding(context).left,
                      ),
                      child: const _QuickStatsRow(),
                    ),
                  ),

                  // Bottom padding for ad banner
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: Responsive.adBannerBottomPadding(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HOME BACKGROUND
// ─────────────────────────────────────────────

class _HomeBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -80,
      right: -60,
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.accent.withValues(alpha: 0.07),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onProfileTap});

  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: Responsive.pagePadding(context).left,
        right: Responsive.pagePadding(context).right,
        top: Responsive.spacing(context, 16),
        bottom: Responsive.spacing(context, 8),
      ),
      child: Row(
        children: [
          // App name
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FLAG DUEL',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 20),
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 1,
                ),
              ),
              Consumer<PlayerProvider>(
                builder: (_, player, __) => Text(
                  player.isLoaded
                      ? '${player.levelTitle} · Level ${player.level}'
                      : 'Loading...',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 12),
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          // Profile button
          GestureDetector(
            onTap: onProfileTap,
            child: Consumer<PlayerProvider>(
              builder: (_, player, __) => Container(
                width: Responsive.adaptive(
                  context,
                  normal: 42.0,
                  tablet: 50.0,
                ),
                height: Responsive.adaptive(
                  context,
                  normal: 42.0,
                  tablet: 50.0,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  border: Border.all(
                    color: AppColors.border,
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${player.level}',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 15),
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fade(duration: AppDurations.normal);
  }
}

// ─────────────────────────────────────────────
// DAILY CHALLENGE CARD
// ─────────────────────────────────────────────

class _DailyChallengeCard extends StatelessWidget {
  const _DailyChallengeCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCompleted = DailyChallengeService.instance.isCompletedToday;
    final score = DailyChallengeService.instance.todayScore;
    final streak = DailyChallengeService.instance.currentStreak;

    return GestureDetector(
      onTap: isCompleted ? null : onTap,
      child: AnimatedContainer(
        duration: AppDurations.normal,
        padding: Responsive.cardPadding(context),
        decoration: BoxDecoration(
          gradient: isCompleted
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.accentGreen.withValues(alpha: 0.12),
                    AppColors.accentGreen.withValues(alpha: 0.04),
                  ],
                ),
          color: isCompleted ? AppColors.surface : null,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isCompleted
                ? AppColors.border
                : AppColors.accentGreen.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: Responsive.adaptive(context, normal: 48.0, tablet: 56.0),
              height: Responsive.adaptive(context, normal: 48.0, tablet: 56.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isCompleted
                        ? AppColors.textMuted
                        : AppColors.accentGreen)
                    .withValues(alpha: 0.15),
              ),
              child: Center(
                child: Text(
                  isCompleted ? '✅' : '📅',
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 22),
                  ),
                ),
              ),
            ),

            const HSpace(14),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCompleted
                        ? 'Today\'s Challenge Done!'
                        : 'Daily Challenge',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 15),
                      fontWeight: FontWeight.w700,
                      color: isCompleted
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const VSpace(3),
                  isCompleted
                      ? Text(
                          score != null
                              ? 'Score: $score/10 · Streak: $streak 🔥'
                              : 'Come back tomorrow!',
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 12),
                            color: AppColors.textMuted,
                          ),
                        )
                      : StreamBuilder<Duration>(
                          stream: DailyChallengeService
                              .instance.countdownStream,
                          builder: (_, snap) {
                            final d = snap.data ?? Duration.zero;
                            return Text(
                              streak > 0
                                  ? '$streak day streak 🔥'
                                  : 'New today · Resets in '
                                      '${DailyChallengeService.formatCountdownHuman(d)}',
                              style: TextStyle(
                                fontFamily: 'Syne',
                                fontSize: Responsive.fontSize(context, 12),
                                color: AppColors.accentGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),

            // Arrow
            if (!isCompleted)
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.accentGreen,
                size: Responsive.iconSize(context, base: 16),
              ),
          ],
        ),
      ),
    )
        .animate()
        .fade(
          delay: const Duration(milliseconds: 100),
          duration: AppDurations.normal,
        )
        .slideY(
          begin: 0.1,
          end: 0,
          delay: const Duration(milliseconds: 100),
          duration: AppDurations.normal,
          curve: Curves.easeOut,
        );
  }
}

// ─────────────────────────────────────────────
// GAME MODE BUTTON
// ─────────────────────────────────────────────

class _GameModeButton extends StatefulWidget {
  const _GameModeButton({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.delay,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color accentColor;
  final int delay;
  final VoidCallback onTap;

  @override
  State<_GameModeButton> createState() => _GameModeButtonState();
}

class _GameModeButtonState extends State<_GameModeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final buttonHeight = Responsive.modeButtonHeight(context);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        height: buttonHeight,
        transform: Matrix4.identity()
          ..scale(_pressed ? 0.97 : 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: _pressed
              ? AppColors.surface2
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: _pressed
                ? widget.accentColor.withValues(alpha: 0.4)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.pagePadding(context).left,
          ),
          child: Row(
            children: [
              // Emoji icon
              Container(
                width: Responsive.adaptive(
                  context,
                  small: 40.0,
                  normal: 46.0,
                  tablet: 54.0,
                ),
                height: Responsive.adaptive(
                  context,
                  small: 40.0,
                  normal: 46.0,
                  tablet: 54.0,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.accentColor.withValues(alpha: 0.1),
                ),
                child: Center(
                  child: Text(
                    widget.emoji,
                    style: TextStyle(
                      fontSize: Responsive.adaptive(
                        context,
                        small: 18.0,
                        normal: 22.0,
                        tablet: 26.0,
                      ),
                    ),
                  ),
                ),
              ),

              const HSpace(14),

              // Title + subtitle
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 16),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const VSpace(2),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 12),
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              // Accent arrow
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.accentColor.withValues(alpha: 0.1),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: widget.accentColor,
                  size: Responsive.iconSize(context, base: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fade(
          delay: Duration(milliseconds: 200 + widget.delay),
          duration: AppDurations.normal,
        )
        .slideX(
          begin: 0.15,
          end: 0,
          delay: Duration(milliseconds: 200 + widget.delay),
          duration: AppDurations.normal,
          curve: Curves.easeOut,
        );
  }
}

// ─────────────────────────────────────────────
// QUICK STATS ROW
// ─────────────────────────────────────────────

class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow();

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (_, player, __) {
        if (!player.isLoaded) return const SizedBox.shrink();

        return Row(
          children: [
            _StatChip(
              label: 'Games',
              value: '${player.totalGamesPlayed}',
              color: AppColors.accent,
            ),
            const HSpace(8),
            _StatChip(
              label: 'Streak',
              value: '${player.currentStreak}🔥',
              color: AppColors.accentGreen,
            ),
            const HSpace(8),
            _StatChip(
              label: 'Win Rate',
              value: player.winRateString,
              color: AppColors.accentBlue,
            ),
          ],
        ).animate().fade(
              delay: const Duration(milliseconds: 400),
              duration: AppDurations.normal,
            );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 16),
                fontWeight: FontWeight.w700,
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
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}