import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import 'notification_service.dart';

// ─────────────────────────────────────────────
// NOTIFICATION PERMISSION DIALOG
// Shown on home screen first launch
// ─────────────────────────────────────────────

class NotificationPermissionDialog extends StatelessWidget {
  const NotificationPermissionDialog({
    super.key,
    required this.onAllow,
    required this.onSkip,
  });

  final VoidCallback onAllow;
  final VoidCallback onSkip;

  static Future<void> showIfNeeded(BuildContext context) async {
    final service = NotificationService.instance;
    final wasAsked = await service.wasPermissionAsked();
    if (wasAsked) return;
    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      isScrollControlled: true,
      builder: (_) => NotificationPermissionDialog(
        onAllow: () async {
          Navigator.pop(context);
          final granted = await service.requestPermission();
          if (granted) {
            await service.scheduleAllNotifications(
              dailyChallengeCompletedToday: false,
              currentStreak: 0,
            );
          }
        },
        onSkip: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: EdgeInsets.fromLTRB(
        24, 24, 24,
        24 + Responsive.safeAreaBottom(context),
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
        
            const VSpace(20),
        
            // Icon
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.1),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: const Center(
                child: Text('🔔', style: TextStyle(fontSize: 32)),
              ),
            ),
        
            const VSpace(16),
        
            Text(
              'Stay in the Game',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 22),
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
        
            const VSpace(10),
        
            Text(
              'Get notified when your daily challenge is ready '
              'and protect your streak. We\'ll never spam you — '
              'max 2 notifications per day.',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: Responsive.fontSize(context, 13),
                color: AppColors.textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
        
            const VSpace(12),
        
            // Benefits list
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  _NotifBenefit(emoji: '🏳️', text: 'Daily challenge ready at 9 AM'),
                  VSpace(8),
                  _NotifBenefit(emoji: '🔥', text: 'Streak reminder at 8 PM'),
                  VSpace(8),
                  _NotifBenefit(emoji: '⚔️', text: 'AI duel challenge twice a week'),
                ],
              ),
            ),
        
            const VSpace(20),
        
            // Allow button
            SizedBox(
              width: double.infinity,
              height: Responsive.buttonHeight(context),
              child: ElevatedButton(
                onPressed: onAllow,
                child: Text(
                  'Turn On Notifications',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        
            const VSpace(8),
        
            TextButton(
              onPressed: onSkip,
              child: Text(
                'Maybe later',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 13),
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifBenefit extends StatelessWidget {
  const _NotifBenefit({required this.emoji, required this.text});

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const HSpace(10),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: Responsive.fontSize(context, 13),
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}