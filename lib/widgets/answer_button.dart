import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../data/flag_facts.dart';
import '../models/country_model.dart';
import '../models/question_model.dart';

// ─────────────────────────────────────────────
// ANSWER BUTTON
// Reusable quiz answer option button.
// States:
//  - idle     → dark surface, tappable
//  - correct  → green highlight + checkmark
//  - wrong    → red highlight + cross
//  - dimmed   → greyed out, not tappable
//
// NEW: Wrong answer shows country info card
//      with capital + fun flag fact
// ─────────────────────────────────────────────

class AnswerButton extends StatefulWidget {
  const AnswerButton({
    super.key,
    required this.country,
    required this.state,
    this.onTap,
    this.isCorrectAnswer = false,
    this.showLearnCard = true,
  });

  final Country country;
  final AnswerButtonState state;
  final VoidCallback? onTap;

  /// Whether this button holds the correct answer
  /// Used to show learn card on the CORRECT button
  /// when user gets it wrong
  final bool isCorrectAnswer;

  /// Whether to show the learn card on wrong answer
  /// Disable in duel mode to keep pace fast
  final bool showLearnCard;

  @override
  State<AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<AnswerButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: AppDurations.fast,
      lowerBound: 0.96,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = true);
    _pressController.reverse();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
    _pressController.forward();
    widget.onTap?.call();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _pressController.forward();
  }

  // ── State-driven styling ─────────────────────

  Color get _backgroundColor {
    switch (widget.state) {
      case AnswerButtonState.idle:
        return _isPressed ? AppColors.surface2 : AppColors.surface;
      case AnswerButtonState.correct:
        return AppColors.accentGreen.withValues(alpha: 0.15);
      case AnswerButtonState.wrong:
        return AppColors.accentRed.withValues(alpha: 0.15);
      case AnswerButtonState.dimmed:
        return AppColors.surface;
    }
  }

  Color get _borderColor {
    switch (widget.state) {
      case AnswerButtonState.idle:
        return _isPressed
            ? AppColors.accent.withValues(alpha: 0.4)
            : AppColors.border;
      case AnswerButtonState.correct:
        return AppColors.accentGreen.withValues(alpha: 0.7);
      case AnswerButtonState.wrong:
        return AppColors.accentRed.withValues(alpha: 0.7);
      case AnswerButtonState.dimmed:
        return AppColors.border.withValues(alpha: 0.4);
    }
  }

  Color get _textColor {
    switch (widget.state) {
      case AnswerButtonState.idle:
        return AppColors.textPrimary;
      case AnswerButtonState.correct:
        return AppColors.accentGreen;
      case AnswerButtonState.wrong:
        return AppColors.accentRed;
      case AnswerButtonState.dimmed:
        return AppColors.textMuted;
    }
  }

  double get _opacity {
    return widget.state == AnswerButtonState.dimmed ? 0.45 : 1.0;
  }

  IconData? get _trailingIcon {
    switch (widget.state) {
      case AnswerButtonState.correct:
        return Icons.check_circle_rounded;
      case AnswerButtonState.wrong:
        return Icons.cancel_rounded;
      default:
        return null;
    }
  }

  Color? get _trailingIconColor {
    switch (widget.state) {
      case AnswerButtonState.correct:
        return AppColors.accentGreen;
      case AnswerButtonState.wrong:
        return AppColors.accentRed;
      default:
        return null;
    }
  }

  /// Show learn card when:
  /// - This button is the CORRECT answer
  /// - The question was answered WRONG (state == correct means revealed)
  /// - showLearnCard is enabled
  bool get _shouldShowLearnCard {
    if (!widget.showLearnCard) return false;
    if (!widget.isCorrectAnswer) return false;
    if (widget.state != AnswerButtonState.correct) return false;
    return FlagFacts.get(widget.country.code) != null;
  }

  @override
  Widget build(BuildContext context) {
    final isAnswered = widget.state != AnswerButtonState.idle;

    return AnimatedBuilder(
      animation: _pressController,
      builder: (_, child) => Transform.scale(
        scale: _pressController.value,
        child: child,
      ),
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: AppDurations.fast,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Main button ──────────────────────
            GestureDetector(
              onTapDown: widget.onTap != null ? _onTapDown : null,
              onTapUp: widget.onTap != null ? _onTapUp : null,
              onTapCancel: widget.onTap != null ? _onTapCancel : null,
              child: AnimatedContainer(
                duration: AppDurations.fast,
                width: double.infinity,
                height: Responsive.buttonHeight(context),
                constraints: BoxConstraints(
                  minHeight: Responsive.buttonHeight(context),
                ),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: _borderColor,
                    width: isAnswered ? 1.5 : 1.0,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.spacing(context, 16),
                  ),
                  child: Row(
                    children: [
                      // Badge
                      _AnswerLetterBadge(
                        state: widget.state,
                        isPressed: _isPressed,
                      ),

                      const HSpace(12),

                      // Country name
                      Expanded(
                        child: Text(
                          widget.country.name,
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.answerFontSize(context),
                            fontWeight: isAnswered
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: _textColor,
                            letterSpacing: 0.1,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Trailing icon
                      if (_trailingIcon != null) ...[
                        const HSpace(8),
                        Icon(
                          _trailingIcon,
                          color: _trailingIconColor,
                          size: Responsive.iconSize(context, base: 20),
                        )
                            .animate()
                            .scale(
                              begin: const Offset(0.0, 0.0),
                              end: const Offset(1.0, 1.0),
                              duration: AppDurations.normal,
                              curve: Curves.elasticOut,
                            )
                            .fade(duration: AppDurations.fast),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // ── Learn card (correct answer reveal) ──
            if (_shouldShowLearnCard)
              _LearnCard(
                country: widget.country,
                fact: FlagFacts.get(widget.country.code)!,
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LEARN CARD
// Appears below the correct answer button
// after user gets it wrong.
// Shows: capital city + fun flag fact
// ─────────────────────────────────────────────

class _LearnCard extends StatelessWidget {
  const _LearnCard({
    required this.country,
    required this.fact,
  });

  final Country country;
  final FlagFact fact;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: EdgeInsets.all(Responsive.spacing(context, 12)),
      decoration: BoxDecoration(
        color: AppColors.accentGreen.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.accentGreen.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  '📚 Learn',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 10),
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentGreen,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const HSpace(8),
              Expanded(
                child: Text(
                  country.name,
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 12),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const VSpace(8),

          // Capital city
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🏛️',
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 12),
                ),
              ),
              const HSpace(6),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Capital: ',
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 12),
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(
                        text: fact.capital,
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 12),
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const VSpace(6),

          // Fun fact
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '💡',
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 12),
                ),
              ),
              const HSpace(6),
              Expanded(
                child: Text(
                  fact.funFact,
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: Responsive.fontSize(context, 11),
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fade(
          delay: const Duration(milliseconds: 200),
          duration: AppDurations.normal,
        )
        .slideY(
          begin: -0.1,
          end: 0,
          delay: const Duration(milliseconds: 200),
          duration: AppDurations.normal,
          curve: Curves.easeOut,
        );
  }
}

// ─────────────────────────────────────────────
// ANSWER LETTER BADGE
// ─────────────────────────────────────────────

class _AnswerLetterBadge extends StatelessWidget {
  const _AnswerLetterBadge({
    required this.state,
    required this.isPressed,
  });

  final AnswerButtonState state;
  final bool isPressed;

  Color get _bgColor {
    switch (state) {
      case AnswerButtonState.idle:
        return isPressed ? AppColors.surface3 : AppColors.surface2;
      case AnswerButtonState.correct:
        return AppColors.accentGreen.withValues(alpha: 0.2);
      case AnswerButtonState.wrong:
        return AppColors.accentRed.withValues(alpha: 0.2);
      case AnswerButtonState.dimmed:
        return AppColors.surface2.withValues(alpha: 0.5);
    }
  }

  Color get _dotColor {
    switch (state) {
      case AnswerButtonState.correct:
        return AppColors.accentGreen;
      case AnswerButtonState.wrong:
        return AppColors.accentRed;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = Responsive.adaptive(
      context,
      small: 28.0,
      normal: 32.0,
      tablet: 38.0,
    );

    return AnimatedContainer(
      duration: AppDurations.fast,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(
          color: state == AnswerButtonState.idle
              ? AppColors.border
              : Colors.transparent,
        ),
      ),
      child: Center(
        child: state == AnswerButtonState.idle
            ? Icon(
                Icons.circle_outlined,
                color: AppColors.textMuted,
                size: size * 0.4,
              )
            : Container(
                width: size * 0.35,
                height: size * 0.35,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _dotColor,
                ),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ANSWER BUTTONS GROUP
// ─────────────────────────────────────────────

class AnswerButtonsGroup extends StatelessWidget {
  const AnswerButtonsGroup({
    super.key,
    required this.options,
    required this.stateBuilder,
    required this.onTap,
    this.enabled = true,
    this.showLearnCard = true,
    this.correctIndex,
  });

  final List<Country> options;
  final AnswerButtonState Function(int index) stateBuilder;
  final void Function(int index) onTap;
  final bool enabled;
  final bool showLearnCard;
  final int? correctIndex;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AnswerButton(
          country: options[i],
          state: stateBuilder(i),
          onTap: enabled ? () => onTap(i) : null,
          isCorrectAnswer: correctIndex != null && i == correctIndex,
          showLearnCard: showLearnCard,
        ),
      ),
    );
  }
}