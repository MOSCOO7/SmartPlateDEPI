import 'package:flutter/material.dart';

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../app/number_format.dart';
import '../../data/mock_smartplate_data.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/charts.dart';
import '../../widgets/smart_plate_card.dart';

class ReportsScreen extends StatefulWidget {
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
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _range = 'week';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 700;
    final horizontal = wide ? 28.0 : 20.0;

    final profile = MockSmartPlateData.profile;
    final overview = MockSmartPlateData.weeklyOverview;
    final weight = MockSmartPlateData.weightSummary;
    final macros = MockSmartPlateData.macroSplit;

    final chartCard = SmartPlateCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.caloriesPerDay,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                strings.targetLine(formatThousands(overview.targetCalories)),
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: colors.textTertiary),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.weight,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colors.statusOnTrackBackground,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '${weight.changeKg > 0 ? '+' : ''}${formatKg(weight.changeKg)} kg',
                  style: AppTypography.tabular(
                    Theme.of(context).textTheme.labelSmall!.copyWith(
                      color: colors.statusOnTrackForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${formatKg(weight.currentKg)} kg',
                style: AppTypography.tabular(
                  Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          WeightSparkline(values: weight.points),
          const SizedBox(height: AppSpacing.xs),
          Text(
            strings.toGoal(formatKg(weight.toGoalKg)),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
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
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
                eyebrow: strings.reportsPeriod,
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
              _ProfileCard(
                strings: strings,
                profile: profile,
                userName: widget.userName,
                onUserNameChanged: widget.onUserNameChanged,
                onEditProfile: widget.onEditProfile,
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
                              strings.underTarget(overview.underTarget),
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
                              '${overview.daysOnTrack} ${strings.ofDays(overview.totalDays)}',
                              style: AppTypography.tabular(
                                Theme.of(context).textTheme.headlineMedium!
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                for (var i = 0; i < overview.totalDays; i++)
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.strings,
    required this.profile,
    this.userName,
    this.onUserNameChanged,
    this.onEditProfile,
  });

  final AppStrings strings;
  final MockUserProfile profile;
  final String? userName;
  final ValueChanged<String>? onUserNameChanged;
  final VoidCallback? onEditProfile;

  Future<void> _editName(BuildContext context) async {
    final initial = userName?.trim().isNotEmpty == true
        ? userName!.trim()
        : profile.name(strings.isArabic);
    var editedName = initial;
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.yourName),
          content: TextFormField(
            initialValue: initial,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(hintText: strings.nameHint),
            onChanged: (value) => editedName = value,
            onFieldSubmitted: (value) => Navigator.pop(context, value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, editedName.trim()),
              child: Text(strings.save),
            ),
          ],
        );
      },
    );
    if (result == null) return;
    final trimmed = result.trim();
    if (trimmed.isEmpty) return;
    onUserNameChanged?.call(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final displayName = userName?.trim().isNotEmpty == true
        ? userName!.trim()
        : profile.name(strings.isArabic);
    final initial = displayName.characters.first.toUpperCase();
    return SmartPlateCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppChrome.mint,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppChrome.forest,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatKg(profile.weightKg)} → '
                      '${formatKg(profile.goalWeightKg)} kg',
                      style: AppTypography.tabular(
                        Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onUserNameChanged != null)
                OutlinedButton(
                  onPressed: () => _editName(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                    ),
                  ),
                  child: Text(strings.edit),
                )
              else if (onEditProfile != null)
                OutlinedButton(
                  onPressed: onEditProfile,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                    ),
                  ),
                  child: Text(strings.edit),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              TagChip(
                label:
                    '${profile.goal(strings.isArabic)} · '
                    '${strings.kcalPerDay(formatThousands(profile.targetCalories))}',
                background: colors.surfaceSecondary,
                foreground: colors.textPrimary,
              ),
              TagChip(
                label: profile.restriction(strings.isArabic),
                background: colors.statusOnTrackBackground,
                foreground: colors.statusOnTrackForeground,
              ),
            ],
          ),
        ],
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
            Theme.of(
              context,
            ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w700),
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
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
