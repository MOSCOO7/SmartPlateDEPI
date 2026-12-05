import 'package:flutter/material.dart';

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../app/number_format.dart';
import '../../data/mock_smartplate_data.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/smart_plate_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({required this.onOpenMeal, super.key});

  final VoidCallback onOpenMeal;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _range = 'day';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(MockMealEntry meal, bool isArabic) {
    if (_query.trim().isEmpty) return true;
    final haystack =
        '${meal.description(isArabic)} ${meal.slotKey} ${meal.time}'
            .toLowerCase();
    return haystack.contains(_query.trim().toLowerCase());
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

    final visibleDays = [
      for (final day in MockSmartPlateData.historyDays)
        MockDayLog(
          dateLabelEn: day.dateLabelEn,
          dateLabelAr: day.dateLabelAr,
          totalCalories: day.totalCalories,
          meals: day.meals
              .where((meal) => _matches(meal, strings.isArabic))
              .toList(),
        ),
    ].where((day) => day.meals.isNotEmpty).toList();

    return RefreshIndicator(
      onRefresh: () async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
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
                  eyebrow: strings.thisWeekMeals(14),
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
                    _DaySection(
                      day: visibleDays[index],
                      strings: strings,
                      onOpenMeal: widget.onOpenMeal,
                    ),
                    if (index < visibleDays.length - 1)
                      const SizedBox(height: AppSpacing.xl),
                  ],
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
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.day,
    required this.strings,
    required this.onOpenMeal,
  });

  final MockDayLog day;
  final AppStrings strings;
  final VoidCallback onOpenMeal;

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
                day.dateLabel(strings.isArabic),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
            final meal = day.meals[index];
            if (!meal.logged) {
              return _MissingMealCard(
                label: strings.slotLabel(meal.slotKey),
                action: strings.addDinner,
                onTap: onOpenMeal,
              );
            }
            return _HistoryMealCard(meal: meal, strings: strings);
          },
        ),
      ],
    );
  }
}

class _HistoryMealCard extends StatelessWidget {
  const _HistoryMealCard({required this.meal, required this.strings});

  final MockMealEntry meal;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return SmartPlateCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.slotLabel(meal.slotKey),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (meal.time.isNotEmpty)
                Text(
                  meal.time,
                  style: AppTypography.tabular(
                    Theme.of(context).textTheme.labelSmall!.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Text(
              meal.description(strings.isArabic),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatThousands(meal.calories)} ${strings.kcal}',
            style: AppTypography.tabular(
              Theme.of(
                context,
              ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'P${meal.proteinG} · C${meal.carbsG} · F${meal.fatG}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.tabular(
              Theme.of(context).textTheme.labelSmall!.copyWith(
                color: colors.textTertiary,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingMealCard extends StatelessWidget {
  const _MissingMealCard({
    required this.label,
    required this.action,
    required this.onTap,
  });

  final String label;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Material(
      color: colors.statusOnTrackBackground,
      borderRadius: BorderRadius.circular(AppRadii.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.statusOnTrackForeground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 19,
                    color: colors.statusOnTrackForeground,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      action,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.statusOnTrackForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
