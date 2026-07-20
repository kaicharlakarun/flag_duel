import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../services/storage_service.dart';
import '../core/ad_manager.dart';
import 'home_screen.dart';

// ─────────────────────────────────────────────
// SPLASH SCREEN
// Handles:
//  - Animated logo reveal
//  - First-launch onboarding (3 slides)
//  - Difficulty selection
//  - App open ad trigger
//  - Navigation to Home
// ─────────────────────────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.isFirstLaunch});

  final bool isFirstLaunch;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late final AnimationController _logoController;
  late final AnimationController _pulseController;

  bool _showOnboarding = false;
  bool _showDifficultyPicker = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: AppDurations.verySlow,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _startFlow();
  }

  Future<void> _startFlow() async {
    // Let splash render first
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _logoController.forward();

    if (widget.isFirstLaunch) {
      // Show onboarding after logo animates in
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      setState(() => _showOnboarding = true);
    } else {
      // Returning user — show app open ad then go home
      await Future.delayed(const Duration(milliseconds: 1800));
      if (!mounted) return;
      await AdManager.instance.tryShowAppOpenAd();
      if (!mounted) return;
      _goHome();
    }
  }

  void _onOnboardingComplete() {
    setState(() {
      _showOnboarding = false;
      _showDifficultyPicker = true;
    });
  }

  Future<void> _onDifficultySelected(Difficulty difficulty) async {
    await StorageService.instance.setSelectedDifficulty(difficulty);
    await StorageService.instance.setFirstLaunchDone();
    if (!mounted) return;
    _goHome();
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: AppDurations.slow,
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background radial glow
          _BackgroundGlow(),

          // Main content
          AnimatedSwitcher(
            duration: AppDurations.slow,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _showDifficultyPicker
                ? _DifficultyPicker(
                    key: const ValueKey('difficulty'),
                    onSelected: _onDifficultySelected,
                  )
                : _showOnboarding
                    ? _OnboardingFlow(
                        key: const ValueKey('onboarding'),
                        onComplete: _onOnboardingComplete,
                      )
                    : _SplashLogo(
                        key: const ValueKey('splash'),
                        logoController: _logoController,
                        pulseController: _pulseController,
                      ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// BACKGROUND GLOW
// ─────────────────────────────────────────────

class _BackgroundGlow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _GlowPainter()),
    );
  }
}

class _GlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 0.8,
        colors: [
          AppColors.accent.withValues(alpha: 0.12),
          AppColors.background.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
// SPLASH LOGO
// ─────────────────────────────────────────────

class _SplashLogo extends StatelessWidget {
  const _SplashLogo({
    super.key,
    required this.logoController,
    required this.pulseController,
  });

  final AnimationController logoController;
  final AnimationController pulseController;

  @override
  Widget build(BuildContext context) {
    final logoSize = Responsive.splashLogoSize(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo icon
          AnimatedBuilder(
            animation: pulseController,
            builder: (_, child) {
              return Transform.scale(
                scale: 1.0 + (pulseController.value * 0.04),
                child: child,
              );
            },
            child: Container(
              width: logoSize,
              height: logoSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0x33F5A623),
                    Color(0x00F5A623),
                  ],
                ),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  '🏳️',
                  style: TextStyle(fontSize: logoSize * 0.45),
                ),
              ),
            ),
          )
              .animate(controller: logoController)
              .scale(
                begin: const Offset(0.3, 0.3),
                end: const Offset(1.0, 1.0),
                duration: AppDurations.verySlow,
                curve: Curves.elasticOut,
              )
              .fade(
                begin: 0,
                end: 1,
                duration: AppDurations.slow,
              ),

          VSpace(Responsive.spacing(context, 24)),

          // App name
          Column(
            children: [
              Text(
                'FLAG',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 42),
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 8,
                  height: 1.0,
                ),
              ),
              Text(
                'DUEL',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 42),
                  fontWeight: FontWeight.w800,
                  color: AppColors.accent,
                  letterSpacing: 8,
                  height: 1.0,
                ),
              ),
            ],
          )
              .animate(controller: logoController)
              .fade(
                begin: 0,
                end: 1,
                delay: const Duration(milliseconds: 400),
                duration: AppDurations.slow,
              )
              .slideY(
                begin: 0.3,
                end: 0,
                delay: const Duration(milliseconds: 400),
                duration: AppDurations.slow,
                curve: Curves.easeOut,
              ),

          VSpace(Responsive.spacing(context, 12)),

          Text(
            'WORLD QUIZ BATTLE',
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 11),
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: 4,
            ),
          )
              .animate(controller: logoController)
              .fade(
                begin: 0,
                end: 1,
                delay: const Duration(milliseconds: 600),
                duration: AppDurations.slow,
              ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ONBOARDING FLOW — 3 slides
// ─────────────────────────────────────────────

class _OnboardingFlow extends StatefulWidget {
  const _OnboardingFlow({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<_OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<_OnboardingFlow> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _slides = [
    _OnboardingSlide(
      emoji: '⚔️',
      title: AppStrings.onboarding1Title,
      body: AppStrings.onboarding1Body,
      accentColor: AppColors.accentRed,
    ),
    _OnboardingSlide(
      emoji: '🗺️',
      title: AppStrings.onboarding2Title,
      body: AppStrings.onboarding2Body,
      accentColor: AppColors.accent,
    ),
    _OnboardingSlide(
      emoji: '📅',
      title: AppStrings.onboarding3Title,
      body: AppStrings.onboarding3Body,
      accentColor: AppColors.accentGreen,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: AppDurations.normal,
        curve: Curves.easeInOut,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Responsive.centerContent(
        context: context,
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(
                  right: Responsive.pagePadding(context).right,
                  top: 16,
                ),
                child: TextButton(
                  onPressed: widget.onComplete,
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 13),
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),

            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) => _OnboardingSlideWidget(
                  slide: _slides[i],
                ),
              ),
            ),

            // Dots + button
            Padding(
              padding: Responsive.pagePadding(context),
              child: Column(
                children: [
                  // Page dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (i) => AnimatedContainer(
                        duration: AppDurations.normal,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? _slides[_currentPage].accentColor
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      ),
                    ),
                  ),

                  const VSpace(24),

                  // Next / Get Started button
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _slides[_currentPage].accentColor,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(
                        _currentPage == _slides.length - 1
                            ? 'Choose Difficulty'
                            : 'Next',
                        style: TextStyle(
                          fontFamily: 'Syne',
                          fontSize: Responsive.fontSize(context, 15),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  VSpace(Responsive.safeAreaBottom(context) > 0
                      ? 8
                      : 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ONBOARDING SLIDE DATA
// ─────────────────────────────────────────────

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.emoji,
    required this.title,
    required this.body,
    required this.accentColor,
  });

  final String emoji;
  final String title;
  final String body;
  final Color accentColor;
}

// ─────────────────────────────────────────────
// ONBOARDING SLIDE WIDGET
// ─────────────────────────────────────────────

class _OnboardingSlideWidget extends StatelessWidget {
  const _OnboardingSlideWidget({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final isSmall = Responsive.isSmallDevice(context);

    return Padding(
      padding: Responsive.pagePadding(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Emoji icon in glowing container
          Container(
            width: Responsive.adaptive(
              context,
              small: 100.0,
              normal: 120.0,
              tablet: 150.0,
            ),
            height: Responsive.adaptive(
              context,
              small: 100.0,
              normal: 120.0,
              tablet: 150.0,
            ),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: slide.accentColor.withValues(alpha: 0.1),
              border: Border.all(
                color: slide.accentColor.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                slide.emoji,
                style: TextStyle(
                  fontSize: Responsive.adaptive(
                    context,
                    small: 44.0,
                    normal: 52.0,
                    tablet: 64.0,
                  ),
                ),
              ),
            ),
          )
              .animate()
              .scale(
                begin: const Offset(0.5, 0.5),
                duration: AppDurations.slow,
                curve: Curves.elasticOut,
              )
              .fade(duration: AppDurations.normal),

          VSpace(isSmall ? 24 : 36),

          // Title
          Text(
            slide.title,
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 28),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
              height: 1.1,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fade(
                delay: const Duration(milliseconds: 150),
                duration: AppDurations.normal,
              )
              .slideY(
                begin: 0.2,
                end: 0,
                delay: const Duration(milliseconds: 150),
                duration: AppDurations.normal,
                curve: Curves.easeOut,
              ),

          VSpace(isSmall ? 12 : 16),

          // Body
          Text(
            slide.body,
            style: TextStyle(
              fontFamily: 'Syne',
              fontSize: Responsive.fontSize(context, 15),
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fade(
                delay: const Duration(milliseconds: 250),
                duration: AppDurations.normal,
              ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// DIFFICULTY PICKER
// ─────────────────────────────────────────────

class _DifficultyPicker extends StatefulWidget {
  const _DifficultyPicker({super.key, required this.onSelected});

  final Future<void> Function(Difficulty) onSelected;

  @override
  State<_DifficultyPicker> createState() => _DifficultyPickerState();
}

class _DifficultyPickerState extends State<_DifficultyPicker> {
  Difficulty _selected = Difficulty.advanced;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Responsive.centerContent(
        context: context,
        child: Padding(
          padding: Responsive.pagePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VSpace(Responsive.spacing(context, 40)),

              // Header
              Text(
                'Choose your\ndifficulty',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 34),
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -1,
                  height: 1.1,
                ),
              )
                  .animate()
                  .fade(duration: AppDurations.normal)
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    duration: AppDurations.normal,
                    curve: Curves.easeOut,
                  ),

              const VSpace(8),

              Text(
                'You can change this anytime in settings.',
                style: TextStyle(
                  fontFamily: 'Syne',
                  fontSize: Responsive.fontSize(context, 13),
                  color: AppColors.textMuted,
                ),
              ).animate().fade(
                    delay: const Duration(milliseconds: 100),
                    duration: AppDurations.normal,
                  ),

              VSpace(Responsive.spacing(context, 36)),

              // Difficulty cards
              ...Difficulty.values.asMap().entries.map((entry) {
                final i = entry.key;
                final diff = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DifficultyCard(
                    difficulty: diff,
                    isSelected: _selected == diff,
                    onTap: () => setState(() => _selected = diff),
                  ),
                )
                    .animate()
                    .fade(
                      delay: Duration(milliseconds: 150 + (i * 80)),
                      duration: AppDurations.normal,
                    )
                    .slideX(
                      begin: 0.2,
                      end: 0,
                      delay: Duration(milliseconds: 150 + (i * 80)),
                      duration: AppDurations.normal,
                      curve: Curves.easeOut,
                    );
              }),

              const Spacer(),

              // Start button
              SizedBox(
                width: double.infinity,
                height: Responsive.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          setState(() => _isLoading = true);
                          await widget.onSelected(_selected);
                        },
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : Text(
                          'Start Playing',
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontSize: Responsive.fontSize(context, 16),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              )
                  .animate()
                  .fade(
                    delay: const Duration(milliseconds: 500),
                    duration: AppDurations.normal,
                  ),

              VSpace(Responsive.safeAreaBottom(context) > 0 ? 8 : 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// DIFFICULTY CARD
// ─────────────────────────────────────────────

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.difficulty,
    required this.isSelected,
    required this.onTap,
  });

  final Difficulty difficulty;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = difficulty.color;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        padding: Responsive.cardPadding(context),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.6)
                : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Color dot
            AnimatedContainer(
              duration: AppDurations.fast,
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? color : AppColors.border,
              ),
            ),

            const HSpace(16),

            // Labels
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    difficulty.label,
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 16),
                      fontWeight: FontWeight.w700,
                      color: isSelected ? color : AppColors.textPrimary,
                    ),
                  ),
                  const VSpace(2),
                  Text(
                    difficulty.description,
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: Responsive.fontSize(context, 12),
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),

            // Check icon
            AnimatedOpacity(
              opacity: isSelected ? 1.0 : 0.0,
              duration: AppDurations.fast,
              child: Icon(
                Icons.check_circle_rounded,
                color: color,
                size: Responsive.iconSize(context, base: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}