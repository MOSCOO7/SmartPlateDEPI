import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/wellness_advisor.dart';
import '../../logic/api_key_controller.dart';
import '../../logic/providers.dart';
import '../../widgets/smart_plate_card.dart';

class AlternativesScreen extends ConsumerStatefulWidget {
  const AlternativesScreen({required this.onOpenMeal, super.key});

  final VoidCallback onOpenMeal;

  @override
  ConsumerState<AlternativesScreen> createState() => _AlternativesScreenState();
}

class _AlternativesScreenState extends ConsumerState<AlternativesScreen> {
  final _controller = TextEditingController();

  AdviceKind _kind = AdviceKind.snackSwap;
  WellnessAdvice? _advice;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_busy) return;

    final profile = ref.read(profileProvider).value;

    if (profile == null) {
      setState(() => _error = 'Complete your profile first.');
      return;
    }

    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    setState(() {
      _busy = true;
      _error = null;
      _advice = null;
    });

    try {
      final hasKey = await ref.read(hasAiKeyProvider.future);

      if (!mounted) return;

      if (!hasKey) {
        setState(() {
          _error = 'Add your Gemini API key in Settings first.';
        });
        return;
      }

      final advice = await ref
          .read(wellnessAdvisorProvider)
          .getAdvice(
            _kind,
            profile: profile,
            arabic: arabic,
            request: _controller.text.trim(),
          );

      if (mounted) {
        setState(() => _advice = advice);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error =
              'Unable to generate advice. Check your API key and connection.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final advice = _advice;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Text(
          'Healthy alternatives',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        SegmentedButton<AdviceKind>(
          segments: const [
            ButtonSegment(value: AdviceKind.snackSwap, label: Text('Swaps')),
            ButtonSegment(value: AdviceKind.recipe, label: Text('Recipes')),
            ButtonSegment(value: AdviceKind.dailyTip, label: Text('Tips')),
          ],
          selected: {_kind},
          onSelectionChanged: _busy
              ? null
              : (value) {
                  setState(() {
                    _kind = value.first;
                    _advice = null;
                    _error = null;
                  });
                },
        ),
        const SizedBox(height: 20),
        SmartPlateCard(
          child: Text(
            'Dietary preferences: '
            '${profile?.restrictions.join(", ") ?? "Not set"}',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          enabled: !_busy,
          maxLength: 300,
          maxLines: 3,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: _kind == AdviceKind.snackSwap
                ? 'What snack would you like to replace?'
                : 'What would you like help with?',
          ),
          onChanged: (_) {
            setState(() {
              _advice = null;
              _error = null;
            });
          },
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _busy ? null : _generate,
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Generate suggestion'),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_error != null)
          Padding(padding: const EdgeInsets.all(12), child: Text(_error!)),
        if (advice != null) ...[
          const SizedBox(height: 20),
          SmartPlateCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (advice.title.isNotEmpty)
                  Text(
                    advice.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                const SizedBox(height: 8),
                Text(advice.text),
                if (advice.ingredients.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Ingredients'),
                  for (final ingredient in advice.ingredients)
                    Text('- $ingredient'),
                ],
                if (advice.steps.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Instructions'),
                  for (var i = 0; i < advice.steps.length; i++)
                    Text('${i + 1}. ${advice.steps[i]}'),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: widget.onOpenMeal,
          child: const Text('Log a meal'),
        ),
        const SizedBox(height: 12),
        const Text(
          'General wellness suggestions, not medical advice.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
