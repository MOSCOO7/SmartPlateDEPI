import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'app_typography.dart';

/// Canonical spacing scale (4dp base grid).
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Canonical corner radii.
class AppRadii {
  const AppRadii._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 22;
  static const double card = 24;
  static const double sheet = 28;
  static const double pill = 999;
}

/// Fixed chrome colours shared by the navigation shell and accents in both
/// themes. Dark-mode coolness lives in [SmartPlateColors.dark].
class AppChrome {
  const AppChrome._();

  static const Color forest = Color(0xFF0F2A23);
  static const Color mint = Color(0xFF34D399);
  static const Color mutedOnForest = Color(0xFFA9BDB4);
}

@immutable
class SmartPlateColors extends ThemeExtension<SmartPlateColors> {
  const SmartPlateColors({
    required this.canvas,
    required this.surfacePrimary,
    required this.surfaceSecondary,
    required this.surfaceElevated,
    required this.surfaceInverse,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderFocus,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textAccent,
    required this.textOnBrandPrimary,
    required this.textOnInverse,
    required this.actionPrimary,
    required this.actionPrimaryPressed,
    required this.actionSecondary,
    required this.actionSecondaryForeground,
    required this.accentHighlight,
    required this.progressTrack,
    required this.statusOnTrackBackground,
    required this.statusOnTrackForeground,
    required this.statusNearTargetBackground,
    required this.statusNearTargetForeground,
    required this.statusOverTargetBackground,
    required this.statusOverTargetForeground,
    required this.statusInfoAIBackground,
    required this.statusInfoAIForeground,
    required this.statusTechnicalErrorBackground,
    required this.statusTechnicalErrorForeground,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final Color canvas;
  final Color surfacePrimary;
  final Color surfaceSecondary;
  final Color surfaceElevated;
  final Color surfaceInverse;
  final Color borderSubtle;
  final Color borderStrong;
  final Color borderFocus;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textAccent;
  final Color textOnBrandPrimary;
  final Color textOnInverse;
  final Color actionPrimary;
  final Color actionPrimaryPressed;
  final Color actionSecondary;
  final Color actionSecondaryForeground;
  final Color accentHighlight;
  final Color progressTrack;
  final Color statusOnTrackBackground;
  final Color statusOnTrackForeground;
  final Color statusNearTargetBackground;
  final Color statusNearTargetForeground;
  final Color statusOverTargetBackground;
  final Color statusOverTargetForeground;
  final Color statusInfoAIBackground;
  final Color statusInfoAIForeground;
  final Color statusTechnicalErrorBackground;
  final Color statusTechnicalErrorForeground;
  final Color protein;
  final Color carbs;
  final Color fat;

  static const light = SmartPlateColors(
    canvas: Color(0xFFF6F8F4),
    surfacePrimary: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFEEF3EC),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceInverse: Color(0xFF0F2A23),
    borderSubtle: Color(0xFFDDE7DF),
    borderStrong: Color(0xFFC5D5CC),
    borderFocus: Color(0xFF177A4F),
    textPrimary: Color(0xFF102A22),
    textSecondary: Color(0xFF5D7068),
    textTertiary: Color(0xFF6B7D75), // WCAG AA on white
    textAccent: Color(0xFF147A59),
    textOnBrandPrimary: Color(0xFF0F2A23),
    textOnInverse: Color(0xFFF7FBF8),
    actionPrimary: Color(0xFF34D399),
    actionPrimaryPressed: Color(0xFF22C284),
    actionSecondary: Color(0xFFEEF3EC),
    actionSecondaryForeground: Color(0xFF102A22),
    accentHighlight: Color(0xFF34D399),
    progressTrack: Color(0xFFDCE8E1),
    statusOnTrackBackground: Color(0xFFDDF5EA),
    statusOnTrackForeground: Color(0xFF0B6B47),
    statusNearTargetBackground: Color(0xFFFFF4D6),
    statusNearTargetForeground: Color(0xFF94631A),
    statusOverTargetBackground: Color(0xFFFEE6DC),
    statusOverTargetForeground: Color(0xFFB44F36),
    statusInfoAIBackground: Color(0xFFE6F2FE),
    statusInfoAIForeground: Color(0xFF0369A1),
    statusTechnicalErrorBackground: Color(0xFFFEE2E2),
    statusTechnicalErrorForeground: Color(0xFFB91C1C),
    protein: Color(0xFF177A4F),
    carbs: Color(0xFFD97706),
    fat: Color(0xFF0284C7),
  );

  static const dark = SmartPlateColors(
    canvas: Color(0xFF0A0F17), // deep midnight slate
    surfacePrimary: Color(0xFF111827), // charcoal-blue card
    surfaceSecondary: Color(0xFF172130), // slightly elevated surface
    surfaceElevated: Color(0xFF1E293B), // slate-800 raised surface
    surfaceInverse: Color(0xFFF8FAFC), // cool near-white
    borderSubtle: Color(0xFF1E293B),
    borderStrong: Color(0xFF334155),
    borderFocus: Color(0xFF38BDF8), // sky-400 cool cyan
    textPrimary: Color(0xFFF8FAFC), // slate-50
    textSecondary: Color(0xFFCBD5E1), // slate-300
    textTertiary: Color(0xFF94A3B8), // slate-400, AA on dark surfaces
    textAccent: Color(0xFF22D3EE), // cyan-400
    textOnBrandPrimary: Color(0xFF0A0F17), // canvas (dark text on cyan brand)
    textOnInverse: Color(0xFF0A0F17),
    actionPrimary: Color(0xFF22D3EE), // cyan-400 primary brand
    actionPrimaryPressed: Color(0xFF0891B2), // cyan-600 pressed
    actionSecondary: Color(0xFF1E293B),
    actionSecondaryForeground: Color(0xFFF8FAFC),
    accentHighlight: Color(0xFF38BDF8), // sky-400
    progressTrack: Color(0xFF1E293B),
    statusOnTrackBackground: Color(0xFF064E3B),
    statusOnTrackForeground: Color(0xFF6EE7B7),
    statusNearTargetBackground: Color(0xFF3E2723),
    statusNearTargetForeground: Color(0xFFFBBF24),
    statusOverTargetBackground: Color(0xFF450A0A),
    statusOverTargetForeground: Color(0xFFFCA5A5),
    statusInfoAIBackground: Color(0xFF1E3A8A), // blue-900 cool info panel
    statusInfoAIForeground: Color(0xFF60A5FA), // blue-400
    statusTechnicalErrorBackground: Color(0xFF450A0A),
    statusTechnicalErrorForeground: Color(0xFFFCA5A5),
    protein: Color(0xFF22D3EE), // cyan
    carbs: Color(0xFFFBBF24), // amber (kept warm for food distinction)
    fat: Color(0xFF818CF8), // indigo (cool)
  );

  /// True-black OLED variant: same accent semantics, deeper surfaces.
  static const oled = SmartPlateColors(
    canvas: Color(0xFF000000),
    surfacePrimary: Color(0xFF0B1220),
    surfaceSecondary: Color(0xFF111827),
    surfaceElevated: Color(0xFF172033),
    surfaceInverse: Color(0xFFF8FAFC),
    borderSubtle: Color(0xFF172033),
    borderStrong: Color(0xFF334155),
    borderFocus: Color(0xFF38BDF8),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textTertiary: Color(0xFF94A3B8),
    textAccent: Color(0xFF22D3EE),
    textOnBrandPrimary: Color(0xFF000000),
    textOnInverse: Color(0xFF000000),
    actionPrimary: Color(0xFF22D3EE),
    actionPrimaryPressed: Color(0xFF0891B2),
    actionSecondary: Color(0xFF172033),
    actionSecondaryForeground: Color(0xFFF8FAFC),
    accentHighlight: Color(0xFF38BDF8),
    progressTrack: Color(0xFF172033),
    statusOnTrackBackground: Color(0xFF064E3B),
    statusOnTrackForeground: Color(0xFF6EE7B7),
    statusNearTargetBackground: Color(0xFF3E2723),
    statusNearTargetForeground: Color(0xFFFBBF24),
    statusOverTargetBackground: Color(0xFF450A0A),
    statusOverTargetForeground: Color(0xFFFCA5A5),
    statusInfoAIBackground: Color(0xFF1E3A8A),
    statusInfoAIForeground: Color(0xFF60A5FA),
    statusTechnicalErrorBackground: Color(0xFF450A0A),
    statusTechnicalErrorForeground: Color(0xFFFCA5A5),
    protein: Color(0xFF22D3EE),
    carbs: Color(0xFFFBBF24),
    fat: Color(0xFF818CF8),
  );

  /// Colours that remain legible on the dark midnight hero rail in both themes.
  static const Color onForestPrimary = Color(0xFFF8FAFC);
  static const Color onForestSecondary = Color(0xFF94A3B8);

  @override
  SmartPlateColors copyWith({
    Color? canvas,
    Color? surfacePrimary,
    Color? surfaceSecondary,
    Color? surfaceElevated,
    Color? surfaceInverse,
    Color? borderSubtle,
    Color? borderStrong,
    Color? borderFocus,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textAccent,
    Color? textOnBrandPrimary,
    Color? textOnInverse,
    Color? actionPrimary,
    Color? actionPrimaryPressed,
    Color? actionSecondary,
    Color? actionSecondaryForeground,
    Color? accentHighlight,
    Color? progressTrack,
    Color? statusOnTrackBackground,
    Color? statusOnTrackForeground,
    Color? statusNearTargetBackground,
    Color? statusNearTargetForeground,
    Color? statusOverTargetBackground,
    Color? statusOverTargetForeground,
    Color? statusInfoAIBackground,
    Color? statusInfoAIForeground,
    Color? statusTechnicalErrorBackground,
    Color? statusTechnicalErrorForeground,
    Color? protein,
    Color? carbs,
    Color? fat,
  }) {
    return SmartPlateColors(
      canvas: canvas ?? this.canvas,
      surfacePrimary: surfacePrimary ?? this.surfacePrimary,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceInverse: surfaceInverse ?? this.surfaceInverse,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      borderFocus: borderFocus ?? this.borderFocus,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textAccent: textAccent ?? this.textAccent,
      textOnBrandPrimary: textOnBrandPrimary ?? this.textOnBrandPrimary,
      textOnInverse: textOnInverse ?? this.textOnInverse,
      actionPrimary: actionPrimary ?? this.actionPrimary,
      actionPrimaryPressed: actionPrimaryPressed ?? this.actionPrimaryPressed,
      actionSecondary: actionSecondary ?? this.actionSecondary,
      actionSecondaryForeground:
          actionSecondaryForeground ?? this.actionSecondaryForeground,
      accentHighlight: accentHighlight ?? this.accentHighlight,
      progressTrack: progressTrack ?? this.progressTrack,
      statusOnTrackBackground:
          statusOnTrackBackground ?? this.statusOnTrackBackground,
      statusOnTrackForeground:
          statusOnTrackForeground ?? this.statusOnTrackForeground,
      statusNearTargetBackground:
          statusNearTargetBackground ?? this.statusNearTargetBackground,
      statusNearTargetForeground:
          statusNearTargetForeground ?? this.statusNearTargetForeground,
      statusOverTargetBackground:
          statusOverTargetBackground ?? this.statusOverTargetBackground,
      statusOverTargetForeground:
          statusOverTargetForeground ?? this.statusOverTargetForeground,
      statusInfoAIBackground:
          statusInfoAIBackground ?? this.statusInfoAIBackground,
      statusInfoAIForeground:
          statusInfoAIForeground ?? this.statusInfoAIForeground,
      statusTechnicalErrorBackground:
          statusTechnicalErrorBackground ?? this.statusTechnicalErrorBackground,
      statusTechnicalErrorForeground:
          statusTechnicalErrorForeground ?? this.statusTechnicalErrorForeground,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
    );
  }

  @override
  SmartPlateColors lerp(
    covariant ThemeExtension<SmartPlateColors>? other,
    double t,
  ) {
    if (other is! SmartPlateColors) return this;

    return SmartPlateColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surfacePrimary: Color.lerp(surfacePrimary, other.surfacePrimary, t)!,
      surfaceSecondary: Color.lerp(
        surfaceSecondary,
        other.surfaceSecondary,
        t,
      )!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceInverse: Color.lerp(surfaceInverse, other.surfaceInverse, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textAccent: Color.lerp(textAccent, other.textAccent, t)!,
      textOnBrandPrimary: Color.lerp(
        textOnBrandPrimary,
        other.textOnBrandPrimary,
        t,
      )!,
      textOnInverse: Color.lerp(textOnInverse, other.textOnInverse, t)!,
      actionPrimary: Color.lerp(actionPrimary, other.actionPrimary, t)!,
      actionPrimaryPressed: Color.lerp(
        actionPrimaryPressed,
        other.actionPrimaryPressed,
        t,
      )!,
      actionSecondary: Color.lerp(actionSecondary, other.actionSecondary, t)!,
      actionSecondaryForeground: Color.lerp(
        actionSecondaryForeground,
        other.actionSecondaryForeground,
        t,
      )!,
      accentHighlight: Color.lerp(accentHighlight, other.accentHighlight, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      statusOnTrackBackground: Color.lerp(
        statusOnTrackBackground,
        other.statusOnTrackBackground,
        t,
      )!,
      statusOnTrackForeground: Color.lerp(
        statusOnTrackForeground,
        other.statusOnTrackForeground,
        t,
      )!,
      statusNearTargetBackground: Color.lerp(
        statusNearTargetBackground,
        other.statusNearTargetBackground,
        t,
      )!,
      statusNearTargetForeground: Color.lerp(
        statusNearTargetForeground,
        other.statusNearTargetForeground,
        t,
      )!,
      statusOverTargetBackground: Color.lerp(
        statusOverTargetBackground,
        other.statusOverTargetBackground,
        t,
      )!,
      statusOverTargetForeground: Color.lerp(
        statusOverTargetForeground,
        other.statusOverTargetForeground,
        t,
      )!,
      statusInfoAIBackground: Color.lerp(
        statusInfoAIBackground,
        other.statusInfoAIBackground,
        t,
      )!,
      statusInfoAIForeground: Color.lerp(
        statusInfoAIForeground,
        other.statusInfoAIForeground,
        t,
      )!,
      statusTechnicalErrorBackground: Color.lerp(
        statusTechnicalErrorBackground,
        other.statusTechnicalErrorBackground,
        t,
      )!,
      statusTechnicalErrorForeground: Color.lerp(
        statusTechnicalErrorForeground,
        other.statusTechnicalErrorForeground,
        t,
      )!,
      protein: Color.lerp(protein, other.protein, t)!,
      carbs: Color.lerp(carbs, other.carbs, t)!,
      fat: Color.lerp(fat, other.fat, t)!,
    );
  }
}

enum AppAppearanceMode { system, light, dark, oled }

class AppTheme {
  const AppTheme._();

  static ThemeData light({String languageCode = 'en'}) =>
      _build(SmartPlateColors.light, Brightness.light, languageCode);

  static ThemeData dark({String languageCode = 'en'}) =>
      _build(SmartPlateColors.dark, Brightness.dark, languageCode);

  static ThemeData oled({String languageCode = 'en'}) =>
      _build(SmartPlateColors.oled, Brightness.dark, languageCode);

  static ThemeData _build(
    SmartPlateColors colors,
    Brightness brightness,
    String languageCode,
  ) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: colors.actionPrimary,
          brightness: brightness,
        ).copyWith(
          primary: colors.actionPrimary,
          onPrimary: colors.textOnBrandPrimary,
          secondary: colors.accentHighlight,
          surface: colors.surfacePrimary,
          onSurface: colors.textPrimary,
          outline: colors.borderSubtle,
          outlineVariant: colors.borderSubtle,
        );

    final textTheme = AppTypography.buildTextTheme(
      textPrimary: colors.textPrimary,
      textSecondary: colors.textSecondary,
      languageCode: languageCode,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.canvas,
      extensions: <ThemeExtension<dynamic>>[colors],
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: textTheme.headlineMedium,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: colors.surfacePrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppChrome.forest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 76,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? AppChrome.mint
                : AppChrome.mutedOnForest,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? AppChrome.mint
                : AppChrome.mutedOnForest,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            fontSize: 11,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.canvas,
        indicatorColor: colors.statusOnTrackBackground,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        selectedIconTheme: IconThemeData(color: colors.textAccent),
        unselectedIconTheme: IconThemeData(color: colors.textTertiary),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.textTertiary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.actionPrimary,
          foregroundColor: colors.textOnBrandPrimary,
          disabledBackgroundColor: colors.surfaceSecondary,
          disabledForegroundColor: colors.textTertiary,
          minimumSize: const Size(48, 54),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 22),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: colors.surfacePrimary,
          foregroundColor: colors.textPrimary,
          minimumSize: const Size(48, 54),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          side: BorderSide(color: colors.borderStrong),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.textAccent,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfacePrimary,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textTertiary),
        labelStyle: textTheme.bodyMedium,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide(color: colors.borderFocus, width: 1.6),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? colors.surfacePrimary
                : Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? colors.textPrimary
                : colors.textSecondary;
          }),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          side: const WidgetStatePropertyAll(BorderSide.none),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(0, 42)),
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(horizontal: 18),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceSecondary,
        selectedColor: colors.statusOnTrackBackground,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.actionPrimary,
        linearTrackColor: colors.progressTrack,
        circularTrackColor: colors.progressTrack,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.textAccent,
        textColor: colors.textPrimary,
        contentPadding: EdgeInsets.zero,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surfaceInverse,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.textOnInverse,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
    );
  }
}
