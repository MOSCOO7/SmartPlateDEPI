import 'package:flutter/material.dart';

import 'app/smart_plate_app.dart';
import 'features/log_meal/log_meal_sheet.dart';

void main() {
  final params = Uri.base.queryParameters;
  final screen = params['screen'];
  final open = params['open'];
  final showSplash = params['splash'] != '0' || screen == 'splash';
  final initialTab = switch (screen) {
    'history' => 1,
    'swaps' || 'alternatives' => 2,
    'reports' || 'profile' => 3,
    _ => 0,
  };
  final initialMealFlow = switch (open) {
    'check' => MealFlowMode.check,
    'log' => MealFlowMode.log,
    _ => null,
  };
  runApp(
    SmartPlateApp(
      showSplashInitially: showSplash,
      showOnboardingInitially: true,
      initialTabIndex: initialTab,
      initialMealFlow: initialMealFlow,
    ),
  );
}
