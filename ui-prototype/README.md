# SmartPlate Flutter app

The Flutter app lives in this directory. It currently provides:

- A responsive four-destination shell (Today, History, Alternatives, Reports & Profile) with phone bottom navigation and a wide-layout navigation rail.
- Splash, three-step onboarding, and a Log / Check Meal flow, for seven screens in total.
- English LTR and Arabic RTL layouts.
- Light, Dark, OLED, and System appearance modes built from one Material 3 token layer.
- Shared cards, segmented controls, macro progress, and custom-painted charts.
- Six widget tests and deterministic capture routes (`?screen=...`, `&open=log|check`).

Meal, history, alternative, and report content is sample UI only. Data services,
persistence, authentication, nutrition calculations, secure AI-key storage, and
sync are not connected yet. The AI key row in Reports is a labelled placeholder,
not a working key-entry flow.

## Run

```powershell
flutter pub get
flutter run
```

Useful checks:

```powershell
flutter analyze
flutter test
```

## Structure

- `lib/app/`: app shell, theme tokens, typography, localization, and motion
- `lib/features/`: one folder per app destination or flow
- `lib/widgets/`: shared cards, navigation, charts, and progress components
- `test/widget_test.dart`: responsive shell, meal flow, Arabic RTL + dark mode, and splash coverage
