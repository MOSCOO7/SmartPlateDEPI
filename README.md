# SmartPlate

SmartPlate is a Flutter nutrition tracker in English and Arabic. It calculates a daily calorie target, records meal calories and macros, projects the effect of a planned meal, and summarizes intake over seven or thirty days.

## Run the app

```powershell
flutter pub get
flutter run -t lib/main_dev.dart
```

The development entry point uses an in-memory profile and meal store with a small food catalog. To run the production path, use `flutter run -t lib/main.dart` with the team’s authorized Firebase configuration. The [screen integration guide](docs/screen_integration.md) covers setup and [issue #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23) tracks Android Google sign-in.

## Verification

```powershell
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub --coverage
flutter devices
flutter test --no-pub integration_test/development_flow_test.dart -d <device-id>
```

Replace `<device-id>` with the identifier reported by Flutter. The Android integration case uses the development fixtures.

## Project evidence

| Evidence | Repository source | Review while the branches are open |
| --- | --- | --- |
| Behaviour and class diagrams | [Diagram index](docs/diagrams/README.md) · [PDF](docs/SmartPlate_Behaviour_and_Class_Diagrams.pdf) · [PNG exports](docs/diagrams/png) | [Diagram exports and acceptance](https://github.com/MOSCOO7/SmartPlateDEPI/pull/26) |
| Test plan and cases | [Test plan](docs/testing/test_plan.md) · [XLSX](docs/testing/test_cases.xlsx) · [CSV](docs/testing/test_cases.csv) · [PDF](docs/SmartPlate_Test_Plan_and_Cases.pdf) | [Test plan review](https://github.com/MOSCOO7/SmartPlateDEPI/pull/7) |
| Test results | [Execution report and real-phone checklist](docs/testing/test_execution_report.md) | [QA evidence on the test plan branch](https://github.com/MOSCOO7/SmartPlateDEPI/blob/docs/test-plan-and-cases/docs/testing/test_execution_report.md) |
| Defects | [Bug reports](docs/testing/bug_reports.md) · [GitHub Issues](https://github.com/MOSCOO7/SmartPlateDEPI/issues) | [Fix review](https://github.com/MOSCOO7/SmartPlateDEPI/pull/9) |
| Presentation | [Editable PowerPoint](docs/presentation/SmartPlate_App_Logic_and_Quality.pptx) · [Speaker notes](docs/presentation/speaker_notes.md) | [Presentation follow-up](https://github.com/MOSCOO7/SmartPlateDEPI/pull/27) |
| Handover | [Acceptance and merge checklist](docs/FINAL_HANDOVER.md) | [Handover review](https://github.com/MOSCOO7/SmartPlateDEPI/pull/11) |
