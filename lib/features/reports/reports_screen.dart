import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/providers.dart';
import '../my_foods/my_foods_screen.dart';
import '../settings/api_key_settings_card.dart';

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../app/number_format.dart';
import '../../logic/services/nutrition_reports_service.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/charts.dart';
import '../../widgets/smart_plate_card.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({
    required this.locale,
    required this.appearanceMode,
    required this.onLocaleChanged,
    required this.onAppearanceModeChanged,
    this.onSignOut,
    this.onEditProfile,
    super.key,
  });

  final Locale locale;
  final AppAppearanceMode appearanceMode;
  final ValueChanged<Locale> onLocaleChanged;
  final ValueChanged<AppAppearanceMode> onAppearanceModeChanged;
  final VoidCallback? onSignOut;
  final VoidCallback? onEditProfile;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _range = 'week';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 700;
    final horizontal = wide ? 28.0 : 20.0;

    final profileState = ref.watch(profileProvider);

    final reportState = _range == 'week'
        ? ref.watch(weeklyReportProvider)
        : ref.watch(monthlyReportProvider);

    if (profileState.hasError || reportState.hasError) {
      return Center(
        child: FilledButton(
          onPressed: () {
            ref.invalidate(profileProvider);
            ref.invalidate(weeklyReportProvider);
            ref.invalidate(monthlyReportProvider);
          },
          child: Text(
            strings.text('Retry loading reports', 'أعد تحميل التقارير'),
          ),
        ),
      );
    }

    if (profileState.isLoading || reportState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final profile = profileState.value;
    final report = reportState.requireValue;
    final target = report.target;

    final name = profile?.displayName ?? strings.text('User', 'المستخدم');
    final macroEnergy = [
      report.totals.proteinG * 4,
      report.totals.carbsG * 4,
      report.totals.fatG * 9,
    ];
    final totalEnergy = macroEnergy.fold<double>(
      0,
      (sum, energy) => sum + energy,
    );
    final percentages = [0, 0, 0];
    if (totalEnergy > 0) {
      final shares = macroEnergy
          .map((energy) => energy / totalEnergy * 100)
          .toList();
      final remainderOrder = [0, 1, 2];
      for (final i in remainderOrder) {
        percentages[i] = shares[i].floor();
      }
      remainderOrder.sort((a, b) {
        final byRemainder = (shares[b] - percentages[b]).compareTo(
          shares[a] - percentages[a],
        );
        return byRemainder == 0 ? a.compareTo(b) : byRemainder;
      });
      final remaining = 100 - percentages.reduce((a, b) => a + b);
      for (var i = 0; i < remaining; i++) {
        percentages[remainderOrder[i]]++;
      }
    }
    final dateFormat = MaterialLocalizations.of(context);
    final average = report.averageLoggedCalories;
    final daysAboveTarget = report.daysAboveTarget;
    final daysWithinTarget = report.daysWithinTarget;
    final trend = switch (report.trend) {
      ReportTrend.improving => strings.text(
        'Logged days are closer to target',
        'الأيام المسجلة أقرب إلى الهدف',
      ),
      ReportTrend.worsening => strings.text(
        'Logged days are farther from target',
        'الأيام المسجلة أبعد عن الهدف',
      ),
      ReportTrend.stable => strings.text(
        'Logged-day trend is stable',
        'اتجاه الأيام المسجلة مستقر',
      ),
      ReportTrend.insufficientData => strings.text(
        'Insufficient data for a trend',
        'البيانات غير كافية لتحديد الاتجاه',
      ),
    };

    final chartCard = SmartPlateCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.caloriesPerDay,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                target == null
                    ? strings.notSet
                    : strings.targetLine(formatThousands(target)),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          WeeklyBarChart(
            key: ValueKey(_range),
            target: target?.round(),
            targetLabel: target == null
                ? strings.notSet
                : strings.targetLine(formatThousands(target)),
            unloggedLabel: strings.text(
              'No meals logged',
              'لا توجد وجبات مسجلة',
            ),
            highlightIndex: report.entries.length - 1,
            points: [
              for (final entry in report.entries)
                ChartPoint(
                  label: dateFormat.formatShortDate(entry.date),
                  axisLabel: dateFormat.formatDecimal(entry.date.day),
                  value: entry.chartY?.round(),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            strings.text(
              'Gaps indicate days without meal logs.',
              'تشير الفراغات إلى أيام بلا وجبات مسجّلة.',
            ),
          ),
          Text(trend),
        ],
      ),
    );

    final weightCard = SmartPlateCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.weight, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Text(
            profile?.weightKg == null
                ? strings.text('Not recorded', 'غير مسجّل')
                : '${profile!.weightKg} ${strings.text('kg', 'كجم')}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if (profile?.targetWeightKg case final targetWeight?)
            Text(
              '${strings.text('Target weight', 'الوزن المستهدف')} '
              '${targetWeight.toStringAsFixed(1)} ${strings.text('kg', 'كجم')}',
            ),
        ],
      ),
    );
    final macroCard = SmartPlateCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.macroSplit,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              MacroDonut(
                proteinPercent: percentages[0],
                carbsPercent: percentages[1],
                fatPercent: percentages[2],
                size: 92,
                centerText: '${report.totals.calories.round()}',
                centerSubtext: strings.kcal,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  children: [
                    _MacroLegendRow(
                      label: strings.protein,
                      percent: percentages[0],
                      color: colors.protein,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MacroLegendRow(
                      label: strings.carbs,
                      percent: percentages[1],
                      color: colors.carbs,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MacroLegendRow(
                      label: strings.fat,
                      percent: percentages[2],
                      color: colors.fat,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final meals = mealsForRangeProvider((
      start: report.startDate,
      end: report.endDate,
    ));
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(meals);
        try {
          await ref.read(meals.future);
        } catch (_) {
          // The report renders provider errors with a retry action.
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
                  eyebrow:
                      '${dateFormat.formatShortDate(report.startDate)} – ${dateFormat.formatShortDate(report.endDate)}',
                  title: strings.reports,
                  trailing: widget.onEditProfile == null
                      ? null
                      : TextButton.icon(
                          onPressed: widget.onEditProfile,
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: Text(strings.edit),
                        ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SmartPlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(switch (profile?.goal?.name) {
                        'lose' => strings.loseWeight,
                        'maintain' => strings.text(
                          'Maintain weight',
                          'الحفاظ على الوزن',
                        ),
                        'gain' => strings.text('Gain weight', 'زيادة الوزن'),
                        _ => strings.notSet,
                      }),
                      Text(
                        target == null
                            ? strings.text(
                                'Calorie target not set',
                                'هدف السعرات غير محدد',
                              )
                            : strings.kcalPerDay(formatThousands(target)),
                      ),
                      if (profile?.restrictions.isNotEmpty == true)
                        Text(
                          profile!.restrictions
                              .map(strings.restrictionLabel)
                              .join(', '),
                        ),
                      if (widget.onSignOut != null)
                        TextButton.icon(
                          onPressed: widget.onSignOut,
                          icon: const Icon(Icons.logout),
                          label: Text(strings.signOut),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppSegmented<String>(
                    options: [
                      AppSegmentOption(value: 'week', label: strings.week),
                      AppSegmentOption(value: 'month', label: strings.month),
                    ],
                    selected: _range,
                    onChanged: (value) => setState(() => _range = value),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SmartPlateCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.text(
                                  'Average on logged days',
                                  'متوسط الأيام المسجّلة',
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.textTertiary),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                average == null
                                    ? '—'
                                    : '${formatThousands(average)} ${strings.kcal}',
                                style: AppTypography.tabular(
                                  Theme.of(context).textTheme.headlineMedium!
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                strings.text(
                                  '${report.loggedDays} of ${report.totalDays} days logged',
                                  'تم تسجيل ${report.loggedDays} من ${report.totalDays} أيام',
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colors.statusOnTrackForeground,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: SmartPlateCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.withinTarget,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.textTertiary),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                daysWithinTarget == null ||
                                        report.loggedDays == 0
                                    ? '—'
                                    : '$daysWithinTarget / ${report.loggedDays}',
                                style: AppTypography.tabular(
                                  Theme.of(context).textTheme.headlineMedium!
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              if (daysAboveTarget != null &&
                                  report.loggedDays > 0)
                                Text(
                                  strings.text(
                                    '$daysAboveTarget days above target',
                                    '$daysAboveTarget أيام فوق الهدف',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                chartCard,
                const SizedBox(height: AppSpacing.md),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: weightCard),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: macroCard),
                    ],
                  )
                else ...[
                  weightCard,
                  const SizedBox(height: AppSpacing.md),
                  macroCard,
                ],
                const SizedBox(height: AppSpacing.xxl),
                SectionHeading(strings.settings),
                const SizedBox(height: AppSpacing.md),
                SmartPlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.language,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppSegmented<String>(
                        expanded: true,
                        options: const [
                          AppSegmentOption(value: 'en', label: 'English'),
                          AppSegmentOption(value: 'ar', label: 'العربية'),
                        ],
                        selected: widget.locale.languageCode,
                        onChanged: (value) =>
                            widget.onLocaleChanged(Locale(value)),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        strings.appearance,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppSegmented<AppAppearanceMode>(
                        expanded: true,
                        options: [
                          AppSegmentOption(
                            value: AppAppearanceMode.light,
                            label: strings.light,
                          ),
                          AppSegmentOption(
                            value: AppAppearanceMode.dark,
                            label: strings.dark,
                          ),
                          AppSegmentOption(
                            value: AppAppearanceMode.oled,
                            label: strings.oled,
                          ),
                          AppSegmentOption(
                            value: AppAppearanceMode.system,
                            label: strings.system,
                          ),
                        ],
                        selected: widget.appearanceMode,
                        onChanged: widget.onAppearanceModeChanged,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const MyFoodsCard(),
                const SizedBox(height: AppSpacing.md),
                const ApiKeySettingsCard(),
                const SizedBox(height: AppSpacing.lg),
                const Center(child: BrandLogo(height: 26)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  strings.appSlogan,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.textTertiary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: strings.isArabic ? 0 : 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MacroLegendRow extends StatelessWidget {
  const _MacroLegendRow({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Text(
          '$percent%',
          style: AppTypography.tabular(
            Theme.of(context).textTheme.labelLarge!
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
