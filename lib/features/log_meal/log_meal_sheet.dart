import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/meal_parse_result.dart';
import '../../ai/meal_parser.dart';
import '../../app/app_strings.dart';
import '../../logic/network/api_exceptions.dart';
import '../../logic/services/daily_nutrition_service.dart';
import '../../logic/services/meal_logging_service.dart';
import '../../models/food.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/smart_plate_card.dart';
import '../../logic/meal_parser_providers.dart';
import '../../logic/providers.dart';
import '../../models/meal.dart';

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

  Meal? _preview;
  Meal? _pendingSave;
  bool _busy = false;
  String? _error;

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

  Future<void> _calculate(MealParser parser) async {
    if (_busy || _controller.text.trim().isEmpty) return;

    final strings = AppStrings.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _preview = null;
      _pendingSave = null;
    });

    try {
      final result = await parser.parse(_controller.text);

      if (!mounted) return;

      if (result is MealParseError) {
        setState(
          () => _error = strings.isArabic
              ? result.messageAr()
              : result.messageEn(),
        );
        return;
      }

      final service = ref.read(mealLoggingServiceProvider);

      final meal = await service.buildMeal(
        parsedItems: (result as MealParsed).items,
        type: _type,
        confirmFood: _confirmFood,
      );

      if (!mounted) return;

      setState(() => _preview = meal);
    } on MealLoggingException catch (error) {
      if (mounted) setState(() => _error = _mealError(strings, error));
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = strings.apiError(error));
    } catch (_) {
      if (mounted)
        setState(
          () => _error = strings.text(
            'Unable to calculate nutrition. Try again.',
            'تعذّر حساب القيم الغذائية. حاول مرة أخرى.',
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _save() async {
    final meal = _preview;
    if (_busy || meal == null) return;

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
      await ref
          .read(mealLoggingServiceProvider)
          .saveMeal(userId: userId, meal: toSave);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.mealSaved)));

      Navigator.of(context).pop();
    } catch (_) {
      if (mounted)
        setState(
          () => _error = strings.text(
            'Unable to save the meal. Try again.',
            'تعذّر حفظ الوجبة. حاول مرة أخرى.',
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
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
                  _preview = null;
                  _pendingSave = null;
                  _error = null;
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
                          _preview = null;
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
            if (_busy || parserState.isLoading)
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
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (meal != null && totals != null) ...[
              const SizedBox(height: 20),
              Text(
                strings.reviewMeal,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final item in meal.items)
                Card(
                  child: ListTile(
                    title: Text(
                      strings.isArabic ? item.nameAr ?? item.name : item.name,
                    ),
                    subtitle: Text(item.amountLabel(arabic: strings.isArabic)),
                    trailing: Text(
                      '${item.nutrients.calories.toStringAsFixed(1)} ${strings.kcal}',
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
              FilledButton(
                onPressed: _busy ? null : _save,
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
