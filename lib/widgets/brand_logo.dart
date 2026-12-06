import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The SmartPlate wordmark, rendered from the project's SVG asset.
///
/// Two colour variants ship with the app:
/// - `SmartPlateLogoOnLight.svg` — forest ink for light surfaces
/// - `SmartPlateLogoOnDark.svg`  — light ink for dark surfaces
///
/// The variant follows [Theme.of] brightness by default, or can be forced
/// with [onDark] when the logo sits on a fixed dark surface such as the
/// navigation rail or the hero calorie card.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    this.height = 26,
    this.onDark,
    this.alignment = AlignmentDirectional.centerStart,
    this.semanticLabel = 'SmartPlate',
    super.key,
  });

  /// Rendered height. Width follows the wordmark's 386:57 aspect ratio.
  final double height;

  /// Force the light-ink variant. Defaults to the theme brightness.
  final bool? onDark;

  final AlignmentGeometry alignment;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final useLightInk =
        onDark ?? Theme.of(context).brightness == Brightness.dark;
    return SvgPicture.asset(
      useLightInk
          ? 'assets/branding/SmartPlateLogoOnDark.svg'
          : 'assets/branding/SmartPlateLogoOnLight.svg',
      height: height,
      alignment: alignment,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: false,
    );
  }
}

/// A single-colour fallback mark for very small slots where the wordmark is
/// too wide to read, such as the collapsed navigation rail.
/// The compact leaf mark used where the wordmark is too wide, such as the
/// collapsed navigation rail. Renders the real brand mark rather than a
/// generic icon so every surface stays on-brand.
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 38, this.background, super.key});

  final double size;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.24),
      decoration: BoxDecoration(
        color: background ?? AppChromeOnSurface.tint(context),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: SvgPicture.asset(
        isDark
            ? 'assets/branding/SmartPlateMark.svg'
            : 'assets/branding/SmartPlateMarkOnLight.svg',
        semanticsLabel: 'SmartPlate',
      ),
    );
  }
}

/// Small helper so the mark stays legible on either the light canvas or the
/// fixed midnight rail without importing the full theme extension.
class AppChromeOnSurface {
  const AppChromeOnSurface._();

  static Color of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF22D3EE)
      : const Color(0xFF0F2A23);

  static Color tint(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF102A38)
      : const Color(0xFFD9F6EE);
}
