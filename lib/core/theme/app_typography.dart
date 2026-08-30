import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Eco Shop — typography.
///
/// Latin text uses Manrope (geometric, premium, slightly wide). Bangla text
/// falls back to Hind Siliguri / Noto Sans Bengali, both of which ship on
/// Android, so mixed "বাংলা + English" lines render correctly without
/// bundling megabytes of font files.
class AppType {
  const AppType._();

  static const List<String> _bnFallback = <String>[
    'Hind Siliguri',
    'Noto Sans Bengali',
    'Noto Serif Bengali',
  ];

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.ink,
    double? height,
    double? spacing,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: spacing,
    ).copyWith(fontFamilyFallback: _bnFallback);
  }

  // --------------------------------------------------------------- display
  /// Big screen-opening numbers or short hero lines only.
  static TextStyle get display => _base(
        size: 32,
        weight: FontWeight.w800,
        height: 1.18,
        spacing: -0.6,
      );

  // ---------------------------------------------------------------- titles
  static TextStyle get h1 => _base(
        size: 24,
        weight: FontWeight.w800,
        height: 1.25,
        spacing: -0.4,
      );

  static TextStyle get h2 => _base(
        size: 20,
        weight: FontWeight.w700,
        height: 1.3,
        spacing: -0.3,
      );

  static TextStyle get h3 => _base(
        size: 17,
        weight: FontWeight.w700,
        height: 1.35,
        spacing: -0.2,
      );

  /// Section header above product rails.
  static TextStyle get section => _base(
        size: 16,
        weight: FontWeight.w700,
        height: 1.3,
        spacing: -0.1,
      );

  // ----------------------------------------------------------------- body
  static TextStyle get body => _base(
        size: 15,
        weight: FontWeight.w500,
        height: 1.5,
        color: AppColors.inkSoft,
      );

  static TextStyle get bodyStrong => _base(
        size: 15,
        weight: FontWeight.w700,
        height: 1.45,
      );

  static TextStyle get bodySmall => _base(
        size: 13.5,
        weight: FontWeight.w500,
        height: 1.5,
        color: AppColors.inkMuted,
      );

  /// Product name inside a card — clamped to two lines by the widget.
  static TextStyle get cardTitle => _base(
        size: 14.5,
        weight: FontWeight.w600,
        height: 1.35,
      );

  // ---------------------------------------------------------------- price
  static TextStyle get price => _base(
        size: 16,
        weight: FontWeight.w800,
        color: AppColors.primary,
        spacing: -0.2,
      );

  static TextStyle get priceLarge => _base(
        size: 22,
        weight: FontWeight.w800,
        color: AppColors.primary,
        spacing: -0.4,
      );

  static TextStyle get priceStruck => _base(
        size: 13,
        weight: FontWeight.w500,
        color: AppColors.inkFaint,
      ).copyWith(decoration: TextDecoration.lineThrough);

  // ----------------------------------------------------------- ui details
  static TextStyle get button => _base(
        size: 15,
        weight: FontWeight.w700,
        color: AppColors.white,
        spacing: 0.1,
      );

  static TextStyle get label => _base(
        size: 12.5,
        weight: FontWeight.w600,
        color: AppColors.inkMuted,
        spacing: 0.1,
      );

  static TextStyle get caption => _base(
        size: 11.5,
        weight: FontWeight.w600,
        color: AppColors.inkFaint,
        spacing: 0.2,
      );

  /// Small pill text (discount %, "নতুন", stock state).
  static TextStyle get badge => _base(
        size: 11,
        weight: FontWeight.w800,
        color: AppColors.white,
        spacing: 0.3,
      );

  /// Bottom-nav item label.
  static TextStyle get nav => _base(
        size: 11,
        weight: FontWeight.w600,
        spacing: 0.1,
      );

  /// Builds the Material TextTheme from the tokens above.
  static TextTheme get textTheme => TextTheme(
        displaySmall: display,
        headlineMedium: h1,
        headlineSmall: h2,
        titleLarge: h3,
        titleMedium: section,
        titleSmall: cardTitle,
        bodyLarge: bodyStrong,
        bodyMedium: body,
        bodySmall: bodySmall,
        labelLarge: button,
        labelMedium: label,
        labelSmall: caption,
      );
}
