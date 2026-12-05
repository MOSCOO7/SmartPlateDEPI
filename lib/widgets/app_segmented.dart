import 'package:flutter/material.dart';

import '../app/app_motion.dart';
import '../app/app_theme.dart';

class AppSegmentOption<T> {
  const AppSegmentOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A compact pill segmented control that matches the reference design.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.expanded = false,
    this.trackColor,
    this.selectedColor,
    super.key,
  });

  final List<AppSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expanded;
  final Color? trackColor;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final items = [
      for (final option in options)
        if (expanded)
          Expanded(
            child: _SegmentItem<T>(
              option: option,
              isSelected: option.value == selected,
              onTap: () => onChanged(option.value),
              selectedColor: selectedColor,
            ),
          )
        else
          _SegmentItem<T>(
            option: option,
            isSelected: option.value == selected,
            onTap: () => onChanged(option.value),
            selectedColor: selectedColor,
          ),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor ?? colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: items,
      ),
    );
  }
}

class _SegmentItem<T> extends StatelessWidget {
  const _SegmentItem({
    required this.option,
    required this.isSelected,
    required this.onTap,
    this.selectedColor,
  });

  final AppSegmentOption<T> option;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final foreground = isSelected ? colors.textPrimary : colors.textSecondary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: option.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: AnimatedContainer(
          duration: AppMotion.duration(context, AppMotion.fast),
          curve: AppMotion.emphasizedDecelerate,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? (selectedColor ?? colors.surfacePrimary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colors.textPrimary.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (option.icon != null) ...[
                Icon(option.icon, size: 15, color: foreground),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
