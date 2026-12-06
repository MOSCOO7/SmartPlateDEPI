import 'package:flutter/material.dart';

import '../../app/app_strings.dart';
import '../../models/meal.dart';

Future<void> showMealDetails(BuildContext context, Meal meal) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final strings = AppStrings.of(context);
      final date = meal.eatenAt.toLocal();
      final localizations = MaterialLocalizations.of(context);
      final totals = meal.totals;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              Text(
                strings.slotLabel(meal.type.name),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                '${localizations.formatFullDate(date)} · ${TimeOfDay.fromDateTime(date).format(context)}',
              ),
              const SizedBox(height: 12),
              Text('${totals.calories.toStringAsFixed(1)} ${strings.kcal}'),
              Text(
                '${strings.protein} ${totals.proteinG.toStringAsFixed(1)} · '
                '${strings.carbs} ${totals.carbsG.toStringAsFixed(1)} · '
                '${strings.fat} ${totals.fatG.toStringAsFixed(1)} ${strings.grams}',
              ),
              for (final item in meal.items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    strings.isArabic ? item.nameAr ?? item.name : item.name,
                  ),
                  subtitle: Text(item.amountLabel(arabic: strings.isArabic)),
                  trailing: Text(
                    '${item.nutrients.calories.toStringAsFixed(1)} ${strings.kcal}',
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
