import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../providers/player_provider.dart';

// ─────────────────────────────────────────────
// PLAYER XP BAR
// Animated XP progress bar.
// Used in: HomeScreen (top), ProfileScreen
// Features:
//  - Animated fill on XP change
//  - Level number on left, next level on right
//  - Max level state handling
//  - Responsive height
// ─────────────────────────────────────────────

class PlayerXPBar extends StatefulWidget {
  const PlayerXPBar({
    super.key,
    this.showLabel = true,
  });

  /// Whether to show "Level X" label above bar
  final bool showLabel;

  @override
  State<PlayerXPBar> createState() => _PlayerXPBarState();
}

class _PlayerXPBarState extends State<PlayerXPBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fillController;
  late Animation<double> _fillAnimation;
  double _previousFraction = 0.0;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fillAnimation = Tween<double>(begin: 0.0, end: 0.0)
        .animate(CurvedAnimation(
      parent: _fillController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _fillController.dispose();
    super.dispose();
  }

  void _animateTo(double targetFraction) {
    _fillAnimation = Tween<double>(
      begin: _previousFraction,
      end: targetFraction,
    ).animate(CurvedAnimation(
      parent: _fillController,
      curve: Curves.easeOutCubic,
    ));
    _previousFraction = targetFraction;
    _fillController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, player, _) {
        if (!player.isLoaded) {
          return _XPBarSkeleton();
        }

        final fraction = player.levelProgressFraction;

        // Trigger animation when fraction changes
        if (fraction != _previousFraction) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _animateTo(fraction),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Label row
            if (widget.showLabel) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Level + title
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Level ${player.level}',
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 13),
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                        TextSpan(
                          text: '  ${player.levelTitle}',
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 12),
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // XP text
                  Text(
                    player.isMaxLevel
                        ? 'MAX'
                        : '${player.xpInCurrentLevel}'
                            '/${player.xpNeededForNextLevel} XP',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 11),
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const VSpace(6),
            ],

            // Progress bar
            AnimatedBuilder(
              animation: _fillController,
              builder: (_, __) {
                final displayFraction = _fillController.isAnimating
                    ? _fillAnimation.value
                    : fraction;

                return _XPProgressBar(
                  fraction: displayFraction,
                  isMaxLevel: player.isMaxLevel,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// XP PROGRESS BAR
// The actual bar with gradient fill
// ─────────────────────────────────────────────

class _XPProgressBar extends StatelessWidget {
  const _XPProgressBar({
    required this.fraction,
    required this.isMaxLevel,
  });

  final double fraction;
  final bool isMaxLevel;

  @override
  Widget build(BuildContext context) {
    final barHeight = Responsive.xpBarHeight(context);

    return Stack(
      children: [
        // Background track
        Container(
          height: barHeight,
          decoration: BoxDecoration(
            color: AppColors.xpBarBg,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),

        // Filled portion
        FractionallySizedBox(
          widthFactor: isMaxLevel ? 1.0 : fraction.clamp(0.0, 1.0),
          child: Container(
            height: barHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isMaxLevel
                    ? [
                        AppColors.accent,
                        AppColors.accent,
                      ]
                    : [
                        AppColors.accent.withValues(alpha: 0.8),
                        AppColors.accent,
                      ],
              ),
              borderRadius: BorderRadius.circular(AppRadius.full),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.4),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),

        // Shimmer effect on fill
        if (!isMaxLevel && fraction > 0.05)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: FractionallySizedBox(
                widthFactor: fraction.clamp(0.0, 1.0),
                alignment: Alignment.centerLeft,
                child: _XPBarShimmer(height: barHeight),
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// XP BAR SHIMMER
// Moving highlight on filled portion
// ─────────────────────────────────────────────

class _XPBarShimmer extends StatefulWidget {
  const _XPBarShimmer({required this.height});

  final double height;

  @override
  State<_XPBarShimmer> createState() => _XPBarShimmerState();
}

class _XPBarShimmerState extends State<_XPBarShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.full),
            gradient: LinearGradient(
              begin: Alignment(_controller.value * 3 - 1.5, 0),
              end: Alignment(_controller.value * 3 - 0.5, 0),
              colors: [
                Colors.transparent,
                Colors.white.withValues(alpha: 0.15),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// XP BAR SKELETON
// Loading state while player data loads
// ─────────────────────────────────────────────

class _XPBarSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 80,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            Container(
              width: 50,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ],
        ),
        const VSpace(6),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
      ],
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(
          duration: const Duration(milliseconds: 1200),
          color: AppColors.surface3,
        );
  }
}

// ─────────────────────────────────────────────
// MINI XP BAR
// Compact version for tight spaces
// No labels — just the bar
// ─────────────────────────────────────────────

class MiniXPBar extends StatelessWidget {
  const MiniXPBar({
    super.key,
    required this.fraction,
    this.height = 4,
    this.color = AppColors.accent,
  });

  final double fraction;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: LinearProgressIndicator(
        value: fraction.clamp(0.0, 1.0),
        backgroundColor: AppColors.xpBarBg,
        valueColor: AlwaysStoppedAnimation(color),
        minHeight: height,
      ),
    );
  }
}