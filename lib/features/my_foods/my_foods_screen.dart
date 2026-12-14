import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/text_normalize.dart';
import '../../app/app_strings.dart';
import '../../logic/providers.dart';
import '../../logic/repositories/custom_foods_repository.dart';
import '../../logic/services/recipe_builder.dart';
import '../../models/food.dart';
import '../../models/meal.dart';
import '../../models/nutrients.dart';
import '../../widgets/smart_plate_card.dart';
import 'ingredient_sheet.dart';

/// Entry card on the Reports screen.
class MyFoodsCard extends ConsumerWidget {
  const MyFoodsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final count = ref.watch(myFoodsProvider).value?.length ?? 0;
    return SmartPlateCard(
      onTap: () => Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const MyFoodsScreen())),
      child: Row(
        children: [
          const Icon(Icons.restaurant_menu_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.text('My foods and recipes', 'أكلاتي ووصفاتي'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  strings.text(
                    '$count saved · add your own food or recipe',
                    '$count محفوظة · ضيف أكلتك أو وصفتك',
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// Saves without waiting: offline, Firestore only finishes once back online.
void _save(
  BuildContext context,
  WidgetRef ref,
  Food food, {
  required String source,
  List<MealItem> ingredients = const [],
}) {
  final strings = AppStrings.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final userId = ref.read(currentUserIdProvider).value;
  if (userId == null) return;
  ref
      .read(customFoodsRepositoryProvider)
      .saveFood(
        userId,
        food,
        source: source,
        sourceName: food.nameEn,
        ingredients: ingredients,
      )
      .catchError((Object e) {
        debugPrint('Food not saved: $e');
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              strings.text(
                'Could not save. Try again.',
                'ما اتحفظش. جرّب تاني.',
              ),
            ),
          ),
        );
      });
  messenger.showSnackBar(
    SnackBar(content: Text(strings.text('Saved', 'اتحفظ'))),
  );
  Navigator.of(context).pop();
}

class MyFoodsScreen extends ConsumerWidget {
  const MyFoodsScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavedFood saved,
  ) async {
    final strings = AppStrings.of(context);
    final userId = ref.read(currentUserIdProvider).value;
    final name = saved.food.name(arabic: strings.isArabic);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(strings.text('Delete "$name"?', 'تمسح "$name"؟')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.text('Delete', 'امسح')),
          ),
        ],
      ),
    );
    if (yes != true || userId == null) return;
    // Meals already logged keep their own copy of the numbers.
    ref
        .read(customFoodsRepositoryProvider)
        .deleteFood(userId, saved.food.id)
        .catchError((Object e) => debugPrint('Food not deleted: $e'));
  }

  void _open(BuildContext context, {SavedFood? saved, bool recipe = false}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => recipe || (saved?.isRecipe ?? false)
            ? RecipeScreen(saved: saved)
            : CustomFoodScreen(saved: saved),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final state = ref.watch(myFoodsProvider);
    final foods = state.value ?? const <SavedFood>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.text('My foods and recipes', 'أكلاتي ووصفاتي')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _open(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(strings.text('Add food', 'ضيف أكلة')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _open(context, recipe: true),
                  icon: const Icon(Icons.soup_kitchen_outlined),
                  label: Text(strings.text('Add recipe', 'ضيف وصفة')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.hasError && !state.hasValue)
            Text(
              strings.text(
                'Could not load your foods.',
                'ما قدرناش نجيب أكلاتك.',
              ),
            )
          else if (state.isLoading && !state.hasValue)
            const Center(child: CircularProgressIndicator())
          else if (foods.isEmpty)
            Text(
              strings.text(
                'Nothing saved yet. After saving, choose it when you log a '
                    'meal, or write its name, e.g. "1 serving mum\'s molokhia".',
                'لسه مفيش حاجة. بعد ما تحفظ، اختارها وانت بتسجل الوجبة، '
                    'أو اكتب الاسم زي "1 حصة ملوخية ماما".',
              ),
            ),
          for (final saved in foods)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                saved.isRecipe
                    ? Icons.soup_kitchen_outlined
                    : saved.isUserMade
                    ? Icons.edit_note_rounded
                    : Icons.public_rounded,
              ),
              title: Text(saved.food.name(arabic: strings.isArabic)),
              subtitle: Text(
                '${saved.food.perServing.calories.round()} ${strings.kcal} / '
                '${saved.isRecipe ? strings.text('serving', 'حصة') : '${saved.food.servingSize.round()} ${saved.food.servingUnit}'}'
                '${saved.isUserMade ? '' : ' · ${strings.text('found online', 'من النت')}'}',
              ),
              onTap: saved.isUserMade
                  ? () => _open(context, saved: saved)
                  : null,
              trailing: IconButton(
                tooltip: strings.text('Delete', 'امسح'),
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _delete(context, ref, saved),
              ),
            ),
        ],
      ),
    );
  }
}

/// Reads a number typed with English or Arabic digits. Empty = 0.
double? _number(TextEditingController c) {
  final text = normalizeForMatching(c.text.replaceAll(',', '.')).trim();
  return text.isEmpty ? 0 : double.tryParse(text);
}

String _show(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// Add or edit a food typed in by the user.
class CustomFoodScreen extends ConsumerStatefulWidget {
  const CustomFoodScreen({this.saved, super.key});

  final SavedFood? saved;

  @override
  ConsumerState<CustomFoodScreen> createState() => _CustomFoodScreenState();
}

class _CustomFoodScreenState extends ConsumerState<CustomFoodScreen> {
  late final Food? _old = widget.saved?.food;
  late final _name = TextEditingController(text: _old?.nameAr ?? '');
  late final _amount = TextEditingController(
    text: _show(_old?.servingSize ?? 100),
  );
  late final _calories = _field(_old?.perServing.calories);
  late final _protein = _field(_old?.perServing.proteinG);
  late final _carbs = _field(_old?.perServing.carbsG);
  late final _fat = _field(_old?.perServing.fatG);
  late final _piece = _field(
    _old?.portions.where((p) => p.nameEn == 'piece').firstOrNull?.size,
  );
  late String _unit = _old?.servingUnit ?? 'g';

  static TextEditingController _field(double? v) =>
      TextEditingController(text: v == null ? '' : _show(v));

  @override
  void dispose() {
    for (final c in [
      _name,
      _amount,
      _calories,
      _protein,
      _carbs,
      _fat,
      _piece,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The food, or null with [error] set.
  (Food?, String?) _build(AppStrings strings) {
    final name = _name.text.trim();
    final amount = _number(_amount);
    final values = [_calories, _protein, _carbs, _fat].map(_number).toList();
    final piece = _number(_piece);
    if (name.isEmpty) return (null, null);
    if (amount == null || values.contains(null) || piece == null) {
      return (null, strings.text('Use numbers only.', 'اكتب أرقام بس.'));
    }
    final nutrients = Nutrients(
      calories: values[0]!,
      proteinG: values[1]!,
      carbsG: values[2]!,
      fatG: values[3]!,
    );
    if (nutrients.calories <= 0 ||
        checkCustomFood(amount: amount, nutrients: nutrients) != null ||
        piece > 2000) {
      return (
        null,
        strings.text(
          'These numbers don\'t look right. Check the label again.',
          'الأرقام دي مش منطقية. راجعها من على العبوة.',
        ),
      );
    }
    return (
      Food(
        id: _old?.id ?? newUserFoodId(),
        nameEn: name,
        nameAr: name,
        servingSize: amount,
        servingUnit: _unit,
        perServing: nutrients,
        portions: [
          if (piece > 0) Portion(nameAr: 'قطعة', nameEn: 'piece', size: piece),
        ],
      ),
      null,
    );
  }

  Widget _input(TextEditingController c, String label) => TextField(
    controller: c,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label),
    onChanged: (_) => setState(() {}),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final (food, error) = _build(strings);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _old == null
              ? strings.text('Add food', 'ضيف أكلة')
              : strings.text('Edit food', 'عدّل الأكلة'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            maxLength: 60,
            decoration: InputDecoration(
              labelText: strings.text('Name', 'الاسم'),
            ),
            onChanged: (_) => setState(() {}),
          ),
          Text(strings.text('Nutrition for', 'القيم الغذائية لكل')),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _input(_amount, strings.text('Amount', 'الكمية')),
              ),
              const SizedBox(width: 12),
              for (final unit in ['g', 'ml'])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(unit),
                    selected: _unit == unit,
                    onSelected: (_) => setState(() => _unit = unit),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _input(_calories, strings.text('Calories (kcal)', 'السعرات')),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _input(
                  _protein,
                  strings.text('Protein (g)', 'بروتين (جم)'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _input(
                  _carbs,
                  strings.text('Carbs (g)', 'كربوهيدرات (جم)'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _input(_fat, strings.text('Fat (g)', 'دهون (جم)')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _input(
            _piece,
            strings.text(
              'Weight of one piece (optional)',
              'وزن القطعة الواحدة (اختياري)',
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: food == null
                ? null
                : () => _save(context, ref, food, source: FoodSource.user),
            child: Text(strings.save),
          ),
        ],
      ),
    );
  }
}

/// Add or edit a homemade recipe.
class RecipeScreen extends ConsumerStatefulWidget {
  const RecipeScreen({this.saved, super.key});

  final SavedFood? saved;

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> {
  late final Food? _old = widget.saved?.food;
  late final _name = TextEditingController(text: _old?.nameAr ?? '');
  late final _servings = TextEditingController(
    text: _old == null
        ? '4'
        : (widget.saved!.ingredients.fold(0.0, (s, i) => s + i.amount) /
                  _old.servingSize)
              .round()
              .toString(),
  );
  late final List<MealItem> _items = [...?widget.saved?.ingredients];

  @override
  void dispose() {
    _name.dispose();
    _servings.dispose();
    super.dispose();
  }

  Food? get _food {
    final servings = _number(_servings);
    if (servings == null || servings != servings.roundToDouble()) return null;
    try {
      return buildRecipeFood(
        id: _old?.id ?? newUserFoodId(),
        name: _name.text,
        ingredients: _items,
        servings: servings.toInt(),
      );
    } on ArgumentError {
      return null;
    }
  }

  Future<void> _add() async {
    final item = await showIngredientSheet(context);
    if (item != null && mounted) setState(() => _items.add(item));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final food = _food;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _old == null
              ? strings.text('Add recipe', 'ضيف وصفة')
              : strings.text('Edit recipe', 'عدّل الوصفة'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            maxLength: 60,
            decoration: InputDecoration(
              labelText: strings.text('Recipe name', 'اسم الوصفة'),
            ),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: _servings,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: strings.text(
                'How many servings does it make?',
                'بتعمل كام حصة؟',
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(
            strings.text('Ingredients', 'المكونات'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final (i, item) in _items.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                strings.isArabic ? item.nameAr ?? item.name : item.name,
              ),
              subtitle: Text(
                '${item.amountLabel(arabic: strings.isArabic)} · '
                '${item.nutrients.calories.round()} ${strings.kcal}',
              ),
              trailing: IconButton(
                tooltip: strings.text('Remove', 'شيل'),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => setState(() => _items.removeAt(i)),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add_rounded),
              label: Text(strings.text('Add ingredient', 'ضيف مكوّن')),
            ),
          ),
          if (food != null) ...[
            const SizedBox(height: 8),
            Text(
              strings.text(
                'One serving: ${food.perServing.calories.round()} kcal, '
                    '${food.servingSize.round()} g',
                'الحصة: ${food.perServing.calories.round()} سعرة، '
                    '${food.servingSize.round()} جم',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: food == null
                ? null
                : () => _save(
                    context,
                    ref,
                    food,
                    source: FoodSource.recipe,
                    ingredients: _items,
                  ),
            child: Text(strings.save),
          ),
        ],
      ),
    );
  }
}
