import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../logic/providers.dart';
import '../models/user_profile.dart';
import '../ui/login_screen.dart';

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
    this.showSplashInitially = true,
    this.initialTabIndex = 0,
    this.initialMealFlow,
    super.key,
  });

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
  void _setLocale(Locale locale) => setState(() => _locale = locale);

  Widget _retry(VoidCallback onRetry, String message) => Scaffold(
    body: Center(
      child: FilledButton(onPressed: onRetry, child: Text(message)),
    ),
  );

  Widget _buildAuthenticatedHome() {
    final development = ref.watch(useFakeRepositoriesProvider);
    final strings = AppStrings(_locale.languageCode == 'ar');
    String? accountName;
    if (!development) {
      final auth = ref.watch(authStateProvider);
      if (auth.isLoading) return const _StartupProgress();
      if (auth.hasError) {
        return _retry(
          () => ref.invalidate(authStateProvider),
          strings.text('Retry sign-in status', 'أعد التحقق من تسجيل الدخول'),
        );
      }
      final user = auth.requireValue;
      if (user == null) return LoginScreen(onLocaleChanged: _setLocale);
      accountName = user.displayName;
    }

    final userId = ref.watch(currentUserIdProvider).requireValue!;
    final profile = ref.watch(profileProvider);
    if (profile.isLoading && !profile.hasValue) return const _StartupProgress();
    if (profile.hasError) {
      return _retry(
        () => ref.invalidate(profileProvider),
        strings.text('Retry loading profile', 'أعد تحميل الملف الشخصي'),
      );
    }
    final value = profile.requireValue;
    // Riverpod can retain the previous stream value during a dependency change.
    if (value != null && value.id != userId) return const _StartupProgress();

    return _UserSession(
      key: ValueKey(userId),
      profile: value,
      accountName: accountName,
      development: development,
      locale: _locale,
      appearanceMode: _appearanceMode,
      initialTabIndex: widget.initialTabIndex,
      initialMealFlow: widget.initialMealFlow,
      onLocaleChanged: _setLocale,
      onAppearanceModeChanged: (mode) => setState(() => _appearanceMode = mode),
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

class _StartupProgress extends StatelessWidget {
  const _StartupProgress();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _UserSession extends ConsumerStatefulWidget {
  const _UserSession({
    required this.profile,
    required this.accountName,
    required this.development,
    required this.locale,
    required this.appearanceMode,
    required this.initialTabIndex,
    required this.initialMealFlow,
    required this.onLocaleChanged,
    required this.onAppearanceModeChanged,
    super.key,
  });

  final UserProfile? profile;
  final String? accountName;
  final bool development;
  final Locale locale;
  final AppAppearanceMode appearanceMode;
  final int initialTabIndex;
  final MealFlowMode? initialMealFlow;
  final ValueChanged<Locale> onLocaleChanged;
  final ValueChanged<AppAppearanceMode> onAppearanceModeChanged;

  @override
  ConsumerState<_UserSession> createState() => _UserSessionState();
}

class _UserSessionState extends ConsumerState<_UserSession> {
  final _navigator = GlobalKey<NavigatorState>();
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await ref.read(authServiceProvider).signOut();
    } catch (_) {
      if (!mounted) return;
      final strings = AppStrings.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.text(
              'Could not sign out. Try again.',
              'تعذّر تسجيل الخروج. حاول مرة أخرى.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  void _editProfile() {
    _navigator.currentState!.push<void>(
      MaterialPageRoute(
        builder: (context) => OnboardingScreen(
          initialName: widget.accountName ?? '',
          initialProfile: widget.profile,
          onLocaleChanged: widget.onLocaleChanged,
          onCancel: () => Navigator.of(context).pop(),
          onComplete: (_) => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final target = widget.profile?.dailyCalorieTarget;
    final configured = target != null && target.isFinite && target > 0;

    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => _navigator.currentState!.pop(),
      child: Navigator(
        key: _navigator,
        onDidRemovePage: (_) {},
        pages: [
          if (configured)
            MaterialPage<void>(
              key: const ValueKey('shell'),
              child: _AppShell(
                locale: widget.locale,
                appearanceMode: widget.appearanceMode,
                userName:
                    widget.profile?.displayName ??
                    widget.accountName ??
                    strings.text('User', 'المستخدم'),
                initialTabIndex: widget.initialTabIndex,
                initialMealFlow: widget.initialMealFlow,
                onLocaleChanged: widget.onLocaleChanged,
                onAppearanceModeChanged: widget.onAppearanceModeChanged,
                onEditProfile: _editProfile,
                onSignOut: widget.development || _signingOut ? null : _signOut,
              ),
            )
          else
            MaterialPage<void>(
              key: const ValueKey('onboarding'),
              child: OnboardingScreen(
                initialName: widget.accountName ?? '',
                initialProfile: widget.profile,
                onLocaleChanged: widget.onLocaleChanged,
                onSignOut: widget.development || _signingOut ? null : _signOut,
                onComplete: (_) {},
              ),
            ),
        ],
      ),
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
    this.onSignOut,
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
  final VoidCallback onEditProfile;
  final VoidCallback? onSignOut;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  late int _selectedIndex = widget.initialTabIndex.clamp(0, 3);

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

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selectedIndex = index);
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
      useRootNavigator: false,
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
      userName: widget.userName,
      onLogMeal: () => _openMealFlow(MealFlowMode.log),
      onCheckMeal: () => _openMealFlow(MealFlowMode.check),
      onOpenHistory: () => _selectTab(1),
    ),
    const HistoryScreen(),
    AlternativesScreen(onOpenMeal: () => _openMealFlow(MealFlowMode.log)),
    ReportsScreen(
      locale: widget.locale,
      appearanceMode: widget.appearanceMode,
      onLocaleChanged: widget.onLocaleChanged,
      onAppearanceModeChanged: widget.onAppearanceModeChanged,
      onEditProfile: widget.onEditProfile,
      onSignOut: widget.onSignOut,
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
                  _selectTab(index);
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
              child: IndexedStack(index: _selectedIndex, children: _screens()),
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
                _selectTab(index);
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
