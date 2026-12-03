import 'package:flutter/material.dart';

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/smart_plate_card.dart';

/// S01 — Onboarding & Setup (3-step layout foundation).
///
/// Pure UI scaffold ready for Riverpod/Firebase profile wiring (`m08`).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    required this.locale,
    required this.initialName,
    required this.onLocaleChanged,
    required this.onComplete,
    super.key,
  });

  final Locale locale;
  final String initialName;
  final ValueChanged<Locale> onLocaleChanged;
  final ValueChanged<String> onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _acceptedDisclaimer = false;
  String _sex = 'female';
  String _activity = 'light';
  String _goal = 'lose';
  final Set<String> _restrictions = {'low_sugar'};
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step -= 1);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: _step > 0
                        ? IconButton(
                            tooltip: strings.backAction,
                            onPressed: _back,
                            icon: const Icon(Icons.arrow_back_rounded),
                          )
                        : null,
                  ),
                  const Spacer(),
                  AppSegmented<String>(
                    options: const [
                      AppSegmentOption(value: 'en', label: 'EN'),
                      AppSegmentOption(value: 'ar', label: 'العربية'),
                    ],
                    selected: widget.locale.languageCode,
                    onChanged: (value) => widget.onLocaleChanged(Locale(value)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.xl,
                      AppSpacing.md,
                      AppSpacing.xl,
                      AppSpacing.xxl,
                    ),
                    children: [
                      EyebrowLabel(strings.stepOf(_step + 1, 3)),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: (_step + 1) / 3,
                          minHeight: 6,
                          color: AppChrome.mint,
                          backgroundColor: colors.progressTrack,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (_step == 0) _buildStepOne(context, strings, colors),
                      if (_step == 1) _buildStepTwo(context, strings, colors),
                      if (_step == 2) _buildStepThree(context, strings, colors),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepOne(
    BuildContext context,
    AppStrings strings,
    SmartPlateColors colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BrandLogo(height: 30),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.appSlogan,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.textTertiary,
            fontWeight: FontWeight.w600,
            letterSpacing: strings.isArabic ? 0 : 0.8,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          strings.onboardingWelcome,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.onboardingSubtitle,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.xl),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: strings.yourName,
            hintText: strings.nameHint,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SmartPlateCard(
          color: colors.statusOverTargetBackground,
          borderColor: Colors.transparent,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _acceptedDisclaimer,
                onChanged: (value) =>
                    setState(() => _acceptedDisclaimer = value ?? false),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.wellnessDisclaimer,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.statusOverTargetForeground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      strings.iUnderstand,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.statusOverTargetForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          strings.isArabic ? 'البيانات الأساسية' : 'Body profile',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSegmented<String>(
          expanded: true,
          options: [
            AppSegmentOption(
              value: 'female',
              label: strings.isArabic ? 'أنثى' : 'Female',
            ),
            AppSegmentOption(
              value: 'male',
              label: strings.isArabic ? 'ذكر' : 'Male',
            ),
          ],
          selected: _sex,
          onChanged: (value) => setState(() => _sex = value),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.isArabic ? 'العمر' : 'Age',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.isArabic ? 'الطول (سم)' : 'Height (cm)',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.isArabic ? 'الوزن (كجم)' : 'Weight (kg)',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.isArabic
                      ? 'الوزن المستهدف'
                      : 'Target (kg)',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed:
              _acceptedDisclaimer && _nameController.text.trim().isNotEmpty
              ? () => setState(() => _step = 1)
              : null,
          child: Text(strings.continueAction),
        ),
      ],
    );
  }

  Widget _buildStepTwo(
    BuildContext context,
    AppStrings strings,
    SmartPlateColors colors,
  ) {
    final activities = [
      ('light', strings.isArabic ? 'نشاط خفيف' : 'Lightly active'),
      ('moderate', strings.isArabic ? 'نشاط متوسط' : 'Moderately active'),
      ('active', strings.isArabic ? 'نشاط عالٍ' : 'Very active'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.activityGoal,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final item in activities) ...[
          _SelectableRow(
            label: item.$2,
            selected: _activity == item.$1,
            onTap: () => setState(() => _activity = item.$1),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          strings.isArabic ? 'هدفك' : 'Your goal',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSegmented<String>(
          expanded: true,
          options: [
            AppSegmentOption(
              value: 'lose',
              label: strings.isArabic ? 'إنقاص' : 'Lose',
            ),
            AppSegmentOption(
              value: 'maintain',
              label: strings.isArabic ? 'تثبيت' : 'Maintain',
            ),
            AppSegmentOption(
              value: 'gain',
              label: strings.isArabic ? 'زيادة' : 'Gain',
            ),
          ],
          selected: _goal,
          onChanged: (value) => setState(() => _goal = value),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: () => setState(() => _step = 2),
          child: Text(strings.continueAction),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.demoNotice,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }

  Widget _buildStepThree(
    BuildContext context,
    AppStrings strings,
    SmartPlateColors colors,
  ) {
    final options = [
      ('lactose_free', strings.isArabic ? 'خالي من اللاكتوز' : 'Lactose-free'),
      ('low_sugar', strings.isArabic ? 'قليل السكر' : 'Low sugar'),
      ('vegetarian', strings.isArabic ? 'نباتي' : 'Vegetarian'),
      ('gluten_free', strings.isArabic ? 'خالي من الجلوتين' : 'Gluten-free'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.dailyPreferences,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.preferencesApplied,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final opt in options)
              FilterChip(
                label: Text(opt.$2),
                selected: _restrictions.contains(opt.$1),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _restrictions.add(opt.$1);
                    } else {
                      _restrictions.remove(opt.$1);
                    }
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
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
                strings.planPreview,
                style: AppTypography.eyebrow(
                  color: AppChrome.mutedOnForest,
                  languageCode: Localizations.localeOf(context).languageCode,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _PreviewStat(
                      label: strings.dailyTarget,
                      value: '1,535 ${strings.kcal}',
                    ),
                  ),
                  Expanded(
                    child: _PreviewStat(label: strings.protein, value: '95 g'),
                  ),
                  Expanded(
                    child: _PreviewStat(label: strings.carbs, value: '175 g'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: () => widget.onComplete(_nameController.text.trim()),
          child: Text(strings.startSmartPlate),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.generalWellnessDisclaimer,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }
}

class _SelectableRow extends StatelessWidget {
  const _SelectableRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Material(
      color: colors.surfacePrimary,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(
              color: selected ? AppChrome.mint : colors.borderSubtle,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 21,
                color: selected ? AppChrome.mint : colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  const _PreviewStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: SmartPlateColors.onForestSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.tabular(
            Theme.of(context).textTheme.titleMedium!.copyWith(
              color: SmartPlateColors.onForestPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
