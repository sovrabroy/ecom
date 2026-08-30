import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Spacing scale. Everything in the app should use these instead of raw
/// numbers so the layout stays rhythmic and spacious.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 56;

  /// Standard horizontal page padding.
  static const double page = 20;

  static const EdgeInsets pageH = EdgeInsets.symmetric(horizontal: page);
  static const EdgeInsets pageAll = EdgeInsets.all(page);
}

/// Corner radii. Rounded, generous, consistent.
class AppRadius {
  const AppRadius._();

  static const double xs = 10;
  static const double sm = 14;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 999;

  static final BorderRadius rXs = BorderRadius.circular(xs);
  static final BorderRadius rSm = BorderRadius.circular(sm);
  static final BorderRadius rMd = BorderRadius.circular(md);
  static final BorderRadius rLg = BorderRadius.circular(lg);
  static final BorderRadius rXl = BorderRadius.circular(xl);
  static final BorderRadius rPill = BorderRadius.circular(pill);

  /// Bottom sheets and modals.
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}

/// Shadows. Purple-tinted, low opacity, large blur — they should read as
/// depth, never as a visible drop shadow.
class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> none = <BoxShadow>[];

  /// Default card lift.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F6D28D9),
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x08171420),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  /// Slightly stronger — used for pressed/elevated sheets and pinned bars.
  static const List<BoxShadow> raised = [
    BoxShadow(
      color: Color(0x186D28D9),
      blurRadius: 28,
      offset: Offset(0, 12),
      spreadRadius: -6,
    ),
  ];

  /// Glow under a primary CTA.
  static const List<BoxShadow> button = [
    BoxShadow(
      color: Color(0x336D28D9),
      blurRadius: 18,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
  ];

  /// Top bar / bottom nav separation without a hard border.
  static const List<BoxShadow> bar = [
    BoxShadow(
      color: Color(0x0A171420),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}

/// Motion. Subtle and functional — no flashy animation anywhere.
class AppMotion {
  const AppMotion._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 360);

  static const Curve curve = Curves.easeOutCubic;
}

/// Reusable decorations so cards look identical everywhere.
class AppDecorations {
  const AppDecorations._();

  static BoxDecoration card({Color? color, BorderRadius? radius}) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: radius ?? AppRadius.rLg,
      boxShadow: AppShadows.card,
    );
  }

  /// Flat card with a hairline border — for lists where shadows would stack.
  static BoxDecoration outlined({BorderRadius? radius}) {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: radius ?? AppRadius.rLg,
      border: Border.all(color: AppColors.border),
    );
  }

  static BoxDecoration soft({BorderRadius? radius}) {
    return BoxDecoration(
      color: AppColors.lavenderSoft,
      borderRadius: radius ?? AppRadius.rMd,
    );
  }
}
