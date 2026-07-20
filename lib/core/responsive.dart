import 'package:flutter/material.dart';
import 'constants.dart';

// ─────────────────────────────────────────────
// RESPONSIVE HELPER
// Handles all screen sizes:
// - Small phones  (360px width) e.g. Galaxy A series
// - Normal phones (390-414px)   e.g. Pixel, iPhone
// - Large phones  (430-480px)   e.g. iPhone Pro Max
// - Small tablets (600-719px)   e.g. iPad Mini
// - Large tablets (720px+)      e.g. iPad Pro, Galaxy Tab
// ─────────────────────────────────────────────

class Responsive {
  Responsive._();

  // ── Screen size getters ──────────────────────

  static double screenWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static double safeAreaTop(BuildContext context) =>
      MediaQuery.paddingOf(context).top;

  static double safeAreaBottom(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom;

  static EdgeInsets safePadding(BuildContext context) =>
      MediaQuery.paddingOf(context);

  // ── Device type checks ───────────────────────

  static bool isSmallPhone(BuildContext context) =>
      screenWidth(context) < AppBreakpoints.smallPhone;

  static bool isPhone(BuildContext context) =>
      screenWidth(context) < AppBreakpoints.tablet;

  static bool isTablet(BuildContext context) =>
      screenWidth(context) >= AppBreakpoints.tablet;

  static bool isLargeTablet(BuildContext context) =>
      screenWidth(context) >= AppBreakpoints.largeTablet;

  static bool isSmallDevice(BuildContext context) =>
      screenHeight(context) < 680;

  static bool isVerySmallDevice(BuildContext context) =>
      screenHeight(context) < 600;

  // ── Adaptive value selector ───────────────────
  /// Returns different values based on screen width.
  /// [small]  — screens under 360px
  /// [normal] — screens 360–599px (most phones)
  /// [tablet] — screens 600–839px
  /// [large]  — screens 840px+ (large tablets)

  static T adaptive<T>(
    BuildContext context, {
    required T normal,
    T? small,
    T? tablet,
    T? large,
  }) {
    final width = screenWidth(context);

    if (width >= AppBreakpoints.largeTablet && large != null) return large;
    if (width >= AppBreakpoints.tablet && tablet != null) return tablet;
    if (width < AppBreakpoints.smallPhone && small != null) return small;
    return normal;
  }

  // ── Font sizes ───────────────────────────────

  static double fontSize(BuildContext context, double base) {
    final width = screenWidth(context);
    if (width >= AppBreakpoints.largeTablet) return base * 1.3;
    if (width >= AppBreakpoints.tablet) return base * 1.15;
    if (width < AppBreakpoints.smallPhone) return base * 0.88;
    return base;
  }

  // ── Spacing ──────────────────────────────────

  static double spacing(BuildContext context, double base) {
    final width = screenWidth(context);
    if (width >= AppBreakpoints.largeTablet) return base * 1.4;
    if (width >= AppBreakpoints.tablet) return base * 1.2;
    if (width < AppBreakpoints.smallPhone) return base * 0.85;
    return base;
  }

  // ── Padding shortcuts ────────────────────────

  static EdgeInsets pagePadding(BuildContext context) {
    final width = screenWidth(context);
    if (width >= AppBreakpoints.largeTablet) {
      return const EdgeInsets.symmetric(horizontal: 48, vertical: 24);
    }
    if (width >= AppBreakpoints.tablet) {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 20);
    }
    if (width < AppBreakpoints.smallPhone) {
      return const EdgeInsets.symmetric(horizontal: 14, vertical: 12);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  }

  static EdgeInsets cardPadding(BuildContext context) {
    final width = screenWidth(context);
    if (width >= AppBreakpoints.largeTablet) {
      return const EdgeInsets.all(28);
    }
    if (width >= AppBreakpoints.tablet) {
      return const EdgeInsets.all(22);
    }
    if (width < AppBreakpoints.smallPhone) {
      return const EdgeInsets.all(12);
    }
    return const EdgeInsets.all(16);
  }

  // ── Icon sizes ───────────────────────────────

  static double iconSize(BuildContext context, {double base = 24}) {
    return fontSize(context, base);
  }

  // ── Flag image dimensions ────────────────────
  /// Returns optimal flag display size for current screen

  static Size flagSize(BuildContext context) {
    final width = screenWidth(context);
    final height = screenHeight(context);
    final isSmallH = height < 680;

    if (width >= AppBreakpoints.largeTablet) {
      return const Size(280, 187);
    }
    if (width >= AppBreakpoints.tablet) {
      return const Size(220, 147);
    }
    if (width < AppBreakpoints.smallPhone) {
      return isSmallH ? const Size(140, 93) : const Size(160, 107);
    }
    return isSmallH ? const Size(160, 107) : const Size(200, 133);
  }

  // ── Button height ────────────────────────────

  static double buttonHeight(BuildContext context) {
    return adaptive(
      context,
      small: 48.0,
      normal: 54.0,
      tablet: 60.0,
      large: 64.0,
    );
  }

  // ── Answer button font size ──────────────────

  static double answerFontSize(BuildContext context) {
    return adaptive(
      context,
      small: 12.0,
      normal: 13.5,
      tablet: 15.0,
      large: 16.0,
    );
  }

  // ── Grid columns for continent screen ────────

  static int continentGridColumns(BuildContext context) {
    return adaptive(
      context,
      small: 2,
      normal: 2,
      tablet: 3,
      large: 3,
    );
  }

  // ── Max content width (for tablets) ─────────
  /// Constrains content to readable width on large screens

  static double maxContentWidth(BuildContext context) {
    final width = screenWidth(context);
    if (width >= AppBreakpoints.largeTablet) return 600;
    if (width >= AppBreakpoints.tablet) return 520;
    return width;
  }

  // ── Centered content wrapper for tablets ─────

  static Widget centerContent({
    required BuildContext context,
    required Widget child,
  }) {
    if (!isTablet(context)) return child;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxContentWidth(context),
        ),
        child: child,
      ),
    );
  }

  // ── Score font size ──────────────────────────

  static double scoreFontSize(BuildContext context) {
    return adaptive(
      context,
      small: 42.0,
      normal: 56.0,
      tablet: 72.0,
      large: 88.0,
    );
  }

  // ── Timer font size ──────────────────────────

  static double timerFontSize(BuildContext context) {
    return adaptive(
      context,
      small: 32.0,
      normal: 40.0,
      tablet: 52.0,
      large: 60.0,
    );
  }

  // ── XP bar height ────────────────────────────

  static double xpBarHeight(BuildContext context) {
    return adaptive(
      context,
      small: 6.0,
      normal: 8.0,
      tablet: 10.0,
      large: 12.0,
    );
  }

  // ── Home mode button height ──────────────────

  static double modeButtonHeight(BuildContext context) {
    final height = screenHeight(context);
    if (height < 600) return 64.0;
    if (height < 700) return 72.0;

    return adaptive(
      context,
      small: 72.0,
      normal: 82.0,
      tablet: 96.0,
      large: 108.0,
    );
  }

  // ── Duel player box height ───────────────────

  static double duelPlayerBoxHeight(BuildContext context) {
    return adaptive(
      context,
      small: 60.0,
      normal: 72.0,
      tablet: 88.0,
      large: 100.0,
    );
  }

  // ── Bottom padding for ad banner ─────────────
  /// Adds space at bottom of scrollable content so banner doesn't overlap

  static double adBannerBottomPadding(BuildContext context) {
    return 60.0 + safeAreaBottom(context);
  }

  // ── Splash logo size ─────────────────────────

  static double splashLogoSize(BuildContext context) {
    return adaptive(
      context,
      small: 80.0,
      normal: 100.0,
      tablet: 130.0,
      large: 160.0,
    );
  }
}

// ─────────────────────────────────────────────
// RESPONSIVE BUILDER WIDGET
// Rebuilds when screen size changes (rotation etc.)
// ─────────────────────────────────────────────

class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.phone,
    this.tablet,
    this.largeTablet,
  });

  final Widget Function(BuildContext context) phone;
  final Widget Function(BuildContext context)? tablet;
  final Widget Function(BuildContext context)? largeTablet;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width >= AppBreakpoints.largeTablet && largeTablet != null) {
      return largeTablet!(context);
    }
    if (width >= AppBreakpoints.tablet && tablet != null) {
      return tablet!(context);
    }
    return phone(context);
  }
}

// ─────────────────────────────────────────────
// SCREEN PADDING WIDGET
// Wraps content with correct padding for each device
// ─────────────────────────────────────────────

class ScreenPadding extends StatelessWidget {
  const ScreenPadding({
    super.key,
    required this.child,
    this.horizontal = true,
    this.vertical = false,
  });

  final Widget child;
  final bool horizontal;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.pagePadding(context);

    return Padding(
      padding: EdgeInsets.only(
        left: horizontal ? padding.left : 0,
        right: horizontal ? padding.right : 0,
        top: vertical ? padding.top : 0,
        bottom: vertical ? padding.bottom : 0,
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────
// ADAPTIVE TEXT WIDGET
// Text that scales correctly on all devices
// ─────────────────────────────────────────────

class AdaptiveText extends StatelessWidget {
  const AdaptiveText(
    this.text, {
    super.key,
    required this.baseSize,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.color,
    this.fontWeight,
  });

  final String text;
  final double baseSize;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final Color? color;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    final scaledSize = Responsive.fontSize(context, baseSize);

    final baseStyle = style ??
        TextStyle(
          fontSize: scaledSize,
          color: color,
          fontWeight: fontWeight,
          fontFamily: 'Syne',
        );

    return Text(
      text,
      style: baseStyle.copyWith(fontSize: scaledSize),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

// ─────────────────────────────────────────────
// VERTICAL SPACER
// Responsive vertical spacing
// ─────────────────────────────────────────────

class VSpace extends StatelessWidget {
  const VSpace(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: Responsive.spacing(context, size));
  }
}

// ─────────────────────────────────────────────
// HORIZONTAL SPACER
// Responsive horizontal spacing
// ─────────────────────────────────────────────

class HSpace extends StatelessWidget {
  const HSpace(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: Responsive.spacing(context, size));
  }
}