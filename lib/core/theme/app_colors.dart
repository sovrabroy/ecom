import 'package:flutter/material.dart';

/// Eco Shop — colour tokens.
///
/// Design rule: bright white base, one premium purple accent, soft lavender
/// gradients used sparingly. There is deliberately NO dark palette here.
class AppColors {
  const AppColors._();

  // ---------------------------------------------------------------- brand
  /// Main brand purple — buttons, active states, prices.
  static const Color primary = Color(0xFF6D28D9);
  static const Color primaryDark = Color(0xFF5B21B6);
  static const Color primaryLight = Color(0xFF8B5CF6);
  static const Color primarySoft = Color(0xFFA78BFA);

  /// Tinted purple washes for chips, badges and section backgrounds.
  static const Color lavender = Color(0xFFEDE9FE);
  static const Color lavenderSoft = Color(0xFFF5F3FF);
  static const Color lavenderMist = Color(0xFFFBFAFF);

  // ------------------------------------------------------------- surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);

  /// App scaffold background — white with the faintest lavender breath.
  static const Color background = Color(0xFFFBFAFF);

  /// Filled inputs / subtle panels.
  static const Color fill = Color(0xFFF7F6FC);

  // ----------------------------------------------------------------- ink
  static const Color ink = Color(0xFF17141F);
  static const Color inkSoft = Color(0xFF3D3950);
  static const Color inkMuted = Color(0xFF6E6A80);
  static const Color inkFaint = Color(0xFF9A96AB);

  // -------------------------------------------------------------- lines
  static const Color border = Color(0xFFECEAF5);
  static const Color borderStrong = Color(0xFFDDD9EC);
  static const Color divider = Color(0xFFF1EFF8);

  // -------------------------------------------------------------- status
  static const Color success = Color(0xFF12A150);
  static const Color successSoft = Color(0xFFE8F8EF);
  static const Color warning = Color(0xFFF5A524);
  static const Color warningSoft = Color(0xFFFEF6E7);
  static const Color danger = Color(0xFFE5484D);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoSoft = Color(0xFFEBF3FE);

  /// Sale / discount ribbon.
  static const Color sale = Color(0xFFE5484D);

  /// Star rating.
  static const Color star = Color(0xFFF7B617);

  // ----------------------------------------------------------- gradients
  /// Hero / header wash — lavender fading into white. Very soft on purpose.
  static const LinearGradient heroWash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [lavenderSoft, white],
  );

  /// Primary action gradient. Used only on primary CTAs, never full-screen.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFF9F5BF5)],
  );

  /// Placeholder shimmer base for images that have not loaded yet.
  static const LinearGradient imagePlaceholder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF5F3FF), Color(0xFFEDEAF7)],
  );
}
