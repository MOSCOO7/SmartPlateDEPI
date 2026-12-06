import 'package:flutter/material.dart';

import '../app/app_motion.dart';
import '../app/app_theme.dart';

class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Bottom navigation bar used across the four main destinations.
///
/// Mirrors the reference design: a light canvas bar with a mint selection
/// pill and a dark floating action button docked in the centre.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.centerGap = 72,
    super.key,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Horizontal space reserved for the docked FAB between items 1 and 2.
  final double centerGap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final left = items.take(2).toList();
    final right = items.skip(2).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? colors.surfacePrimary : colors.canvas,
        border: Border(top: BorderSide(color: colors.borderSubtle)),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: colors.textPrimary.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 6),
          child: Row(
            children: [
              for (var i = 0; i < left.length; i++)
                Expanded(
                  child: _NavItem(
                    item: left[i],
                    selected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
              SizedBox(width: centerGap),
              for (var i = 0; i < right.length; i++)
                Expanded(
                  child: _NavItem(
                    item: right[i],
                    selected: (i + 2) == selectedIndex,
                    onTap: () => onSelected(i + 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final iconColor = selected ? colors.textAccent : colors.textTertiary;
    final labelColor = selected ? colors.textPrimary : colors.textTertiary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 2,
            vertical: 2,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.fast),
                  curve: AppMotion.emphasizedDecelerate,
                  width: 46,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.statusOnTrackBackground
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: AnimatedScale(
                    duration: AppMotion.duration(context, AppMotion.fast),
                    curve: AppMotion.emphasized,
                    scale: selected ? 1.0 : 0.96,
                    child: Icon(
                      selected ? item.selectedIcon : item.icon,
                      size: 22,
                      color: iconColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: labelColor,
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
