import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/text_normalize.dart';
import '../../app/app_strings.dart';
import '../../logic/providers.dart';
import '../../models/food.dart';
import '../../models/meal.dart';

/// Lets the user choose a food and an amount. Returns null if closed.
Future<MealItem?> showIngredientSheet(BuildContext context) =>
    showModalBottomSheet<MealItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _IngredientSheet(),
    );

class _IngredientSheet extends ConsumerStatefulWidget {
  const _IngredientSheet();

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
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.5,
      child: Column(
        children: [
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: strings.text('Search foods', 'ابحث عن طعام'),
              prefixIcon: const Icon(Icons.search_rounded),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: foods.length,
              itemBuilder: (context, i) => ListTile(
                title: Text(foods[i].name(arabic: strings.isArabic)),
                onTap: () => _select(foods[i]),
              ),
            ),
          ),
        ],
      ),
    );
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
            onPressed: item == null ? null : () => Navigator.pop(context, item),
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
