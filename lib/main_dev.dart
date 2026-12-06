import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/today/today_screen.dart';
import 'features/log_meal/log_meal_sheet.dart';
import 'logic/providers.dart';

void main() {
  if (!kDebugMode) {
    throw StateError('Development entry point requires debug mode.');
  }

  runApp(
    ProviderScope(
      overrides: [useFakeRepositoriesProvider.overrideWithValue(true)],
      child: const DevelopmentApp(),
    ),
  );
}

class DevelopmentApp extends ConsumerStatefulWidget {
  const DevelopmentApp({super.key});

  @override
  ConsumerState<DevelopmentApp> createState() => _DevelopmentAppState();
}

class _DevelopmentAppState extends ConsumerState<DevelopmentApp> {
  Locale _locale = const Locale('en');
  bool _completed = false;

  void _openMeal(BuildContext context, MealFlowMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LogMealScreen(initialMode: mode)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _completed ? ref.watch(profileProvider) : null;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(languageCode: _locale.languageCode),
      locale: _locale,
      home: !_completed
          ? OnboardingScreen(
              locale: _locale,
              initialName: '',
              onLocaleChanged: (locale) {
                setState(() => _locale = locale);
              },
              onComplete: (_) {
                setState(() => _completed = true);
              },
            )
          : Scaffold(
              body: Builder(
                builder: (context) => SafeArea(
                  child: TodayScreen(
                    userName: profile?.value?.displayName,
                    onLogMeal: () => _openMeal(context, MealFlowMode.log),
                    onCheckMeal: () => _openMeal(context, MealFlowMode.check),
                    onOpenHistory: () {},
                  ),
                ),
              ),
            ),
    );
  }
}
