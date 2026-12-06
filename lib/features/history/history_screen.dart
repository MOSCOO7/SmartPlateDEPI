import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/providers.dart';

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../app/number_format.dart';
import '../../models/meal.dart';
import '../../models/food.dart';
import '../log_meal/meal_details_sheet.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/smart_plate_card.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _range = 'day';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(Meal meal, AppStrings strings) {
    final query = normalizeArabic(_query.trim().toLowerCase());
    if (query.isEmpty) return true;
    final names = [
      strings.slotLabel(meal.type.name),
      meal.type.name,
      for (final item in meal.items) ...[
        item.name,
        if (item.nameAr != null) item.nameAr!,
      ],
    ];
    return names.any(
      (name) => normalizeArabic(name.toLowerCase()).contains(query),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 700;
    final horizontal = wide ? 28.0 : 20.0;

    final search = TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: (value) => setState(() => _query = value),
      decoration: InputDecoration(
        hintText: strings.searchByFood,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        isDense: true,
        contentPadding: const EdgeInsetsDirectional.symmetric(vertical: 14),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: strings.close,
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
      ),
    );

    final rangeToggle = AppSegmented<String>(
      options: [
        AppSegmentOption(value: 'day', label: strings.day),
        AppSegmentOption(value: 'week', label: strings.week),
      ],
      selected: _range,
      onChanged: (value) => setState(() => _range = value),
    );

    final end = ref.watch(reportDateProvider);
    final start = DateTime(
      end.year,
      end.month,
      end.day - (_range == 'week' ? 6 : 0),
    );

    final provider = mealsForRangeProvider((start: start, end: end));

    final state = ref.watch(provider);

    if (state.hasError) {
      return Center(
        child: FilledButton(
          onPressed: () => ref.invalidate(provider),
          child: Text(strings.text('Retry loading history', 'أعد تحميل السجل')),
        ),
      );
    }

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final records = state.requireValue;
    final visibleDays =
        <({DateTime date, int totalCalories, List<Meal> meals})>[];

    for (var offset = 0; offset < (_range == 'week' ? 7 : 1); offset++) {
      final date = DateTime(end.year, end.month, end.day - offset);

      final dailyMeals = records.where((meal) {
        final eaten = meal.eatenAt.toLocal();
        return eaten.year == date.year &&
            eaten.month == date.month &&
            eaten.day == date.day;
      }).toList();

      final entries = dailyMeals
          .where((meal) => _matches(meal, strings))
          .toList();
      if (entries.isEmpty) continue;

      visibleDays.add((
        date: date,
        totalCalories: dailyMeals
            .fold<double>(0, (sum, meal) => sum + meal.totals.calories)
            .round(),
        meals: entries,
      ));
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(provider);
        try {
          await ref.read(provider.future);
        } catch (_) {
          // The provider error is shown with a retry action.
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                PageHeader(
                  eyebrow: strings.mealsLogged(records.length),
                  title: strings.history,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (wide)
                  Row(
                    children: [
                      Expanded(child: search),
                      const SizedBox(width: AppSpacing.md),
                      rangeToggle,
                    ],
                  )
                else ...[
                  search,
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: rangeToggle,
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                if (visibleDays.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxxl,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 38,
                          color: colors.textTertiary,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          strings.noMealsFound,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  )
                else
                  for (var index = 0; index < visibleDays.length; index++) ...[
                    _DaySection(day: visibleDays[index], strings: strings),
                    if (index < visibleDays.length - 1)
                      const SizedBox(height: AppSpacing.xl),
                  ],
                const SizedBox(height: AppSpacing.lg),
                Text(
                  strings.isArabic ? 'سجل وجباتك' : 'Your meal history',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textTertiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({required this.day, required this.strings});

  final ({DateTime date, int totalCalories, List<Meal> meals}) day;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 980
        ? 4
        : width >= 620
        ? 3
        : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                MaterialLocalizations.of(context).formatFullDate(day.date),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${formatThousands(day.totalCalories)} ${strings.kcal}',
              style: AppTypography.tabular(
                Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: day.meals.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            mainAxisExtent: 162,
          ),
          itemBuilder: (context, index) {
            return _HistoryMealCard(meal: day.meals[index], strings: strings);
          },
        ),
      ],
    );
  }
}

class _HistoryMealCard extends StatelessWidget {
  const _HistoryMealCard({required this.meal, required this.strings});

  final Meal meal;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final time = TimeOfDay.fromDateTime(meal.eatenAt.toLocal()).format(context);
    final totals = meal.totals;
    return SmartPlateCard(
      onTap: () => showMealDetails(context, meal),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.slotLabel(meal.type.name),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                time,
                style: AppTypography.tabular(
                  Theme.of(context).textTheme.labelSmall!
                      .copyWith(color: colors.textTertiary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Text(
              meal.items
                  .map(
                    (item) =>
                        strings.isArabic ? item.nameAr ?? item.name : item.name,
                  )
                  .join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textSecondary, height: 1.4),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatThousands(totals.calories)} ${strings.kcal}',
            style: AppTypography.tabular(
              Theme.of(context).textTheme.labelLarge!
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${strings.protein} ${totals.proteinG.round()} · ${strings.carbs} ${totals.carbsG.round()} · ${strings.fat} ${totals.fatG.round()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.tabular(
              Theme.of(context).textTheme.labelSmall!
                  .copyWith(color: colors.textTertiary, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
