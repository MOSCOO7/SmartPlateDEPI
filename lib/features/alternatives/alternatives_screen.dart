import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/wellness_advisor.dart';
import '../../app/app_strings.dart';
import '../../logic/network/api_exceptions.dart';
import '../../widgets/app_segmented.dart';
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

    final strings = AppStrings.of(context);
    final profile = ref.read(profileProvider).asData?.value;

    if (profile == null) {
      setState(
        () => _error = strings.text(
          'Complete your profile first.',
          'أكمل ملفك الشخصي أولاً.',
        ),
      );
      return;
    }

    final arabic = strings.isArabic;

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
          _error = strings.text(
            'Add your Gemini API key in Settings first.',
            'أضف مفتاح Gemini في الإعدادات أولاً.',
          );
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
        setState(() {
          if (advice.stop == null) {
            _advice = advice;
          } else {
            _error = advice.text;
          }
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = strings.apiError(error));
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = strings.text(
            'Unable to generate advice. Try again.',
            'تعذّر توليد الاقتراح. حاول مجدداً.',
          );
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
    final strings = AppStrings.of(context);
    final profile = ref.watch(profileProvider).asData?.value;
    final advice = _advice;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        PageHeader(title: strings.swapsTitle, eyebrow: strings.swaps),
        const SizedBox(height: 20),
        AppSegmented<AdviceKind>(
          options: [
            AppSegmentOption(
              value: AdviceKind.snackSwap,
              label: strings.snackSwaps,
            ),
            AppSegmentOption(
              value: AdviceKind.recipe,
              label: strings.lighterRecipes,
            ),
            AppSegmentOption(
              value: AdviceKind.dailyTip,
              label: strings.text('Tips', 'نصائح'),
            ),
          ],
          selected: _kind,
          expanded: true,
          onChanged: (value) {
            if (_busy) return;
            setState(() {
              _kind = value;
              _advice = null;
              _error = null;
            });
          },
        ),
        const SizedBox(height: 20),
        if (profile?.restrictions.isNotEmpty == true) ...[
          SmartPlateCard(
            child: Text(
              profile!.restrictions.map(strings.restrictionLabel).join(', '),
            ),
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _controller,
          enabled: !_busy,
          maxLength: 300,
          maxLines: 3,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: _kind == AdviceKind.snackSwap
                ? strings.text(
                    'What snack would you like to replace?',
                    'ما الوجبة الخفيفة التي تريد استبدالها؟',
                  )
                : strings.text(
                    'What would you like help with?',
                    'بماذا تريد المساعدة؟',
                  ),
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
          label: Text(strings.text('Generate suggestion', 'اقترح خياراً')),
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
                  Text(strings.text('Ingredients', 'المكوّنات')),
                  for (final ingredient in advice.ingredients)
                    Text('- $ingredient'),
                ],
                if (advice.steps.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(strings.text('Instructions', 'طريقة التحضير')),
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
          child: Text(strings.logAMeal),
        ),
        const SizedBox(height: 12),
        Text(strings.generalWellnessDisclaimer, textAlign: TextAlign.center),
      ],
    );
  }
}
