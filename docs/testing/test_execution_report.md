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
## 6 December 2026 acceptance run

| Check | Observed result |
| --- | --- |
| Revision | Local verification tree `9a79806` combines app and demo code from `e834415` with the History grid regression from `7b6ff91`. |
| Dependencies and analysis | Offline dependency resolution passed. Zero analyzer errors and warnings. The Flutter SDK reports 30 informational deprecations. |
| Full suite | 384 tests passed. Includes the saved meal and Check result cards, Arabic RTL and English LTR, and five History grid checks at 360, 619, 620, 979 and 980 logical pixels. |
| Line coverage | 3,558 of 4,506 lines across 68 measured files (78.96%). Calculator 38/38, meal logging 125/136, daily nutrition 63/67 and reports 76/77. |
| Native Android development run | The complete development journey passed again on Pixel 6 (emulator-5554) at local verification revision `9a79806`. The runner reported one integration test passed after rebuilding and installing the APK. |
| Production Android startup | The default debug APK initialized Firebase and displayed Google sign-in. |
| Case catalog | 30 Pass, 2 Fail, 7 Blocked and 20 Not executed. See the [workbook](test_cases.xlsx) for steps, actual results and linked issues. |

The development journey uses in-memory profiles and a controlled food catalog. It checks setup, the 2,259 kcal target, a 377.5 kcal logged meal, the 507.5 kcal Check projection, History search and detail, both report periods, missing-key guidance and Arabic RTL. Automated coverage applies to measured source lines. It does not establish the 100% draft target for the wider nutrition calculation scope.

## Real-phone checklist

| Cases | Next run |
| --- | --- |
| TC-002, TC-003, TC-034, TC-040, TC-041 | After Firebase registration, use two authorized accounts. Verify sign-in and sign-out, save a profile and meal, relaunch or sign in on a second device, then confirm a different account cannot read the first account's data or reopen its routes. |
| TC-046, TC-057 | Sign in on Wi-Fi, go to Airplane Mode, use cached foods and save. Reconnect on the same account and check that the meal appears once. Record app version and any retry or error. |
| TC-019, TC-032, TC-051 | With approved credentials, exercise remote nutrition lookup, Gemini meal parsing and three snack suggestions. Time five cold and five warm previews. |
| TC-042–TC-045, TC-059 | Use Arabic and English on an Android phone and wider device. Type Arabic meal text using the phone keyboard and check parsed amounts. Check dates, normal and 200% font scale, TalkBack, contrast, and OS theme switching. |
| TC-027, TC-030, TC-047, TC-050, TC-052 | Check history filters, report views and error recovery on devices. Observe the Today view across midnight and repeat a feature smoke test on iOS when available. |
| TC-015, TC-053, TC-054 | Ask the manager to clarify custom food and recipe scope, agree how to collect a crash-free rate, and agree what is covered by the 100% nutrition calculation target. |

The [Firebase issue](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23) records the prerequisite and signing fingerprints. Add the device, build revision, observed result and redacted evidence to the case sheet on each phone run.
