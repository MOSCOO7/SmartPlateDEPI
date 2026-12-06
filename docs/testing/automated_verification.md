# Automated verification

These results use screen integration revision `b929690` and the tests in this assignment. The device scenario uses the same integrated app root and fake repositories as the widget journey.

| Check | Result |
| --- | --- |
| Flutter dependency resolution | Pass. The Flutter SDK integration test runner was added as a development dependency. |
| Flutter analyze | Zero errors, zero warnings, 29 informational notices. |
| Flutter test | 375 passed, 0 failed. All 363 existing tests were preserved. |
| Flutter test with coverage | 375 passed, 0 failed. The LCOV report represented 68 files. |
| Added widget tests | Seven passed, including the end-to-end development journey under the Flutter widget runner. |
| Added unit tests | Five passed for reported and legacy ages and candidate confirmation. |
| Android device test | The initial run could not find emulator-5554. A retry was launched after a non-destructive Pixel 6 cold boot. Android integration is pending a completed device run. |
| Live verification | Production Google sign-in and Firestore persistence require a registered test signing certificate and an authorized test environment. Live API requests were outside this controlled run. |

## Test behavior

- The full journey validates onboarding inputs, saves the 2,259 kcal target, calculates and logs the 377.5 kcal reference meal, checks an additional 130 kcal without adding a record, searches History, opens meal details and checks seven- and thirty-day reports. It also visits Swaps with an empty key store, opens settings and switches theme and language.
- The remaining widget tests exercise prefilling and cancelling profile edits, over-target feedback, concurrent taps on Save, masking and typed key test messages, deletion confirmation, Arabic RTL, Today loading and retry states, and route cleanup after an injected auth change.
- The tests exercise existing rule-based meal parsing and the fake repositories. They inject a key-store double, stub key-test responses and test identities.

## Coverage

| Source | Hit lines / measured lines | Line coverage |
| --- | --- | --- |
| All LCOV source records | 3,497 / 4,460 | 78.41% |
| `calculator.dart` | 38 / 52 | 73.08% |
| `meal_logging_service.dart` | 125 / 136 | 91.91% |
| `daily_nutrition_service.dart` | 63 / 67 | 94.03% |
| `nutrition_reports_service.dart` | 76 / 77 | 98.70% |
| `log_meal_sheet.dart` | 158 / 224 | 70.54% |
| `smart_plate_app.dart` | 144 / 224 | 64.29% |

The calculator file's terminal demonstration contributes to its measured lines. Firebase Auth and the Firestore profile repository reported 0 hit lines. Production auth, persistence, cross-device sync, platform-specific keyboard behavior, and the remaining error paths require additional evidence. The draft 100% nutrition logic coverage target has not been met.

## Reproduce

```powershell
flutter pub get
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub --concurrency=2
flutter test --no-pub --coverage --concurrency=2
flutter test --no-pub integration_test/development_flow_test.dart -d emulator-5554
```

Coverage output is written to `coverage/lcov.info`. The [test plan and traceability](https://github.com/MOSCOO7/SmartPlateDEPI/pull/7) are reviewed independently.
