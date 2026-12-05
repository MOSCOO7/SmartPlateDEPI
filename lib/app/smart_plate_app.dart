import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/providers.dart';
import '../ui/login_screen.dart';
import '../ui/home_screen.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/alternatives/alternatives_screen.dart';
import '../features/history/history_screen.dart';
import '../features/log_meal/log_meal_sheet.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/today/today_screen.dart';
import '../widgets/app_nav.dart';
import '../widgets/brand_logo.dart';
import 'app_motion.dart';
import 'app_strings.dart';
import 'app_theme.dart';

class SmartPlateApp extends ConsumerStatefulWidget {
  const SmartPlateApp({
    this.showOnboardingInitially = true,
    this.showSplashInitially = true,
    this.initialTabIndex = 0,
    this.initialMealFlow,
    super.key,
  });

  final bool showOnboardingInitially;
  final bool showSplashInitially;
  final int initialTabIndex;
  final MealFlowMode? initialMealFlow;

  @override
  ConsumerState<SmartPlateApp> createState() => _SmartPlateAppState();
}

class _SmartPlateAppState extends ConsumerState<SmartPlateApp> {
  Locale _locale = const Locale('en');
  AppAppearanceMode _appearanceMode = AppAppearanceMode.system;
  late bool _showSplash = widget.showSplashInitially;
  late bool _showOnboarding = widget.showOnboardingInitially;
  String _userName = '';

  Widget _buildAuthenticatedHome() {
    final auth = ref.watch(authStateProvider);

    return auth.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          const Scaffold(body: Center(child: Text('Unable to authenticate.'))),
      data: (user) {
        if (user == null) return const LoginScreen();

        final profile = ref.watch(profileProvider);

        return profile.when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => ref.invalidate(profileProvider),
                child: const Text('Retry loading profile'),
              ),
            ),
          ),
          data: (value) {
            final target = value?.dailyCalorieTarget;

            if (target == null || !target.isFinite || target <= 0) {
              return OnboardingScreen(
                key: ValueKey(user.uid),
                locale: _locale,
                initialName: value?.displayName ?? user.displayName ?? '',
                onLocaleChanged: (locale) {
                  setState(() => _locale = locale);
                },
                onComplete: (_) {
                  ref.invalidate(profileProvider);
                },
              );
            }

            return const HomeScreen();
          },
        );
      },
    );
  }

  ThemeMode get _themeMode => switch (_appearanceMode) {
    AppAppearanceMode.light => ThemeMode.light,
    AppAppearanceMode.dark || AppAppearanceMode.oled => ThemeMode.dark,
    AppAppearanceMode.system => ThemeMode.system,
  };

  @override
  Widget build(BuildContext context) {
    final lang = _locale.languageCode;

    return MaterialApp(
      title: 'SmartPlate',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light(languageCode: lang),
      darkTheme: _appearanceMode == AppAppearanceMode.oled
          ? AppTheme.oled(languageCode: lang)
          : AppTheme.dark(languageCode: lang),
      themeMode: _themeMode,
      themeAnimationDuration: AppMotion.base,
      themeAnimationCurve: AppMotion.emphasized,
      home: _showSplash
          ? SplashScreen(onFinished: () => setState(() => _showSplash = false))
          : _buildAuthenticatedHome(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({
    required this.locale,
    required this.appearanceMode,
    required this.userName,
    required this.onLocaleChanged,
    required this.onAppearanceModeChanged,
    required this.onEditProfile,
    this.initialTabIndex = 0,
    this.initialMealFlow,
  });

  final Locale locale;
  final AppAppearanceMode appearanceMode;
  final String userName;
  final int initialTabIndex;
  final MealFlowMode? initialMealFlow;
  final ValueChanged<Locale> onLocaleChanged;
  final ValueChanged<AppAppearanceMode> onAppearanceModeChanged;
  final ValueChanged<String> onEditProfile;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  late int _selectedIndex = widget.initialTabIndex.clamp(0, 3);
  late String _userName = widget.userName;

  @override
  void initState() {
    super.initState();
    final flow = widget.initialMealFlow;
    if (flow != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openMealFlow(flow);
      });
    }
  }

  List<AppNavItem> _navItems(AppStrings strings) => [
    AppNavItem(
      label: strings.today,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavItem(
      label: strings.history,
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
    ),
    AppNavItem(
      label: strings.swaps,
      icon: Icons.swap_horiz_rounded,
      selectedIcon: Icons.swap_horiz_rounded,
    ),
    AppNavItem(
      label: strings.reports,
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart_rounded,
    ),
  ];

  Future<void> _openMealFlow(MealFlowMode mode) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => LogMealScreen(initialMode: mode),
      ),
    );
  }

  Future<void> _openAddMenu() async {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surfacePrimary,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_note_rounded),
                title: Text(strings.logAMeal),
                subtitle: Text(strings.quickAdd),
                onTap: () => Navigator.pop(context, 'log'),
              ),
              ListTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(strings.checkBeforeEating),
                subtitle: Text(strings.checkFirst),
                onTap: () => Navigator.pop(context, 'check'),
              ),
              ListTile(
                leading: const Icon(Icons.qr_code_scanner_rounded),
                title: Text(strings.scanMeal),
                subtitle: Text(strings.comingSoon),
                onTap: () => Navigator.pop(context, 'scan'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'log') return _openMealFlow(MealFlowMode.log);
    if (action == 'check') return _openMealFlow(MealFlowMode.check);
    AppHaptics.light();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.scanComingSoon)));
  }

  List<Widget> _screens() => [
    TodayScreen(
      userName: _userName,
      onLogMeal: () => _openMealFlow(MealFlowMode.log),
      onCheckMeal: () => _openMealFlow(MealFlowMode.check),
      onOpenHistory: () => setState(() => _selectedIndex = 1),
    ),
    HistoryScreen(onOpenMeal: () => _openMealFlow(MealFlowMode.check)),
    AlternativesScreen(onOpenMeal: () => _openMealFlow(MealFlowMode.log)),
    ReportsScreen(
      locale: widget.locale,
      appearanceMode: widget.appearanceMode,
      userName: _userName,
      onLocaleChanged: widget.onLocaleChanged,
      onAppearanceModeChanged: widget.onAppearanceModeChanged,
      onUserNameChanged: (name) => setState(() => _userName = name),
      onEditProfile: () => widget.onEditProfile(_userName),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final navItems = _navItems(strings);
    final width = MediaQuery.sizeOf(context).width;
    final wideLayout = width >= 700;
    final extendedRail = width >= 1080;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (wideLayout)
              NavigationRail(
                selectedIndex: _selectedIndex,
                extended: extendedRail,
                minWidth: 88,
                minExtendedWidth: 208,
                labelType: extendedRail
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                groupAlignment: -0.72,
                onDestinationSelected: (index) {
                  AppHaptics.selection();
                  setState(() => _selectedIndex = index);
                },
                leading: _RailBrand(extended: extendedRail),
                destinations: [
                  for (final item in navItems)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(item.label),
                    ),
                ],
              ),
            if (wideLayout) Container(width: 1, color: colors.borderSubtle),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.duration(context, AppMotion.fast),
                switchInCurve: AppMotion.emphasizedDecelerate,
                switchOutCurve: AppMotion.emphasizedAccelerate,
                child: KeyedSubtree(
                  key: ValueKey(_selectedIndex),
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: _screens(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: wideLayout
          ? null
          : SizedBox(
              width: 58,
              height: 58,
              child: FloatingActionButton(
                tooltip: strings.logAMeal,
                onPressed: () {
                  AppHaptics.medium();
                  _openAddMenu();
                },
                backgroundColor: isDark
                    ? colors.actionPrimary
                    : AppChrome.forest,
                foregroundColor: isDark ? colors.canvas : AppChrome.mint,
                elevation: 6,
                highlightElevation: 9,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Icon(Icons.add_rounded, size: 30),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: wideLayout
          ? null
          : AppBottomNav(
              items: navItems,
              selectedIndex: _selectedIndex,
              onSelected: (index) {
                AppHaptics.selection();
                setState(() => _selectedIndex = index);
              },
            ),
    );
  }
}

class _RailBrand extends StatelessWidget {
  const _RailBrand({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 22, 12, 30),
      child: extended
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: BrandLogo(height: 24, onDark: isDark),
            )
          : BrandMark(size: 38, background: colors.statusOnTrackBackground),
    );
  }
}
