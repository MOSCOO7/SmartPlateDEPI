# SmartPlate test execution report

## Baseline run

| Field | Observed result |
| --- | --- |
| Date | 6 December 2026 |
| Revision | `2a6a717642b4daf8c0209389cb89cfcaa2463d84`, screen integration |
| Toolchain | Flutter 3.50.1, Dart 3.14.0, Windows 11 |
| Dependency resolution | Pass |
| Analyzer | 0 errors, 0 warnings, 28 informational SDK deprecations |
| Existing automated suite | 363 passed, 0 failed |
| Android development APK | Built using local Android and Gradle settings. Installed on emulator-5554 and displayed initial onboarding. |
| Live Google authentication | Blocked. The signing certificate of the inspected debug APK does not match the Android OAuth entry in the local Firebase configuration. |
| Production Firestore, offline sync and two-device sync | Blocked for the live test account workflow until production auth and test access are available. |
| Live Gemini, USDA and Open Food Facts | Not executed. An authorized live test configuration is needed. |
| iOS | Not executed. No iOS device or simulator was used. |
| Coverage and production telemetry | Not executed in the baseline. Run coverage with the later test assignment and collect session metrics with the team if available. |
| Case catalog | 20 Pass, 3 Fail, 6 Blocked, 25 Not executed |

The 363-test total is a runner result. Individual cases are marked Pass only where the corresponding behavior was observed or is present in an executed test file. Composite UI cases stay Not executed until the whole case has evidence. Source review cases record visible differences from the draft requirements as Fail.

## Evidence and updates

- Automated commands were `flutter pub get`, `flutter analyze --no-pub --no-fatal-infos` and `flutter test --no-pub --concurrency=2 --reporter=expanded`.
- The development build command was `flutter build apk --debug --no-pub -t lib/main_dev.dart`. ADB installed the resulting APK and exposed onboarding controls.
- [PR #5](https://github.com/MOSCOO7/SmartPlateDEPI/pull/5) records the screen integration review. [Screen verification notes](../screen_integration.md) include the Firebase administrator follow-up.
- Future runs should record revision, environment, test command, case IDs, actual results, defects, log or screenshot location, and any approval for outstanding blockers.
