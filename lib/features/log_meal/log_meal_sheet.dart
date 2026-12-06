import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/meal_parse_result.dart';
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

  Future<void> _calculate() async {
    if (_busy || _controller.text.trim().isEmpty) return;

    setState(() {
      _busy = true;
      _error = null;
      _preview = null;
    });

    try {
      final parser = await ref.read(mealParserProvider.future);
      final result = await parser.parse(_controller.text);

      if (!mounted) return;

      if (result is! MealParsed) {
        setState(() {
          _error =
              'Could not understand this meal. Try specifying food and grams.';
        });
        return;
      }

      final service = ref.read(mealLoggingServiceProvider);

      final meal = await service.buildMeal(
        parsedItems: result.items,
        type: _type,
      );

      if (!mounted) return;

      setState(() => _preview = meal);
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _save() async {
    final meal = _preview;
    if (_busy || meal == null) return;

    final userId = ref.read(currentUserIdProvider).value;

    if (userId == null) {
      setState(() => _error = 'Please sign in first.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await ref
          .read(mealLoggingServiceProvider)
          .saveMeal(userId: userId, meal: meal);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Meal saved successfully')));

      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = _preview;
    final totals = meal?.totals;

    final check = meal == null
        ? null
        : ref.watch(checkBeforeYouEatProvider(meal.totals.calories));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _mode == MealFlowMode.log ? 'Log a meal' : 'Check before you eat',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<MealFlowMode>(
            segments: const [
              ButtonSegment(value: MealFlowMode.log, label: Text('Log meal')),
              ButtonSegment(
                value: MealFlowMode.check,
                label: Text('Check first'),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: _busy
                ? null
                : (value) {
                    setState(() => _mode = value.first);
                  },
          ),
          const SizedBox(height: 24),
          Text(
            'What are you eating?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            enabled: !_busy,
            maxLength: 300,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: '100 g cooked rice, 150 g chicken breast',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) {
              setState(() {
                _preview = null;
                _error = null;
              });
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<MealType>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Meal type'),
            items: MealType.values.map((type) {
              return DropdownMenuItem(value: type, child: Text(type.name));
            }).toList(),
            onChanged: _busy
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        _type = value;
                        _preview = null;
                      });
                    }
                  },
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy || _controller.text.trim().isEmpty
                ? null
                : _calculate,
            child: const Text('Calculate nutrition'),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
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
            Text('Meal preview', style: Theme.of(context).textTheme.titleLarge),
            for (final item in meal.items)
              Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text('${item.amount} ${item.unit}'),
                  trailing: Text('${item.nutrients.calories.round()} kcal'),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${totals.calories.round()} kcal',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text('Protein: ${totals.proteinG.toStringAsFixed(1)} g'),
                    Text('Carbs: ${totals.carbsG.toStringAsFixed(1)} g'),
                    Text('Fat: ${totals.fatG.toStringAsFixed(1)} g'),
                    if (_mode == MealFlowMode.check && check != null) ...[
                      const Divider(),
                      check.when(
                        loading: () => const CircularProgressIndicator(),
                        error: (_, _) => const Text('Unable to check target'),
                        data: (result) => Text(
                          result.message,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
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
                _mode == MealFlowMode.check ? 'Save anyway' : 'Save meal',
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Nutrition values are estimates.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
