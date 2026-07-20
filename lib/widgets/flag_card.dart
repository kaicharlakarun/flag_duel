import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../models/country_model.dart';

// ─────────────────────────────────────────────
// FLAG CARD
// Reusable flag display widget.
// Used in: DuelScreen, ClassicQuizScreen,
//          DailyChallengeScreen
// Features:
//  - Responsive sizing via Responsive.flagSize()
//  - Smooth loading placeholder
//  - Error fallback (flag emoji)
//  - Optional country name label below
//  - Entrance animation on every new flag
//  - Rounded corners + subtle shadow
// ─────────────────────────────────────────────

class FlagCard extends StatelessWidget {
  const FlagCard({
    super.key,
    required this.country,
    this.showLabel = false,
    this.animate = true,
    this.size,
  });

  /// Country whose flag to display
  final Country country;

  /// Whether to show country name below flag
  final bool showLabel;

  /// Whether to animate entrance
  final bool animate;

  /// Custom size — uses Responsive.flagSize() if null
  final Size? size;

  @override
  Widget build(BuildContext context) {
    final flagSize = size ?? Responsive.flagSize(context);

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Flag container
        _FlagContainer(
          country: country,
          width: flagSize.width,
          height: flagSize.height,
        ),

        // Optional country label
        if (showLabel) ...[
          const VSpace(10),
          Text(
            country.name,
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 15),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    if (animate) {
      content = content
          .animate(key: ValueKey(country.code))
          .fade(duration: AppDurations.normal)
          .scale(
            begin: const Offset(0.92, 0.92),
            end: const Offset(1.0, 1.0),
            duration: AppDurations.normal,
            curve: Curves.easeOut,
          );
    }

    return content;
  }
}

// ─────────────────────────────────────────────
// FLAG CONTAINER
// Handles image loading, error and placeholder
// ─────────────────────────────────────────────

class _FlagContainer extends StatelessWidget {
  const _FlagContainer({
    required this.country,
    required this.width,
    required this.height,
  });

  final Country country;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md - 1),
        child: Image.asset(
          country.flagAsset,
          width: width,
          height: height,
          fit: BoxFit.cover,
          // Loading placeholder
          frameBuilder: (_, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) {
              return child;
            }
            return _FlagPlaceholder(width: width, height: height);
          },
          // Error fallback
          errorBuilder: (_, __, ___) => _FlagErrorFallback(
            country: country,
            width: width,
            height: height,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// FLAG PLACEHOLDER
// Shown while flag image loads
// ─────────────────────────────────────────────

class _FlagPlaceholder extends StatefulWidget {
  const _FlagPlaceholder({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  State<_FlagPlaceholder> createState() => _FlagPlaceholderState();
}

class _FlagPlaceholderState extends State<_FlagPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (_, __) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.0 + _shimmerController.value * 2, 0),
              end: Alignment(1.0 + _shimmerController.value * 2, 0),
              colors: const [
                AppColors.surface,
                AppColors.surface2,
                AppColors.surface3,
                AppColors.surface2,
                AppColors.surface,
              ],
              stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// FLAG ERROR FALLBACK
// Shown when flag asset fails to load
// ─────────────────────────────────────────────

class _FlagErrorFallback extends StatelessWidget {
  const _FlagErrorFallback({
    required this.country,
    required this.width,
    required this.height,
  });

  final Country country;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.surface2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '🏳️',
            style: TextStyle(fontSize: 36),
          ),
          const SizedBox(height: 8),
          Text(
            country.code.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Syne',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SMALL FLAG WIDGET
// Compact flag for use in answer buttons,
// leaderboards, result breakdowns etc.
// ─────────────────────────────────────────────

class SmallFlag extends StatelessWidget {
  const SmallFlag({
    super.key,
    required this.countryCode,
    this.size = 24,
  });

  final String countryCode;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Image.asset(
        'assets/flags/${countryCode.toLowerCase()}.webp',
        width: size * 1.5,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size * 1.5,
          height: size,
          color: AppColors.surface2,
          child: const Center(
            child: Text('🏳️', style: TextStyle(fontSize: 10)),
          ),
        ),
      ),
    );
  }
}