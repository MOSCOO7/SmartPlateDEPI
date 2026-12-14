import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/text_normalize.dart';
import '../../app/app_strings.dart';
import '../../logic/providers.dart';
import '../../logic/repositories/custom_foods_repository.dart';
import '../../models/food.dart';
import '../../models/meal.dart';

/// Lets the user choose a food and an amount. Returns null if closed.
Future<MealItem?> showIngredientSheet(BuildContext context) async =>
    (await _showSheet(context, forMeal: false))?.first;

/// Lets the user log without typing: a recent meal, one of their saved foods
/// or recipes, or any food in the library. Returns null if closed.
Future<List<MealItem>?> showSavedMealSheet(BuildContext context) =>
    _showSheet(context, forMeal: true);

Future<List<MealItem>?> _showSheet(
  BuildContext context, {
  required bool forMeal,
}) => showModalBottomSheet<List<MealItem>>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _IngredientSheet(forMeal: forMeal),
);

class _IngredientSheet extends ConsumerStatefulWidget {
  const _IngredientSheet({required this.forMeal});

  /// Also shows recent meals, and puts the user's own foods first.
  final bool forMeal;

  @override
  ConsumerState<_IngredientSheet> createState() => _IngredientSheetState();
}

class _IngredientSheetState extends ConsumerState<_IngredientSheet> {
  Food? _food;
  Portion? _portion;
  final _quantity = TextEditingController(text: '1');
  String _query = '';

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  void _select(Food food) => setState(() {
    _food = food;
    _portion = food.portionChoices.first;
  });

  MealItem? get _item {
    // Also accepts Arabic digits.
    final quantity = double.tryParse(
      normalizeForMatching(_quantity.text.replaceAll(',', '.')),
    );
    final food = _food;
    final max = _portion == null ? 3000 : 50;
    if (food == null || quantity == null || quantity <= 0 || quantity > max) {
      return null;
    }
    return MealItem.fromFood(food, quantity: quantity, portion: _portion);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: _food == null ? _chooseFood(strings) : _chooseAmount(strings),
    );
  }

  Widget _chooseFood(AppStrings strings) {
    final foods = (ref.watch(foodsProvider).value ?? const <Food>[])
        .where((f) => f.matches(_query))
        .toList();
    final rows = widget.forMeal
        ? _mealRows(strings, foods)
        : [for (final food in foods) _foodTile(strings, food)];
    return SizedBox(
      height:
          MediaQuery.sizeOf(context).height * (widget.forMeal ? 0.7 : 0.5),
      child: Column(
        children: [
          TextField(
            autofocus: !widget.forMeal,
            decoration: InputDecoration(
              hintText: strings.text('Search foods', 'ابحث عن طعام'),
              prefixIcon: const Icon(Icons.search_rounded),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          Expanded(
            child: rows.isEmpty
                ? Center(child: Text(strings.text('No results', 'مفيش نتايج')))
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) => rows[i],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _foodTile(AppStrings strings, Food food, {IconData? icon}) => ListTile(
    leading: icon == null ? null : Icon(icon),
    title: Text(food.name(arabic: strings.isArabic)),
    subtitle: widget.forMeal
        ? Text(
            '${food.perServing.calories.round()} ${strings.kcal} / '
            '${food.servingSize.round()} ${food.servingUnit}',
          )
        : null,
    onTap: () => _select(food),
  );

  /// Recent meals, then the user's own foods, then the shared library.
  List<Widget> _mealRows(AppStrings strings, List<Food> foods) {
    final query = normalizeArabic(_query.trim().toLowerCase());
    final meals = ref
        .watch(recentMealsProvider)
        .where(
          (meal) => meal.items.any(
            (item) =>
                item.name.toLowerCase().contains(query) ||
                normalizeArabic(item.nameAr ?? '').contains(query),
          ),
        );
    final recipes = {
      for (final saved in ref.watch(myFoodsProvider).value ?? const <SavedFood>[])
        saved.food.id: saved.isRecipe,
    };
    final own = foods.where((f) => recipes.containsKey(f.id));
    final library = foods.where((f) => !recipes.containsKey(f.id));

    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );

    return [
      if (meals.isNotEmpty) header(strings.text('Recent meals', 'آخر وجباتك')),
      for (final meal in meals)
        ListTile(
          leading: const Icon(Icons.history_rounded),
          title: Text(
            meal.items
                .map((i) => strings.isArabic ? i.nameAr ?? i.name : i.name)
                .join(strings.isArabic ? '، ' : ', '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${strings.slotLabel(meal.type.name)} · '
            '${meal.totals.calories.round()} ${strings.kcal}',
          ),
          onTap: () => Navigator.pop(context, meal.items),
        ),
      if (own.isNotEmpty)
        header(strings.text('My foods and recipes', 'أكلاتي ووصفاتي')),
      for (final food in own)
        _foodTile(
          strings,
          food,
          icon: recipes[food.id]!
              ? Icons.soup_kitchen_rounded
              : Icons.bookmark_rounded,
        ),
      if (library.isNotEmpty)
        header(strings.text('Food library', 'مكتبة الأكل')),
      for (final food in library) _foodTile(strings, food),
    ];
  }

  Widget _chooseAmount(AppStrings strings) {
    final food = _food!;
    final item = _item;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            food.name(arabic: strings.isArabic),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in food.portionChoices)
                ChoiceChip(
                  label: Text(
                    '${p.name(arabic: strings.isArabic)} '
                    '(${p.size.round()} ${food.servingUnit})',
                  ),
                  selected: _portion?.nameEn == p.nameEn,
                  onSelected: (_) => setState(() => _portion = p),
                ),
              ChoiceChip(
                label: Text(food.servingUnit),
                selected: _portion == null,
                onSelected: (_) => setState(() => _portion = null),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: strings.text('Amount', 'الكمية'),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: item == null ? null : () => Navigator.pop(context, [item]),
            child: Text(
              item == null
                  ? strings.text('Add', 'أضف')
                  : '${strings.text('Add', 'أضف')} · '
                        '${item.nutrients.calories.round()} ${strings.kcal}',
            ),
          ),
        ],
      ),
    );
  }
}
