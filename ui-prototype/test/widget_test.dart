import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/app/smart_plate_app.dart';

void main() {
  testWidgets('builds the extended navigation rail on wide layouts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SmartPlateApp(
        showSplashInitially: false,
        showOnboardingInitially: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.text('Reports'), findsWidgets);
  });

  testWidgets('opens the meal check flow from the today screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SmartPlateApp(
        showSplashInitially: false,
        showOnboardingInitially: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Today's meals"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log a meal'));
    await tester.pumpAndSettle();
    expect(find.text('What are you about to eat?'), findsOneWidget);
    expect(find.text('Save meal'), findsOneWidget);
  });

  testWidgets('switches every tab on a phone without layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SmartPlateApp(
        showSplashInitially: false,
        showOnboardingInitially: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final icon in [
      Icons.calendar_month_outlined,
      Icons.swap_horiz_rounded,
      Icons.bar_chart_outlined,
      Icons.home_outlined,
    ]) {
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('renders every tab in Arabic RTL and dark mode', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SmartPlateApp(
        showSplashInitially: false,
        showOnboardingInitially: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Appearance'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('العربية'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final icon in [
      Icons.calendar_month_outlined,
      Icons.swap_horiz_rounded,
      Icons.bar_chart_outlined,
      Icons.home_outlined,
    ]) {
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('starts with required onboarding and uses entered name', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SmartPlateApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.text('Welcome to SmartPlate'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to SmartPlate'), findsOneWidget);
    expect(find.text("Today's meals"), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Your name',
      ),
      'Alex',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Start SmartPlate'));
    await tester.tap(find.text('Start SmartPlate'));
    await tester.pumpAndSettle();

    expect(find.text('Good evening, Alex'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves an edited profile name without a framework error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SmartPlateApp(
        showSplashInitially: false,
        showOnboardingInitially: false,
        initialTabIndex: 3,
      ),
    );
    await tester.pumpAndSettle();

    final editNameButton = find.widgetWithText(OutlinedButton, 'Edit');
    await tester.ensureVisible(editNameButton);
    await tester.tap(editNameButton);
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      'Taylor',
    );
    await tester.tap(find.descendant(of: dialog, matching: find.text('Save')));
    await tester.pumpAndSettle();

    expect(find.text('Taylor'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
