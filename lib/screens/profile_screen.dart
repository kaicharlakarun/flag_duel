import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../providers/player_provider.dart';
import '../services/audio_service.dart';
import '../widgets/xp_bar.dart';
import '../models/achievement_model.dart';

// ─────────────────────────────────────────────
// PROFILE SCREEN
// Features:
//  - Player level + title + XP bar
//  - 6 stat cards (games, wins, accuracy etc.)
//  - Achievement grid — locked/unlocked
//  - Continent stars progress
//  - Settings toggles (sound, vibration)
//  - Difficulty change
//  - Rate app
//  - Reset progress (with confirmation)
// ─────────────────────────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Responsive.centerContent(
          context: context,
          child: Consumer<PlayerProvider>(
            builder: (context, player, _) {
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Top bar
                  SliverToBoxAdapter(
                    child: _ProfileTopBar(),
                  ),

                  // Player identity card
                  SliverToBoxAdapter(
                    child: _PlayerIdentityCard(player: player),
                  ),

                  const SliverToBoxAdapter(child: VSpace(16)),

                  // Stats grid
                  const SliverToBoxAdapter(
                    child: _SectionLabel(label: 'STATS'),
                  ),
                  const SliverToBoxAdapter(child: VSpace(10)),
                  SliverToBoxAdapter(
                    child: _StatsGrid(player: player),
                  ),

                  const SliverToBoxAdapter(child: VSpace(20)),

                  // Continent progress
                  const SliverToBoxAdapter(
                    child: _SectionLabel(label: 'CONTINENTS'),
                  ),
                  const SliverToBoxAdapter(child: VSpace(10)),
                  SliverToBoxAdapter(
                    child: _ContinentProgress(player: player),
                  ),

                  const SliverToBoxAdapter(child: VSpace(20)),

                  // Achievements
                  SliverToBoxAdapter(
                    child: _SectionLabel(
                      label: 'ACHIEVEMENTS',
                      trailing:
                          '${player.unlockedAchievementCount}/'
                          '${player.totalAchievementCount}',
                    ),
                  ),
                  const SliverToBoxAdapter(child: VSpace(10)),
                  SliverToBoxAdapter(
                    child: _AchievementsGrid(player: player),
                  ),

                  const SliverToBoxAdapter(child: VSpace(20)),

                  // Settings
                  const SliverToBoxAdapter(
                    child: _SectionLabel(label: 'SETTINGS'),
                  ),
                  const SliverToBoxAdapter(child: VSpace(10)),
                  SliverToBoxAdapter(
                    child: _SettingsSection(player: player),
                  ),

                  // Bottom padding
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: Responsive.adBannerBottomPadding(context) + 20,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────

class _ProfileTopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
        vertical: Responsive.spacing(context, 12),
      ),
      child: Row(
        children: [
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
            'Profile',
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
// PLAYER IDENTITY CARD
// ─────────────────────────────────────────────

class _PlayerIdentityCard extends StatelessWidget {
  const _PlayerIdentityCard({required this.player});

  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        padding: Responsive.cardPadding(context),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.accent.withValues(alpha: 0.12),
              AppColors.accent.withValues(alpha: 0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Level avatar
                Container(
                  width: Responsive.adaptive(
                    context,
                    normal: 64.0,
                    tablet: 80.0,
                  ),
                  height: Responsive.adaptive(
                    context,
                    normal: 64.0,
                    tablet: 80.0,
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.15),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${player.level}',
                      style: TextStyle(
                        fontFamily: 'Syne',
                        fontSize: Responsive.fontSize(context, 26),
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),

                const HSpace(16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.levelTitle,
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 22),
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const VSpace(2),
                      Text(
                        player.isMaxLevel
                            ? 'Maximum Level Reached!'
                            : '${player.xpInCurrentLevel} / '
                                '${player.xpNeededForNextLevel} XP '
                                'to Level ${player.level + 1}',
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

            const VSpace(16),

            // XP bar
            const PlayerXPBar(showLabel: false),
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
// SECTION LABEL
// ─────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 11),
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 2.5,
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 12),
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// STATS GRID
// ─────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.player});

  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _StatItem(
        label: 'Games Played',
        value: '${player.totalGamesPlayed}',
        icon: '🎮',
        color: AppColors.accent,
      ),
      _StatItem(
        label: 'Correct',
        value: '${player.totalCorrectAnswers}',
        icon: '✅',
        color: AppColors.accentGreen,
      ),
      _StatItem(
        label: 'Accuracy',
        value: player.accuracyString,
        icon: '🎯',
        color: AppColors.accentBlue,
      ),
      _StatItem(
        label: 'Duels Won',
        value: '${player.totalDuelsWon}',
        icon: '⚔️',
        color: AppColors.accentRed,
      ),
      _StatItem(
        label: 'Win Rate',
        value: player.winRateString,
        icon: '🏆',
        color: AppColors.accent,
      ),
      _StatItem(
        label: 'Best Streak',
        value: '${player.bestStreak}🔥',
        icon: '📅',
        color: AppColors.accentGreen,
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Responsive.isTablet(context) ? 3 : 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: Responsive.isTablet(context) ? 1.6 : 1.5,
        ),
        itemCount: stats.length,
        itemBuilder: (_, i) => _StatCard(
          stat: stats[i],
          delay: i * 50,
        ),
      ),
    );
  }
}

class _StatItem {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat, required this.delay});

  final _StatItem stat;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            stat.icon,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 20),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stat.value,
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 20),
                  fontWeight: FontWeight.w800,
                  color: stat.color,
                ),
              ),
              Text(
                stat.label,
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 10),
                  color: AppColors.textMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fade(
          delay: Duration(milliseconds: 150 + delay),
          duration: AppDurations.normal,
        )
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1.0, 1.0),
          delay: Duration(milliseconds: 150 + delay),
          duration: AppDurations.normal,
          curve: Curves.easeOut,
        );
  }
}

// ─────────────────────────────────────────────
// CONTINENT PROGRESS
// ─────────────────────────────────────────────

class _ContinentProgress extends StatelessWidget {
  const _ContinentProgress({required this.player});

  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: Continent.values.asMap().entries.map((entry) {
            final i = entry.key;
            final continent = entry.value;
            final stars = player.getContinentStars(continent);
            final isUnlocked = player.isContinentUnlocked(continent);
            final isLast = i == Continent.values.length - 1;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Text(
                        continent.emoji,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 20),
                        ),
                      ),
                      const HSpace(12),
                      Expanded(
                        child: Text(
                          continent.label,
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 14),
                            fontWeight: FontWeight.w600,
                            color: isUnlocked
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                      if (!isUnlocked)
                        const Icon(
                          Icons.lock_rounded,
                          color: AppColors.textMuted,
                          size: 14,
                        )
                      else
                        Row(
                          children: List.generate(
                            3,
                            (si) => Icon(
                              si < stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: si < stars
                                  ? continent.color
                                  : AppColors.border,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!isLast)
                  const Divider(height: 1, color: AppColors.border),
              ],
            );
          }).toList(),
        ),
      ),
    ).animate().fade(
          delay: const Duration(milliseconds: 300),
          duration: AppDurations.normal,
        );
  }
}

// ─────────────────────────────────────────────
// ACHIEVEMENTS GRID
// ─────────────────────────────────────────────

class _AchievementsGrid extends StatelessWidget {
  const _AchievementsGrid({required this.player});

  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Column(
        children: AchievementCategory.values.map((category) {
          return _AchievementCategorySection(
            category: category,
            player: player,
          );
        }).toList(),
      ),
    );
  }
}

class _AchievementCategorySection extends StatelessWidget {
  const _AchievementCategorySection({
    required this.category,
    required this.player,
  });

  final AchievementCategory category;
  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    final achievements = player.unlockedAchievements
        .where((a) => a.category == category)
        .toList();
    final locked = player.lockedAchievements
        .where((a) => a.category == category)
        .toList();
    final all = [...achievements, ...locked];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 4),
          child: Row(
            children: [
              Text(
                category.emoji,
                style: const TextStyle(fontSize: 14),
              ),
              const HSpace(6),
              Text(
                category.label,
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 13),
                  fontWeight: FontWeight.w700,
                  color: category.color,
                ),
              ),
              const HSpace(6),
              Text(
                '${achievements.length}/${all.length}',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 11),
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),

        // Achievement badges row
        SizedBox(
          height: Responsive.adaptive(
            context,
            normal: 86.0,
            tablet: 100.0,
          ),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: all.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final achievement = all[i];
              final isUnlocked =
                  player.isAchievementUnlocked(achievement.id);
              return _AchievementBadge(
                achievement: achievement,
                isUnlocked: isUnlocked,
              );
            },
          ),
        ),

        const VSpace(16),
      ],
    );
  }
}

class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({
    required this.achievement,
    required this.isUnlocked,
  });

  final achievement;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final color = isUnlocked
        ? achievement.category.color
        : AppColors.textMuted;

    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        width: Responsive.adaptive(context, normal: 72.0, tablet: 88.0),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isUnlocked
              ? color.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isUnlocked
                ? color.withValues(alpha: 0.35)
                : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ColorFiltered(
              colorFilter: isUnlocked
                  ? const ColorFilter.mode(
                      Colors.transparent,
                      BlendMode.multiply,
                    )
                  : const ColorFilter.matrix([
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0,      0,      0,      1, 0,
                    ]),
              child: Text(
                achievement.emoji,
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 24),
                ),
              ),
            ),
            const VSpace(4),
            Text(
              achievement.title,
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 9),
                fontWeight: FontWeight.w600,
                color: isUnlocked ? color : AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AchievementDetailSheet(
        achievement: achievement,
        isUnlocked: isUnlocked,
      ),
    );
  }
}

class _AchievementDetailSheet extends StatelessWidget {
  const _AchievementDetailSheet({
    required this.achievement,
    required this.isUnlocked,
  });

  final achievement;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final color = isUnlocked
        ? achievement.category.color as Color
        : AppColors.textMuted;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const VSpace(20),

          // Emoji
          Text(
            achievement.emoji,
            style: const TextStyle(fontSize: 52),
          ),
          const VSpace(12),

          // Title
          Text(
            achievement.title,
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 20),
              fontWeight: FontWeight.w800,
              color: isUnlocked ? color : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const VSpace(8),

          // Description
          Text(
            achievement.description,
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 14),
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const VSpace(16),

          // XP reward
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: AppColors.accentGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: AppColors.accentGreen.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              isUnlocked
                  ? '✨ +${achievement.xpReward} XP earned'
                  : '🔒 +${achievement.xpReward} XP on unlock',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 13),
                fontWeight: FontWeight.w600,
                color: AppColors.accentGreen,
              ),
            ),
          ),

          const VSpace(20),

          // Close button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 14),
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
// SETTINGS SECTION
// ─────────────────────────────────────────────

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.player});

  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            // Sound toggle
            _SettingsTile(
              icon: Icons.volume_up_rounded,
              label: 'Sound Effects',
              trailing: Switch(
                value: player.soundEnabled,
                onChanged: (v) {
  player.setSoundEnabled(v);
  AudioService.instance.updateSoundSetting(v); // ADD THIS
},
                activeColor: AppColors.accent,
              ),
            ),

            const Divider(height: 1, color: AppColors.border),

            // Vibration toggle
            _SettingsTile(
              icon: Icons.vibration_rounded,
              label: 'Vibration',
              trailing: Switch(
                value: player.vibrationEnabled,
                onChanged: (v) => player.setVibrationEnabled(v),
                activeColor: AppColors.accent,
              ),
            ),

            const Divider(height: 1, color: AppColors.border),

            // Difficulty
            _SettingsTile(
              icon: Icons.tune_rounded,
              label: 'Difficulty',
              trailing: _DifficultySelector(player: player),
            ),

            const Divider(height: 1, color: AppColors.border),

            // Rate app
            _SettingsTile(
              icon: Icons.star_rounded,
              label: 'Rate Flag Duel',
              iconColor: AppColors.accent,
              onTap: () async {
                final review = InAppReview.instance;
                if (await review.isAvailable()) {
                  await review.requestReview();
                } else {
                  await review.openStoreListing(
                    appStoreId: 'your_app_store_id',
                  );
                }
              },
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textMuted,
                size: 14,
              ),
            ),

            const Divider(height: 1, color: AppColors.border),

            // Reset progress
            _SettingsTile(
              icon: Icons.refresh_rounded,
              label: 'Reset Progress',
              iconColor: AppColors.accentRed,
              labelColor: AppColors.accentRed,
              onTap: () => _showResetConfirmation(context, player),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textMuted,
                size: 14,
              ),
            ),
          ],
        ),
      ),
    ).animate().fade(
          delay: const Duration(milliseconds: 400),
          duration: AppDurations.normal,
        );
  }

  void _showResetConfirmation(
      BuildContext context, PlayerProvider player) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          'Reset Progress?',
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 18),
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'This will delete all your XP, levels, achievements '
          'and streak. This cannot be undone.',
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 13),
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Syne',
                color: AppColors.textMuted,
                fontSize: Responsive.fontSize(context, 14),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await player.resetProgress();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Progress reset successfully.'),
                ),
              );
            },
            child: Text(
              'Reset',
              style: TextStyle(
                fontFamily: 'Syne',
                color: AppColors.accentRed,
                fontWeight: FontWeight.w700,
                fontSize: Responsive.fontSize(context, 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.trailing,
    this.iconColor,
    this.labelColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget trailing;
  final Color? iconColor;
  final Color? labelColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              color: iconColor ?? AppColors.textSecondary,
              size: Responsive.iconSize(context, base: 20),
            ),
            const HSpace(12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 14),
                  fontWeight: FontWeight.w600,
                  color: labelColor ?? AppColors.textPrimary,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  const _DifficultySelector({required this.player});

  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<Difficulty>(
      value: player.selectedDifficulty,
      dropdownColor: AppColors.surface2,
      underline: const SizedBox.shrink(),
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.textMuted,
        size: 18,
      ),
      style: TextStyle(
        fontFamily: 'Syne',
        fontSize: Responsive.fontSize(context, 13),
        fontWeight: FontWeight.w600,
        color: player.selectedDifficulty.color,
      ),
      items: Difficulty.values
          .map(
            (d) => DropdownMenuItem(
              value: d,
              child: Text(
                d.label,
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 13),
                  fontWeight: FontWeight.w600,
                  color: d.color,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (d) {
        if (d != null) player.setDifficulty(d);
      },
    );
  }
}