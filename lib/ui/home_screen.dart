// TEMPORARY TEST SCREEN — not the real UI.
// Only exists to test logging meals and offline sync (task step 4).
// The UI owner can replace or delete this file freely; the real logic lives in
// lib/logic/ (todayMealsProvider, mealRepositoryProvider).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/providers.dart';
import '../models/meal.dart';
import '../models/nutrients.dart';

/// Today's meals + a button to log a meal. Simple on purpose, for testing.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meals = ref.watch(todayMealsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMealDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Log meal'),
      ),
      body: meals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          final total = list
              .fold(Nutrients.zero, (acc, m) => acc + m.totals)
              .calories;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '${total.round()} kcal',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('No meals logged today'))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) => _MealTile(meal: list[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showAddMealDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final kcalCtrl = TextEditingController();
    var type = MealType.lunch;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Log a meal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<MealType>(
                value: type,
                isExpanded: true,
                items: [
                  for (final t in MealType.values)
                    DropdownMenuItem(value: t, child: Text(t.name)),
                ],
                onChanged: (t) => setState(() => type = t!),
              ),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Food'),
              ),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Calories'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    final user = ref.read(authStateProvider).value;
    final kcal = double.tryParse(kcalCtrl.text.trim());
    if (ok != true ||
        user == null ||
        nameCtrl.text.trim().isEmpty ||
        kcal == null) {
      return;
    }

    final meal = Meal(
      id: '',
      type: type,
      eatenAt: DateTime.now(),
      items: [
        MealItem(
          name: nameCtrl.text.trim(),
          amount: 0,
          nutrients: Nutrients(calories: kcal),
        ),
      ],
    );

    // Not awaited on purpose — see MealRepository.addMeal.
    ref.read(mealRepositoryProvider).addMeal(user.uid, meal);
  }
}

class _MealTile extends ConsumerWidget {
  const _MealTile({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = TimeOfDay.fromDateTime(meal.eatenAt).format(context);
    return ListTile(
      leading: const Icon(Icons.restaurant_menu),
      title: Text(meal.items.map((i) => i.name).join(', ')),
      subtitle: Text('${meal.type.name} · $time'),
      trailing: Text('${meal.totals.calories.round()} kcal'),
      onLongPress: () {
        final user = ref.read(authStateProvider).value;
        if (user != null) {
          ref.read(mealRepositoryProvider).deleteMeal(user.uid, meal.id);
        }
      },
    );
  }
}
