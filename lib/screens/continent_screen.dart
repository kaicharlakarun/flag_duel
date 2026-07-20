// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../core/ad_manager.dart';
import '../providers/player_provider.dart';
import 'classic_quiz_screen.dart';

// ─────────────────────────────────────────────
// CONTINENT SCREEN
// Features:
//  - 6 continent cards in responsive grid
//  - Lock/unlock system based on XP
//  - Star ratings per continent
//  - Rewarded ad to unlock locked continents
//  - Tapping unlocked continent → ClassicQuizScreen
// ─────────────────────────────────────────────

class ContinentScreen extends StatelessWidget {
  const ContinentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Responsive.centerContent(
          context: context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              _ContinentTopBar(),

              VSpace(Responsive.spacing(context, 8)),

              // Subtitle
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.pagePadding(context).left,
                ),
                child: Text(
                  'Conquer every continent — earn stars to prove mastery.',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 13),
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ),

              VSpace(Responsive.spacing(context, 20)),

              // Continent grid
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.pagePadding(context).left,
                  ),
                  child: Consumer<PlayerProvider>(
                    builder: (context, player, _) {
                      final columns =
                          Responsive.continentGridColumns(context);

                      return GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio:
                              Responsive.isTablet(context) ? 1.1 : 0.95,
                        ),
                        itemCount: Continent.values.length,
                        itemBuilder: (context, index) {
                          final continent = Continent.values[index];
                          final isUnlocked =
                              player.isContinentUnlocked(continent);
                          final stars =
                              player.getContinentStars(continent);

                          return _ContinentCard(
                            continent: continent,
                            isUnlocked: isUnlocked,
                            stars: stars,
                            playerXP: player.xp,
                            delay: index * 60,
                            onTap: () => _onContinentTap(
                              context,
                              continent,
                              isUnlocked,
                              player,
                            ),
                          );
                        },
                      );
                    },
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
  }

  Future<void> _onContinentTap(
    BuildContext context,
    Continent continent,
    bool isUnlocked,
    PlayerProvider player,
  ) async {
    if (isUnlocked) {
      // Navigate to quiz with preselected continent
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => ClassicQuizScreen(
            preselectedContinent: continent,
            preselectedDifficulty: player.selectedDifficulty,
          ),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
          transitionDuration: AppDurations.pageTransition,
        ),
      );
      return;
    }

    // Locked — offer rewarded ad unlock
    await _showUnlockDialog(context, continent, player);
  }

  Future<void> _showUnlockDialog(
    BuildContext context,
    Continent continent,
    PlayerProvider player,
  ) async {
    final confirmed = await RewardedAdDialog.show(
      context,
      title: AppStrings.rewardedUnlockTitle,
      body: '${continent.emoji} Unlock ${continent.label} '
          'by watching a short ad',
      rewardLabel: 'Unlock ${continent.label}',
    );

    if (!confirmed || !context.mounted) return;

    await AdManager.instance.showRewarded(
      onRewarded: () async {
        await player.unlockContinent(continent);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${continent.emoji} ${continent.label} unlocked!',
              style: const TextStyle(
                fontFamily: 'Syne',
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: continent.color,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
        );
      },
      onFailed: () {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ad not available. Try again later.'),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// CONTINENT TOP BAR
// ─────────────────────────────────────────────

class _ContinentTopBar extends StatelessWidget {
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

          const HSpace(12),

          Text(
            'Continent Mode',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 20),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    ).animate().fade(duration: AppDurations.normal);
  }
}

// ─────────────────────────────────────────────
// CONTINENT CARD
// ─────────────────────────────────────────────

class _ContinentCard extends StatefulWidget {
  const _ContinentCard({
    required this.continent,
    required this.isUnlocked,
    required this.stars,
    required this.playerXP,
    required this.delay,
    required this.onTap,
  });

  final Continent continent;
  final bool isUnlocked;
  final int stars;
  final int playerXP;
  final int delay;
  final VoidCallback onTap;

  @override
  State<_ContinentCard> createState() => _ContinentCardState();
}

class _ContinentCardState extends State<_ContinentCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final continent = widget.continent;
    final isUnlocked = widget.isUnlocked;
    final color = continent.color;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        transform: Matrix4.identity()
          ..scale(_pressed ? 0.96 : 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: isUnlocked
              ? color.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isUnlocked
                ? color.withValues(alpha: 0.35)
                : AppColors.border,
            width: isUnlocked ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(
            Responsive.adaptive(context, normal: 14.0, tablet: 18.0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row — emoji + lock icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    continent.emoji,
                    style: TextStyle(
                      fontSize: Responsive.adaptive(
                        context,
                        normal: 28.0,
                        tablet: 36.0,
                      ),
                    ),
                  ),
                  if (!isUnlocked)
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.lock_rounded,
                        color: AppColors.textMuted,
                        size: 14,
                      ),
                    )
                  else if (widget.stars > 0)
                    _StarBadge(stars: widget.stars, color: color),
                ],
              ),

              // Continent name
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    continent.label,
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 15),
                      fontWeight: FontWeight.w700,
                      color: isUnlocked
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),

                  const VSpace(4),

                  // Unlock requirement or star progress
                  if (!isUnlocked)
                    _UnlockRequirement(
                      continent: continent,
                      playerXP: widget.playerXP,
                    )
                  else
                    _StarProgress(
                      stars: widget.stars,
                      color: color,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fade(
          delay: Duration(milliseconds: widget.delay),
          duration: AppDurations.normal,
        )
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1.0, 1.0),
          delay: Duration(milliseconds: widget.delay),
          duration: AppDurations.normal,
          curve: Curves.easeOut,
        );
  }
}

// ─────────────────────────────────────────────
// STAR BADGE — top right of unlocked card
// ─────────────────────────────────────────────

class _StarBadge extends StatelessWidget {
  const _StarBadge({required this.stars, required this.color});

  final int stars;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            color: i < stars ? color : AppColors.textMuted,
            size: 12,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// STAR PROGRESS — bottom of unlocked card
// ─────────────────────────────────────────────

class _StarProgress extends StatelessWidget {
  const _StarProgress({required this.stars, required this.color});

  final int stars;
  final Color color;


  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(
          3,
          (i) => Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Icon(
              i < stars
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              color: i < stars ? color : AppColors.border,
              size: Responsive.adaptive(
                context,
                normal: 14.0,
                tablet: 18.0,
              ),
            ),
          ),
        ),
        const HSpace(4),
        Expanded(
          child: Text(
            stars == 0 ? 'Tap to play' : '$stars/3',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 10),
              color: stars > 0 ? color : AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// UNLOCK REQUIREMENT — bottom of locked card
// ─────────────────────────────────────────────

class _UnlockRequirement extends StatelessWidget {
  const _UnlockRequirement({
    required this.continent,
    required this.playerXP,
  });

  final Continent continent;
  final int playerXP;

  @override
  Widget build(BuildContext context) {
    final required = continent.unlockXP;
    final progress = (playerXP / required).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          playerXP >= required
              ? 'Tap to unlock'
              : '$playerXP / $required XP',
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 10),
            color: AppColors.textMuted,
          ),
        ),
        const VSpace(4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.surface2,
            valueColor: AlwaysStoppedAnimation(
              continent.color.withValues(alpha: 0.5),
            ),
            minHeight: 4,
          ),
        ),
      ],
    );
  }
}