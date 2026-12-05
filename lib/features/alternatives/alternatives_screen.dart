import 'package:flutter/material.dart';

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/smart_plate_card.dart';

class AlternativesScreen extends StatefulWidget {
  const AlternativesScreen({required this.onOpenMeal, super.key});

  final VoidCallback onOpenMeal;

  @override
  State<AlternativesScreen> createState() => _AlternativesScreenState();
}

class _AlternativesScreenState extends State<AlternativesScreen> {
  String _tab = 'swaps';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 700;
    final horizontal = wide ? 28.0 : 20.0;

    final items = _tab == 'swaps' ? _swapItems(strings) : _recipeItems(strings);

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(
        horizontal,
        AppSpacing.md,
        horizontal,
        wide ? AppSpacing.xxl : AppSpacing.xxl + 88,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(eyebrow: strings.swapsTitle, title: strings.swaps),
              const SizedBox(height: AppSpacing.xl),
              AppSegmented<String>(
                expanded: true,
                options: [
                  AppSegmentOption(value: 'swaps', label: strings.snackSwaps),
                  AppSegmentOption(
                    value: 'recipes',
                    label: strings.lighterRecipes,
                  ),
                ],
                selected: _tab,
                onChanged: (value) => setState(() => _tab = value),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.statusOnTrackBackground,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      size: 20,
                      color: colors.statusOnTrackForeground,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        strings.preferencesApplied,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.statusOnTrackForeground,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoColumn = constraints.maxWidth >= 760;
                  if (!twoColumn) {
                    return Column(
                      children: [
                        for (final item in items) ...[
                          _SuggestionCard(item: item),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            for (var i = 0; i < items.length; i += 2) ...[
                              _SuggestionCard(item: items[i]),
                              const SizedBox(height: AppSpacing.md),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          children: [
                            for (var i = 1; i < items.length; i += 2) ...[
                              _SuggestionCard(item: items[i]),
                              const SizedBox(height: AppSpacing.md),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppChrome.forest,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.browseLighterOptions,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: SmartPlateColors.onForestPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      strings.previewNotConnected,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: SmartPlateColors.onForestSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: widget.onOpenMeal,
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: Text(strings.logAMeal),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                strings.demoNotice,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_Suggestion> _swapItems(AppStrings strings) => [
    _Suggestion(
      icon: Icons.cookie_outlined,
      title: strings.swapExampleTitle,
      body: strings.swapExampleBody,
      savings: strings.savings(120),
      accent: _Accent.mint,
    ),
    _Suggestion(
      icon: Icons.local_drink_outlined,
      title: strings.swapSodaTitle,
      body: strings.swapSodaBody,
      savings: strings.savings(140),
      accent: _Accent.peach,
    ),
    _Suggestion(
      icon: Icons.bakery_dining_outlined,
      title: strings.swapBreadTitle,
      body: strings.swapBreadBody,
      savings: strings.savings(60),
      accent: _Accent.mint,
    ),
    _Suggestion(
      icon: Icons.icecream_outlined,
      title: strings.swapExampleTitle,
      body: strings.swapExampleBody,
      savings: strings.savings(80),
      accent: _Accent.peach,
    ),
  ];

  List<_Suggestion> _recipeItems(AppStrings strings) => [
    _Suggestion(
      icon: Icons.soup_kitchen_outlined,
      title: strings.recipeExampleTitle,
      body: strings.recipeExampleBody,
      savings: strings.savings(210),
      accent: _Accent.mint,
    ),
    _Suggestion(
      icon: Icons.egg_alt_outlined,
      title: strings.recipeFulTitle,
      body: strings.recipeFulBody,
      savings: strings.savings(150),
      accent: _Accent.peach,
    ),
    _Suggestion(
      icon: Icons.set_meal_outlined,
      title: strings.recipeChickenTitle,
      body: strings.recipeChickenBody,
      savings: strings.savings(180),
      accent: _Accent.mint,
    ),
  ];
}

enum _Accent { mint, peach }

class _Suggestion {
  const _Suggestion({
    required this.icon,
    required this.title,
    required this.body,
    required this.savings,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String body;
  final String savings;
  final _Accent accent;
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.item});

  final _Suggestion item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final mint = item.accent == _Accent.mint;
    final iconBackground = mint
        ? colors.statusOnTrackBackground
        : colors.statusOverTargetBackground;
    final iconColor = mint
        ? colors.statusOnTrackForeground
        : colors.statusOverTargetForeground;

    return SmartPlateCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(item.icon, size: 22, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.body,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  item.savings,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: iconColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: colors.textTertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
