import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/app/app_theme.dart';
import 'package:smartplate/features/history/history_screen.dart';
import 'package:smartplate/logic/providers.dart';
import 'package:smartplate/models/meal.dart';
import 'package:smartplate/models/nutrients.dart';

void main() {
  for (final (width, columns) in [
    (360.0, 2),
    (619.0, 2),
    (620.0, 3),
    (979.0, 3),
    (980.0, 4),
  ]) {
    testWidgets('History lays out $columns columns at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final day = DateTime(2026, 12, 6);
      final meals = List.generate(
        5,
        (index) => Meal(
          id: 'meal-$index',
          type: MealType.lunch,
          eatenAt: day.add(Duration(hours: 10 + index)),
          items: [
            MealItem(
              name: 'Meal fixture $index',
              amount: 100,
              nutrients: const Nutrients(calories: 130),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportDateProvider.overrideWithValue(day),
            mealsForRangeProvider((start: day, end: day))
                .overrideWith((ref) => Stream.value(meals)),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: HistoryScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final positions = List.generate(meals.length, (index) {
        final title = find.text('Meal fixture $index');
        expect(title, findsOneWidget);
        return tester.getTopLeft(title);
      });
      expect(
        positions.take(columns).map((point) => point.dy).toSet(),
        hasLength(1),
      );
      expect(
        positions.take(columns).map((point) => point.dx).toSet(),
        hasLength(columns),
      );
      expect(positions[columns].dy, greaterThan(positions.first.dy));
      expect(positions[columns].dx, positions.first.dx);
      expect(tester.takeException(), isNull);
    });
  }
}
