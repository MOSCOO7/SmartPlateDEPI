import 'package:flutter/material.dart';

import '../../logic/calculator.dart' as calc;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/providers.dart';
import '../../models/user_profile.dart' as model;

import '../../app/app_strings.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../widgets/app_segmented.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/smart_plate_card.dart';

/// S01 — Onboarding & Setup (3-step layout foundation).
///
/// Pure UI scaffold ready for Riverpod/Firebase profile wiring (`m08`).
class OnboardingScreen extends ConsumerStatefulWidget {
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
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _saving = false;
  bool _acceptedDisclaimer = false;
  String _sex = 'female';
  String _activity = 'light';
  String _goal = 'lose';
  final Set<String> _restrictions = {};
  late final TextEditingController _nameController;
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  bool get _validBodyProfile {
    final age = int.tryParse(_ageController.text.trim());
    final height = double.tryParse(_heightController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());

    return age != null &&
        age >= 18 &&
        age <= 120 &&
        height != null &&
        height.isFinite &&
        height > 0 &&
        weight != null &&
        weight.isFinite &&
        weight > 0;
  }

  int get _calorieTarget {
    final sex = _sex == 'male' ? calc.Sex.male : calc.Sex.female;

    final bmr = calc.calculateBmr(
      sex: sex,
      weightKg: double.parse(_weightController.text.trim()),
      heightCm: double.parse(_heightController.text.trim()),
      age: int.parse(_ageController.text.trim()),
    );

    final burn = calc.calculateDailyBurn(
      bmr: bmr,
      activity: calc.ActivityLevel.values.byName(_activity),
    );

    return calc.calculateCalorieTarget(
      dailyBurn: burn,
      goal: calc.Goal.values.byName(_goal),
      sex: sex,
    );
  }

  Future<void> _saveProfile() async {
    if (_saving) return;

    final userId = ref.read(currentUserIdProvider).value;

    if (userId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please sign in first.')));
      return;
    }

    setState(() => _saving = true);

    try {
      final existing = await ref
          .read(profileRepositoryProvider)
          .getProfile(userId);

      final age = int.parse(_ageController.text.trim());
      final now = DateTime.now();

      final profile = model.UserProfile(
        id: userId,
        displayName: _nameController.text.trim(),
        email: existing?.email,
        photoUrl: existing?.photoUrl,
        sex: _sex,
        birthDate: DateTime(now.year - age, now.month, now.day),
        heightCm: double.parse(_heightController.text.trim()),
        weightKg: double.parse(_weightController.text.trim()),
        activityLevel: model.ActivityLevel.values.byName(_activity),
        goal: model.Goal.values.byName(_goal),
        dailyCalorieTarget: _calorieTarget.toDouble(),
        restrictions: _restrictions
            .map((value) => value == 'low_sugar' ? 'less_sugar' : value)
            .toList(),
      );

      if (!mounted) return;

      await ref.read(profileRepositoryProvider).saveProfile(profile);

      if (!mounted) return;

      widget.onComplete(profile.displayName!);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save profile. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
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
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.statusOverTargetForeground),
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
                controller: _ageController,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.isArabic ? 'العمر' : 'Age',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                controller: _heightController,
                onChanged: (_) => setState(() {}),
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
                controller: _weightController,
                onChanged: (_) => setState(() {}),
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
              _acceptedDisclaimer &&
                  _nameController.text.trim().isNotEmpty &&
                  _validBodyProfile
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
          onPressed: () {
            try {
              final target = _calorieTarget;
              if (target > 0) {
                setState(() => _step = 2);
              }
            } catch (_) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please check your body measurements.'),
                ),
              );
            }
          },
          child: Text(strings.continueAction),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.demoNotice,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textTertiary),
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
                      value: '$_calorieTarget ${strings.kcal}',
                    ),
                  ),
                  Expanded(
                    child: _PreviewStat(label: strings.protein, value: '-'),
                  ),
                  Expanded(
                    child: _PreviewStat(label: strings.carbs, value: '-'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: _saving ? null : _saveProfile,
          child: _saving
              ? const CircularProgressIndicator()
              : Text(strings.startSmartPlate),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.generalWellnessDisclaimer,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textTertiary),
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
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: SmartPlateColors.onForestSecondary),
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
