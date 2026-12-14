import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_strings.dart';
import '../../logic/providers.dart';
import '../../models/meal.dart';

/// Prompts the user for confirmation and deletes [meal] for the signed-in user.
/// Returns true if the meal was deleted.
Future<bool> confirmAndDeleteMeal(
  BuildContext context,
  WidgetRef ref,
  Meal meal,
) async {
  final strings = AppStrings.of(context);
  final userId = ref.read(currentUserIdProvider).value;
  if (userId == null || meal.id.isEmpty) return false;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.text('Delete meal?', 'حذف الوجبة؟')),
      content: Text(
        strings.text(
          'Remove this meal from your log and recalculate today\'s totals?',
          'هل تريد حذف هذه الوجبة وإعادة حساب إجمالي اليوم؟',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(strings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(strings.text('Delete', 'حذف')),
        ),
      ],
    ),
  );

  if (confirmed != true) return false;

  try {
    await ref.read(mealsRepositoryProvider).deleteMeal(userId, meal.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.text('Meal deleted', 'تم حذف الوجبة'))),
      );
    }
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.text(
              'Could not delete the meal. Try again.',
              'تعذّر حذف الوجبة. حاول مرة أخرى.',
            ),
          ),
        ),
      );
    }
    return false;
  }
}

Future<void> showMealDetails(BuildContext context, Meal meal) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Consumer(
        builder: (context, ref, _) {
          final strings = AppStrings.of(context);
          final date = meal.eatenAt.toLocal();
          final localizations = MaterialLocalizations.of(context);
          final totals = meal.totals;
          final userId = ref.watch(currentUserIdProvider).value;
          final canDelete = userId != null && meal.id.isNotEmpty;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .75,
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
                  if (canDelete) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () async {
                        final deleted = await confirmAndDeleteMeal(
                          context,
                          ref,
                          meal,
                        );
                        if (deleted && sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(strings.text('Delete meal', 'حذف الوجبة')),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
