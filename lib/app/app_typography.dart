import 'package:flutter/material.dart';

/// Bilingual typography system for SmartPlate (English LTR + Arabic RTL).
///
/// Pairing:
/// - English (`en`): `Space Grotesk` (display/KPIs) + `Inter` (body/UI)
/// - Arabic (`ar`): `Cairo` (display/headings) + `Tajawal` (body/UI)
///
/// Enforces:
/// - `+0.15` to `+0.20` extra line-height on Arabic text
/// - `0.0` letter-spacing on all Arabic text (never fracture cursive ligatures)
/// - `+1.0sp` optical size compensation on Arabic body/chip text (`<= 14sp`)
/// - `FontFeature.tabularFigures()` helper for all calorie, macro, and chart numbers
class AppTypography {
  const AppTypography._();

  static const List<String> _enDisplayFallback = [
    'Inter',
    'Roboto',
    'sans-serif',
  ];
  static const List<String> _enBodyFallback = [
    'Roboto',
    'SF Pro Text',
    'sans-serif',
  ];
  static const List<String> _arDisplayFallback = [
    'Tajawal',
    'Noto Sans Arabic',
    'sans-serif',
  ];
  static const List<String> _arBodyFallback = [
    'Cairo',
    'Noto Sans Arabic',
    'sans-serif',
  ];

  static String displayFamily(String languageCode) =>
      languageCode == 'ar' ? 'Cairo' : 'Space Grotesk';

  static String bodyFamily(String languageCode) =>
      languageCode == 'ar' ? 'Tajawal' : 'Inter';

  static List<String> displayFallback(String languageCode) =>
      languageCode == 'ar' ? _arDisplayFallback : _enDisplayFallback;

  static List<String> bodyFallback(String languageCode) =>
      languageCode == 'ar' ? _arBodyFallback : _enBodyFallback;

  /// Applies tabular (monospaced) figures so numeric columns and live steppers
  /// never jitter horizontally.
  static TextStyle tabular(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Small uppercase label used above page titles ("TUE, 1 DECEMBER").
  static TextStyle eyebrow({
    required Color color,
    required String languageCode,
    double fontSize = 11,
  }) {
    final isAr = languageCode == 'ar';
    return TextStyle(
      fontFamily: bodyFamily(languageCode),
      fontFamilyFallback: bodyFallback(languageCode),
      color: color,
      fontSize: isAr ? fontSize + 1 : fontSize,
      fontWeight: FontWeight.w700,
      height: isAr ? 1.4 : 1.2,
      letterSpacing: isAr ? 0.0 : 1.15,
    );
  }

  /// Hero calorie remaining number - oversized tabular for fast scanning.
  static TextStyle displayHero({
    required Color color,
    required String languageCode,
  }) {
    final isAr = languageCode == 'ar';
    return TextStyle(
      fontFamily: displayFamily(languageCode),
      fontFamilyFallback: displayFallback(languageCode),
      color: color,
      fontSize: isAr ? 40 : 42,
      fontWeight: FontWeight.w700,
      height: isAr ? 1.22 : 1.0,
      letterSpacing: isAr ? 0.0 : -1.1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Builds the Material [TextTheme] tuned for either `en` (LTR) or `ar` (RTL).
  static TextTheme buildTextTheme({
    required Color textPrimary,
    required Color textSecondary,
    required String languageCode,
  }) {
    final isAr = languageCode == 'ar';
    final display = displayFamily(languageCode);
    final displayFb = displayFallback(languageCode);
    final body = bodyFamily(languageCode);
    final bodyFb = bodyFallback(languageCode);

    return TextTheme(
      displaySmall: displayHero(color: textPrimary, languageCode: languageCode),
      headlineLarge: TextStyle(
        fontFamily: display,
        fontFamilyFallback: displayFb,
        color: textPrimary,
        fontSize: isAr ? 29 : 28,
        fontWeight: FontWeight.w700,
        height: isAr ? 1.35 : 1.12,
        letterSpacing: isAr ? 0.0 : -0.7,
      ),
      headlineMedium: TextStyle(
        fontFamily: display,
        fontFamilyFallback: displayFb,
        color: textPrimary,
        fontSize: isAr ? 22 : 21,
        fontWeight: FontWeight.w700,
        height: isAr ? 1.40 : 1.20,
        letterSpacing: isAr ? 0.0 : -0.3,
      ),
      titleLarge: TextStyle(
        fontFamily: display,
        fontFamilyFallback: displayFb,
        color: textPrimary,
        fontSize: isAr ? 20 : 19,
        fontWeight: FontWeight.w600,
        height: isAr ? 1.42 : 1.25,
        letterSpacing: 0.0,
      ),
      titleMedium: TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFb,
        color: textPrimary,
        fontSize: isAr ? 17 : 16,
        fontWeight: FontWeight.w600,
        height: isAr ? 1.45 : 1.30,
        letterSpacing: 0.0,
      ),
      bodyLarge: TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFb,
        color: textSecondary,
        fontSize: isAr ? 16 : 15,
        fontWeight: FontWeight.w400,
        height: isAr ? 1.60 : 1.45,
        letterSpacing: 0.0,
      ),
      bodyMedium: TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFb,
        color: textSecondary,
        fontSize: isAr ? 15 : 14,
        fontWeight: FontWeight.w400,
        height: isAr ? 1.58 : 1.42,
        letterSpacing: 0.0,
      ),
      bodySmall: TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFb,
        color: textSecondary,
        fontSize: isAr ? 13 : 12,
        fontWeight: FontWeight.w400,
        height: isAr ? 1.55 : 1.35,
        letterSpacing: 0.0,
      ),
      labelLarge: TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFb,
        color: textPrimary,
        fontSize: isAr ? 15 : 14,
        fontWeight: FontWeight.w600,
        height: isAr ? 1.35 : 1.20,
        letterSpacing: 0.0,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      labelMedium: TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFb,
        color: textSecondary,
        fontSize: isAr ? 14 : 12.5,
        fontWeight: FontWeight.w500,
        height: isAr ? 1.35 : 1.20,
        letterSpacing: 0.0,
      ),
      labelSmall: TextStyle(
        fontFamily: body,
        fontFamilyFallback: bodyFb,
        color: textSecondary,
        fontSize: isAr ? 12.5 : 11,
        fontWeight: FontWeight.w500,
        height: isAr ? 1.35 : 1.20,
        letterSpacing: isAr ? 0.0 : 0.15,
      ),
    );
  }
}
