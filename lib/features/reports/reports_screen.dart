import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/providers.dart';

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../app/number_format.dart';
import '../../data/mock_smartplate_data.dart';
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
    this.userName,
    this.onUserNameChanged,
    this.onEditProfile,
    super.key,
  });

  final Locale locale;
  final AppAppearanceMode appearanceMode;
  final ValueChanged<Locale> onLocaleChanged;
  final ValueChanged<AppAppearanceMode> onAppearanceModeChanged;
  final String? userName;
  final ValueChanged<String>? onUserNameChanged;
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
          child: const Text('Retry loading reports'),
        ),
      );
    }

    if (profileState.isLoading || reportState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final profile = profileState.value;
    final report = reportState.requireValue;
    final target = report.target;

    final name = profile?.displayName ?? 'User';

    final proteinEnergy = report.totals.proteinG * 4;
    final carbsEnergy = report.totals.carbsG * 4;
    final fatEnergy = report.totals.fatG * 9;

    final macroEnergy = proteinEnergy + carbsEnergy + fatEnergy;

    final proteinPercent = macroEnergy > 0
        ? (proteinEnergy / macroEnergy * 100).round()
        : 0;

    final carbsPercent = macroEnergy > 0
        ? (carbsEnergy / macroEnergy * 100).round()
        : 0;

    final fatPercent = macroEnergy > 0
        ? 100 - proteinPercent - carbsPercent
        : 0;

    final macros = MockMacroSplit(
      proteinPercent: proteinPercent,
      carbsPercent: carbsPercent,
      fatPercent: fatPercent,
      calories: report.totals.calories.round(),
    );

    final overview = MockWeeklyOverview(
      averageCalories: report.averageDailyCalories.round(),
      targetCalories: target?.round() ?? 0,
      underTarget: 0,
      daysOnTrack: report.daysWithinTarget ?? 0,
      totalDays: report.totalDays,
      points: report.entries.map((entry) {
        final label = '${entry.date.day}/${entry.date.month}';

        return MockChartPoint(
          labelEn: label,
          labelAr: label,
          calories: entry.calories.round(),
        );
      }).toList(),
    );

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
                strings.targetLine(formatThousands(overview.targetCalories)),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          WeeklyBarChart(
            target: overview.targetCalories,
            targetLabel: strings.targetLine(
              formatThousands(overview.targetCalories),
            ),
            highlightIndex: overview.points.length - 1,
            points: [
              for (final point in overview.points)
                ChartPoint(
                  label: point.label(strings.isArabic),
                  value: point.calories,
                ),
            ],
          ),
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
                ? 'Not recorded'
                : '${profile!.weightKg} kg',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text('Weight history is not available yet.'),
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
                proteinPercent: macros.proteinPercent,
                carbsPercent: macros.carbsPercent,
                fatPercent: macros.fatPercent,
                size: 92,
                centerText: '${macros.calories}',
                centerSubtext: strings.kcal,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  children: [
                    _MacroLegendRow(
                      label: strings.protein,
                      percent: macros.proteinPercent,
                      color: colors.protein,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MacroLegendRow(
                      label: strings.carbs,
                      percent: macros.carbsPercent,
                      color: colors.carbs,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MacroLegendRow(
                      label: strings.fat,
                      percent: macros.fatPercent,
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
              PageHeader(
                eyebrow: _range == 'week' ? 'Last 7 days' : 'Last 30 days',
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
                    Text('Goal: ${profile?.goal?.name ?? "Not set"}'),
                    Text(
                      target == null
                          ? 'Calorie target not set'
                          : 'Daily target: ${target.round()} kcal',
                    ),
                    Text(
                      'Restrictions: ${profile?.restrictions.join(", ") ?? ""}',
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
                              strings.dailyAverage,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.textTertiary),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${formatThousands(overview.averageCalories)} ${strings.kcal}',
                              style: AppTypography.tabular(
                                Theme.of(context).textTheme.headlineMedium!
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${report.loggedDays} logged days',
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
                              target == null
                                  ? 'Not set'
                                  : '${overview.daysOnTrack} / ${report.loggedDays}',
                              style: AppTypography.tabular(
                                Theme.of(context).textTheme.headlineMedium!
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                for (
                                  var i = 0;
                                  i < overview.totalDays && i < 7;
                                  i++
                                )
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsetsDirectional.only(
                                      end: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: i < overview.daysOnTrack
                                          ? AppChrome.mint
                                          : colors.progressTrack,
                                    ),
                                  ),
                              ],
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
              _SettingsRow(
                icon: Icons.key_outlined,
                title: strings.aiKeyByok,
                subtitle: strings.aiKeyNotSet,
              ),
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

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return SmartPlateCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.surfaceSecondary,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(icon, size: 20, color: colors.textAccent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
