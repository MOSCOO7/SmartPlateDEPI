import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/meal_parse_result.dart';
import '../../ai/meal_parser.dart';
import '../../ai/text_normalize.dart';
import '../../app/app_strings.dart';
import '../../logic/network/api_exceptions.dart';
import '../../logic/repositories/custom_foods_repository.dart';
import '../../logic/services/daily_nutrition_service.dart';
import '../../logic/services/meal_guard_service.dart';
import '../../logic/services/meal_logging_service.dart';
import '../../logic/services/recipe_builder.dart';
import '../../models/food.dart';
import '../../models/nutrients.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/smart_plate_card.dart';
import '../../logic/meal_parser_providers.dart';
import '../../logic/providers.dart';
import '../../models/meal.dart';
import '../my_foods/ingredient_sheet.dart';

enum MealFlowMode { log, check }

class LogMealScreen extends ConsumerStatefulWidget {
  const LogMealScreen({this.initialMode = MealFlowMode.check, super.key});

  final MealFlowMode initialMode;

  @override
  ConsumerState<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends ConsumerState<LogMealScreen> {
  final _controller = TextEditingController();

  late MealFlowMode _mode;
  MealType _type = MealType.lunch;

  /// Chosen from saved meals and foods, without typing.
  List<MealItem> _picked = const [];

  /// Calculated from the typed text.
  List<MealItem> _parsed = const [];
  Meal? _pendingSave;
  bool _busy = false;
  bool _guardOpen = false;
  String? _error;
  ParsedFoodItem? _unresolvedItem;
  Food? _unresolvedFood;

  Meal? get _preview => _picked.isEmpty && _parsed.isEmpty
      ? null
      : Meal(
          id: '',
          type: _type,
          eatenAt: DateTime.now(),
          items: [..._picked, ..._parsed],
        );

  /// Typed text that is not part of the preview yet.
  bool get _hasUncalculatedText =>
      _controller.text.trim().isNotEmpty && _parsed.isEmpty;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<Food?> _confirmFood(String query, List<Food> choices) {
    if (!mounted) return Future.value(null);

    return showModalBottomSheet<Food>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final strings = AppStrings.of(context);
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(
                  strings.text(
                    'Choose a match for $query',
                    'اختر نتيجة مطابقة لـ $query',
                  ),
                ),
              ),
              for (final food in choices)
                ListTile(
                  title: Text(strings.isArabic ? food.nameAr : food.nameEn),
                  subtitle: Text(
                    '${food.servingSize} ${food.servingUnit} · ${food.perServing.calories.toStringAsFixed(1)} ${strings.kcal}',
                  ),
                  onTap: () => Navigator.pop(context, food),
                ),
            ],
          ),
        );
      },
    );
  }

  String _mealError(AppStrings strings, MealLoggingException error) {
    if (!strings.isArabic) return error.message;
    return switch (error.kind) {
      MealLoggingErrorKind.foodNotFound =>
        'الطعام غير موجود. جرّب اسماً أكثر تحديداً.',
      MealLoggingErrorKind.ambiguousFood =>
        'اختر الطعام المطابق أو اكتب اسماً أكثر تحديداً.',
      MealLoggingErrorKind.emptyMeal => 'أضف طعاماً واحداً على الأقل.',
      MealLoggingErrorKind.invalidQuantity => 'أدخل كمية صالحة لكل طعام.',
      MealLoggingErrorKind.incompatibleUnit ||
      MealLoggingErrorKind.unknownPortion =>
        'حدّد الكمية بالجرام أو الملليلتر حسب نوع الطعام.',
      MealLoggingErrorKind.invalidNutrition =>
        'تعذّر حساب القيم الغذائية لهذا الطعام.',
      MealLoggingErrorKind.notAuthenticated => 'سجّل الدخول أولاً.',
    };
  }

  Future<void> _addSaved() async {
    final items = await showSavedMealSheet(context);
    if (items == null || !mounted) return;
    setState(() {
      _picked = [..._picked, ...items];
      _pendingSave = null;
    });
  }

  Future<void> _calculate(MealParser parser) async {
    if (_busy || _controller.text.trim().isEmpty) return;

    final strings = AppStrings.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _parsed = const [];
      _pendingSave = null;
      _unresolvedItem = null;
      _unresolvedFood = null;
    });

    try {
      final result = await parser.parse(_controller.text);

      if (!mounted) return;

      if (result is MealParseError) {
        setState(() {
          _error = strings.isArabic ? result.messageAr() : result.messageEn();
          if (result.kind == MealParseErrorKind.needsAiKey) {
            final raw = (result.detail?.trim().isNotEmpty == true)
                ? result.detail!.trim()
                : _controller.text.trim();
            _unresolvedItem = ParsedFoodItem(
              food: _guessFoodName(raw),
              quantity: 1,
              unit: MealUnit.serving,
            );
          }
        });
        return;
      }

      final service = ref.read(mealLoggingServiceProvider);

      final meal = await service.buildMeal(
        parsedItems: (result as MealParsed).items,
        type: _type,
        confirmFood: _confirmFood,
      );

      if (!mounted) return;

      setState(() => _parsed = meal.items);
    } on MealLoggingException catch (error) {
      if (mounted) {
        setState(() {
          _error = _mealError(strings, error);
          if (error.kind == MealLoggingErrorKind.foodNotFound ||
              error.kind == MealLoggingErrorKind.unknownPortion) {
            _unresolvedItem = error.failedItem;
            _unresolvedFood = error.failedFood;
          }
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = strings.apiError(error));
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = strings.text(
            'Unable to calculate nutrition. Try again.',
            'تعذّر حساب القيم الغذائية. حاول مرة أخرى.',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _guardOpen = false;
        });
      }
    }
  }

  String _guessFoodName(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'^\s*\d+(?:[.,]\d+)?\s*(?:g|ml|gm|kg|جم|جرام|مل)?\s*', caseSensitive: false), '')
        .trim();
    return cleaned.isEmpty ? raw.trim() : cleaned;
  }

  Future<bool> _confirmGuard(MealGuardResult guard, AppStrings strings) async {
    if (guard.isBlocked) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(
            Icons.shield_outlined,
            color: Theme.of(dialogContext).colorScheme.error,
          ),
          title: Text(guard.title(arabic: strings.isArabic)),
          content: Text(guard.message(arabic: strings.isArabic)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(strings.text('Understood', 'حسناً')),
            ),
          ],
        ),
      );
      return false;
    }

    if (guard.isWarning) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded),
          title: Text(guard.title(arabic: strings.isArabic)),
          content: Text(guard.message(arabic: strings.isArabic)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(strings.text('Save anyway', 'حفظ على أي حال')),
            ),
          ],
        ),
      );
      return proceed == true;
    }

    return true;
  }

  Future<void> _openQuickRegisterFood() async {
    final userId = ref.read(currentUserIdProvider).asData?.value;
    if (userId == null) return;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _QuickRegisterFoodSheet(
        userId: userId,
        parsedItem: _unresolvedItem,
        existingFood: _unresolvedFood,
      ),
    );

    if (saved != true || !mounted) return;
    ref.invalidate(foodsProvider);
    ref.invalidate(mealParserProvider);
    final freshParser = await ref.read(mealParserProvider.future);
    if (!mounted) return;
    await _calculate(freshParser);
  }

  Future<void> _save() async {
    final meal = _preview;
    if (_busy || meal == null || _hasUncalculatedText) return;

    final strings = AppStrings.of(context);
    final userId = ref.read(currentUserIdProvider).asData?.value;
    if (userId == null) {
      setState(
        () => _error = strings.text(
          'Please sign in first.',
          'سجّل الدخول أولاً.',
        ),
      );
      return;
    }
    final now = DateTime.now();
    final toSave = _pendingSave ??= Meal(
      id: '${now.microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}',
      type: meal.type,
      eatenAt: now,
      items: meal.items,
      source: meal.source,
    );

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final todayMeals =
          ref.read(todayMealsProvider).asData?.value ?? const <Meal>[];
      final dailyTarget = ref.read(dailyCalorieTargetProvider).asData?.value;
      final guard = const MealGuardService().evaluate(
        meal: toSave,
        todayMeals: todayMeals,
        dailyTarget: dailyTarget,
        now: now,
      );

      if (!guard.isBlocked && !guard.isWarning) {
        // Allowed immediately without interrupting flow.
      } else {
        setState(() => _guardOpen = true);
        final allowed = await _confirmGuard(guard, strings);
        if (mounted) setState(() => _guardOpen = false);
        if (!mounted || !allowed) return;
      }

      await ref
          .read(mealLoggingServiceProvider)
          .saveMeal(userId: userId, meal: toSave);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.mealSaved)));

      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = strings.text(
            'Unable to save the meal. Try again.',
            'تعذّر حفظ الوجبة. حاول مرة أخرى.',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _guardOpen = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final parserState = ref.watch(mealParserProvider);
    final parser = parserState.asData?.value;
    final meal = _preview;
    final totals = meal?.totals;

    final check = meal == null || _mode != MealFlowMode.check
        ? null
        : ref.watch(checkBeforeYouEatProvider(meal.totals.calories));

    return PopScope(
      canPop: _pendingSave == null || !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _mode == MealFlowMode.log
                ? strings.logAMeal
                : strings.checkBeforeEating,
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppSegmented<MealFlowMode>(
              options: [
                AppSegmentOption(
                  value: MealFlowMode.log,
                  label: strings.logMeal,
                ),
                AppSegmentOption(
                  value: MealFlowMode.check,
                  label: strings.checkFirst,
                ),
              ],
              selected: _mode,
              onChanged: (value) {
                if (!_busy) setState(() => _mode = value);
              },
            ),
            const SizedBox(height: 24),
            Text(
              strings.whatEating,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _addSaved,
              icon: const Icon(Icons.bookmarks_outlined),
              label: Text(
                strings.text(
                  'Choose from saved meals and library',
                  'اختار من المحفوظ أو المكتبة',
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              enabled: !_busy,
              maxLength: maxMealDescriptionLength,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: strings.describeMeal,
                hintText: strings.text(
                  '100 g cooked rice, 150 g chicken breast',
                  '١٠٠ جم أرز مطبوخ، ١٥٠ جم صدر دجاج',
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                setState(() {
                  _parsed = const [];
                  _pendingSave = null;
                  _error = null;
                  _unresolvedItem = null;
                  _unresolvedFood = null;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MealType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: strings.mealType),
              items: MealType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(strings.slotLabel(type.name)),
                );
              }).toList(),
              onChanged: _busy
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _type = value;
                          _pendingSave = null;
                        });
                      }
                    },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed:
                  _busy || parser == null || _controller.text.trim().isEmpty
                  ? null
                  : () => _calculate(parser),
              child: Text(
                strings.text('Calculate nutrition', 'احسب القيم الغذائية'),
              ),
            ),
            if ((_busy && !_guardOpen) || parserState.isLoading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (parserState.hasError)
              TextButton(
                onPressed: () => ref.invalidate(foodsProvider),
                child: Text(
                  strings.text('Retry loading foods', 'أعد تحميل الأطعمة'),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    if (_unresolvedItem != null) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _openQuickRegisterFood,
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: Text(
                          _unresolvedFood != null
                              ? strings.text(
                                  'Set portion size for "${_unresolvedItem!.food}" & calculate',
                                  'تحديد حجم الحصة لـ "${_unresolvedItem!.food}" والحساب',
                                )
                              : strings.text(
                                  'Register "${_unresolvedItem!.food}" as new food & calculate',
                                  'تسجيل "${_unresolvedItem!.food}" في المعجم وحسابه',
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (meal != null && totals != null) ...[
              const SizedBox(height: 20),
              Text(
                strings.reviewMeal,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final (i, item) in meal.items.indexed)
                Card(
                  child: ListTile(
                    title: Text(
                      strings.isArabic ? item.nameAr ?? item.name : item.name,
                    ),
                    subtitle: Text(item.amountLabel(arabic: strings.isArabic)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${item.nutrients.calories.toStringAsFixed(1)} ${strings.kcal}',
                        ),
                        if (i < _picked.length)
                          IconButton(
                            tooltip: strings.text('Remove', 'شيل'),
                            icon: const Icon(Icons.close_rounded),
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _picked = [..._picked]..removeAt(i);
                                    _pendingSave = null;
                                  }),
                          ),
                      ],
                    ),
                  ),
                ),
              SmartPlateCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${totals.calories.toStringAsFixed(1)} ${strings.kcal}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        '${strings.protein} ${totals.proteinG.toStringAsFixed(1)} ${strings.grams}',
                      ),
                      Text(
                        '${strings.carbs} ${totals.carbsG.toStringAsFixed(1)} ${strings.grams}',
                      ),
                      Text(
                        '${strings.fat} ${totals.fatG.toStringAsFixed(1)} ${strings.grams}',
                      ),
                      if (_mode == MealFlowMode.check && check != null) ...[
                        const Divider(),
                        check.when(
                          loading: () => const CircularProgressIndicator(),
                          error: (_, _) => Text(
                            strings.text(
                              'Unable to check target',
                              'تعذّر التحقق من الهدف',
                            ),
                          ),
                          data: (result) {
                            final status = switch (result.status) {
                              MealCheckStatus.withinTarget =>
                                strings.withinTarget,
                              MealCheckStatus.overTarget => strings.overBy(
                                result.overByCalories!.ceil(),
                              ),
                              MealCheckStatus.targetNotSet => strings.text(
                                'Set a daily calorie target first.',
                                'حدّد هدف السعرات اليومي أولاً.',
                              ),
                            };
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${strings.todayAfterMeal} · ${result.projectedCalories.toStringAsFixed(1)} ${strings.kcal}',
                                ),
                                Text(
                                  status,
                                  style: TextStyle(
                                    color:
                                        result.status ==
                                            MealCheckStatus.overTarget
                                        ? Theme.of(context).colorScheme.error
                                        : null,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_hasUncalculatedText)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    strings.text(
                      'Calculate or clear the text you typed first.',
                      'احسب اللي كتبته أو امسحه الأول.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              FilledButton(
                onPressed: _busy || _hasUncalculatedText ? null : _save,
                child: Text(
                  check?.value?.status == MealCheckStatus.overTarget
                      ? strings.saveAnyway
                      : strings.saveMeal,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(strings.valuesEstimates, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _QuickRegisterFoodSheet extends ConsumerStatefulWidget {
  const _QuickRegisterFoodSheet({
    required this.userId,
    this.parsedItem,
    this.existingFood,
  });

  final String userId;
  final ParsedFoodItem? parsedItem;
  final Food? existingFood;

  @override
  ConsumerState<_QuickRegisterFoodSheet> createState() =>
      _QuickRegisterFoodSheetState();
}

class _QuickRegisterFoodSheetState
    extends ConsumerState<_QuickRegisterFoodSheet> {
  late final _name = TextEditingController(
    text: widget.existingFood?.nameAr.isNotEmpty == true
        ? widget.existingFood!.nameAr
        : (widget.parsedItem?.food ?? ''),
  );
  late final _servingSize = TextEditingController(
    text: _fmt(widget.existingFood?.servingSize ?? 100),
  );
  late final _calories = TextEditingController(
    text: widget.existingFood != null
        ? _fmt(widget.existingFood!.perServing.calories)
        : '',
  );
  late final _protein = TextEditingController(
    text: widget.existingFood != null
        ? _fmt(widget.existingFood!.perServing.proteinG)
        : '0',
  );
  late final _carbs = TextEditingController(
    text: widget.existingFood != null
        ? _fmt(widget.existingFood!.perServing.carbsG)
        : '0',
  );
  late final _fat = TextEditingController(
    text: widget.existingFood != null
        ? _fmt(widget.existingFood!.perServing.fatG)
        : '0',
  );
  late final _portionSize = TextEditingController(text: '100');

  late String _unit = widget.existingFood?.servingUnit ?? 'g';
  bool _saving = false;
  String? _error;

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  bool get _needsNamedPortion {
    final unit = widget.parsedItem?.unit;
    return unit != null &&
        !unit.isWeightOrVolume &&
        unit != MealUnit.serving;
  }

  @override
  void dispose() {
    _name.dispose();
    _servingSize.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    _portionSize.dispose();
    super.dispose();
  }

  double? _parseNum(TextEditingController c, {double? fallback}) {
    final normalized = normalizeForMatching(c.text.replaceAll(',', '.')).trim();
    if (normalized.isEmpty) return fallback;
    return double.tryParse(normalized);
  }

  Future<void> _submit() async {
    if (_saving) return;
    final strings = AppStrings.of(context);
    final foodName = _name.text.trim();
    final amount = _parseNum(_servingSize);
    final kcal = _parseNum(_calories);
    final p = _parseNum(_protein, fallback: 0);
    final c = _parseNum(_carbs, fallback: 0);
    final f = _parseNum(_fat, fallback: 0);

    if (foodName.isEmpty ||
        amount == null ||
        kcal == null ||
        p == null ||
        c == null ||
        f == null) {
      setState(() {
        _error = strings.text(
          'Enter food name, serving amount, and calories.',
          'أدخل اسم الطعام والكمية والسعرات.',
        );
      });
      return;
    }

    final nutrients = Nutrients(
      calories: kcal,
      proteinG: p,
      carbsG: c,
      fatG: f,
    );
    final check = checkCustomFood(amount: amount, nutrients: nutrients);
    if (check != null) {
      setState(() {
        _error = strings.text(
          check,
          'تأكد أن القيم الغذائية منطقية وموجبة.',
        );
      });
      return;
    }

    final portions = List<Portion>.from(widget.existingFood?.portions ?? const []);
    if (_needsNamedPortion) {
      final pSize = _parseNum(_portionSize);
      if (pSize == null || pSize <= 0 || pSize > 2000) {
        setState(() {
          _error = strings.text(
            'Enter a valid weight for 1 ${widget.parsedItem!.unit.name}.',
            'أدخل وزناً صالحاً للحصة.',
          );
        });
        return;
      }
      final unitName = widget.parsedItem!.unit.name;
      portions.removeWhere((p) => p.nameEn.toLowerCase() == unitName);
      portions.add(Portion(nameAr: unitName, nameEn: unitName, size: pSize));
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final id = normalizeArabic(foodName.toLowerCase())
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll('/', '_');

    final food = Food(
      id: widget.existingFood?.id ?? 'custom_$id',
      nameEn: widget.existingFood?.nameEn.isNotEmpty == true
          ? widget.existingFood!.nameEn
          : foodName,
      nameAr: foodName,
      servingSize: amount,
      servingUnit: _unit,
      perServing: nutrients,
      portions: portions,
    );

    try {
      await ref.read(customFoodsRepositoryProvider).saveFood(
            widget.userId,
            food,
            source: FoodSource.user,
            sourceName: food.nameEn,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = strings.text(
            'Could not save food. Try again.',
            'تعذّر حفظ الطعام. حاول مرة أخرى.',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text(
                  'Register new food to dictionary',
                  'تسجيل طعام جديد في المعجم',
                ),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                strings.text(
                  'Saved to your personal dictionary so SmartPlate recognizes it automatically next time.',
                  'يُحفظ في معجمك الشخصي ليتعرف عليه البرنامج تلقائياً في المرات القادمة.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _name,
                decoration: InputDecoration(
                  labelText: strings.text('Food name', 'اسم الطعام'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _servingSize,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: strings.text('Serving size', 'حجم الحصة'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _unit,
                    items: const [
                      DropdownMenuItem(value: 'g', child: Text('g')),
                      DropdownMenuItem(value: 'ml', child: Text('ml')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _unit = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _calories,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: strings.kcal,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _protein,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: strings.protein,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _carbs,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: strings.carbs,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _fat,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: strings.fat,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              if (_needsNamedPortion) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _portionSize,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: strings.text(
                      'Weight of 1 ${widget.parsedItem!.unit.name} ($_unit)',
                      'وزن ١ ${widget.parsedItem!.unit.name} ($_unit)',
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(
                  _saving
                      ? strings.text('Saving...', 'جاري الحفظ...')
                      : strings.text('Save & calculate', 'حفظ وحساب الوجبة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
