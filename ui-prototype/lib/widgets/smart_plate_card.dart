import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/app_typography.dart';

class SmartPlateCard extends StatelessWidget {
  const SmartPlateCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    this.borderColor,
    this.radius = AppRadii.card,
    this.onTap,
    this.clipBehavior = Clip.antiAlias,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final content = Padding(padding: padding, child: child);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = color ?? colors.surfacePrimary;
    return Material(
      color: baseColor,
      surfaceTintColor: Colors.transparent,
      clipBehavior: clipBehavior,
      elevation: isDark ? 0 : 0.6,
      shadowColor: colors.textPrimary.withValues(alpha: 0.07),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor ?? colors.borderSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel(
    this.text, {
    this.color,
    this.fontSize = 11,
    this.maxLines = 1,
    super.key,
  });

  final String text;
  final Color? color;
  final double fontSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final lang = Localizations.localeOf(context).languageCode;
    return Text(
      text.toUpperCase(),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.eyebrow(
        color: color ?? colors.textTertiary,
        languageCode: lang,
        fontSize: fontSize,
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.eyebrow,
    required this.title,
    this.trailing,
    this.subtitle,
    super.key,
  });

  final String eyebrow;
  final String title;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(eyebrow, color: colors.textTertiary),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            ?trailing,
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {this.trailing, this.padding, super.key});

  final String title;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?trailing,
      ],
    );
    if (padding == null) return row;
    return Padding(padding: padding!, child: row);
  }
}

class MacroProgress extends StatelessWidget {
  const MacroProgress({
    required this.label,
    required this.consumed,
    required this.target,
    required this.color,
    this.unit = 'g',
    super.key,
  });

  final String label;
  final int consumed;
  final int target;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final progress = target == 0 ? 0.0 : (consumed / target).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
            Text(
              '$consumed / $target$unit',
              style: AppTypography.tabular(
                Theme.of(context).textTheme.labelLarge!,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            color: color,
            backgroundColor: colors.progressTrack,
          ),
        ),
      ],
    );
  }
}

/// Compact macro stat used on the dark forest hero card.
class HeroMacroStat extends StatelessWidget {
  const HeroMacroStat({
    required this.label,
    required this.consumed,
    required this.target,
    required this.color,
    this.unit = 'g',
    super.key,
  });

  final String label;
  final int consumed;
  final int target;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final progress = target == 0 ? 0.0 : (consumed / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SmartPlateColors.onForestSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          '$consumed/$target$unit',
          style: AppTypography.tabular(
            const TextStyle(
              color: SmartPlateColors.onForestPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            color: color,
            backgroundColor: Colors.white.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip({
    required this.label,
    this.background,
    this.foreground,
    this.icon,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: 12,
      vertical: 6,
    ),
    super.key,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final IconData? icon;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground ?? colors.textAccent),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: foreground ?? colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WellnessTipCard extends StatelessWidget {
  const WellnessTipCard({
    required this.eyebrow,
    required this.text,
    this.secondaryText,
    this.icon = Icons.lightbulb_outline,
    this.dark = false,
    super.key,
  });

  final String eyebrow;
  final String text;
  final String? secondaryText;
  final IconData icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final foreground = dark
        ? SmartPlateColors.onForestPrimary
        : colors.textPrimary;
    final secondary = dark
        ? SmartPlateColors.onForestSecondary
        : colors.textSecondary;
    final accent = dark ? AppChrome.mint : colors.statusOverTargetForeground;
    final background = dark
        ? AppChrome.forest
        : colors.statusOverTargetBackground;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: dark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: AppTypography.eyebrow(
                    color: accent,
                    languageCode: Localizations.localeOf(context).languageCode,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: foreground,
                    height: 1.45,
                  ),
                ),
                if (secondaryText != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    secondaryText!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: secondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
