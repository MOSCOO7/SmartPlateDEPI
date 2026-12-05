import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';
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
              appBar: AppBar(title: const Text('Development Test')),
              body: Center(
                child: profile!.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, _) => Text('Profile error: $error'),
                  data: (value) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Profile saved successfully'),
                      Text('Name: ${value?.displayName}'),
                      Text('Daily target: ${value?.dailyCalorieTarget} kcal'),
                      Text('Height: ${value?.heightCm} cm'),
                      Text('Weight: ${value?.weightKg} kg'),
                      FilledButton(
                        onPressed: () {
                          setState(() => _completed = false);
                        },
                        child: const Text('Test again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
