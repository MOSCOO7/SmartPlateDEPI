# SmartPlate test plan

The test baseline is screen integration commit `2a6a717`. The [requirements specification](../SmartPlate_Requirements.pdf) is the team's version 1.0 draft. The [traceability matrix](requirements_traceability.md) accounts for all 29 functional and 15 non-functional requirements. It flags planned capabilities that the current implementation only partly covers.

## Objectives and scope

Verify that a user can configure a body profile, calculate a daily target, log food, check a planned meal, understand their daily and period summaries, and control the optional Gemini integration. Verify data accuracy, account isolation, safe error handling, English and Arabic, keyboard and accessibility behavior, and the four appearance settings.

The production scope includes Google sign-in, Firestore profile and meal writes, owner rules, offline synchronization, the shared food catalog, supported external lookup, and Gemini requests. The development scope covers the Flutter UI and business logic with in-memory repositories and controlled network responses. Photo and barcode scanning, release signing, and verification of medical outcomes are outside this execution cycle. The traceability matrix records the verified target weight and BMI changes, and keeps the unresolved custom authoring scope visible.

## Environments and data

| Environment | Data and purpose |
| --- | --- |
| Windows 11 with Flutter 3.50.1 and Dart 3.14.0 | Dependency resolution, analyzer and automated tests. Tests use fake HTTP responses and repositories where appropriate. |
| Android emulator-5554, development debug APK | Use `lib/main_dev.dart`. Enter fictitious profiles and use the seeded development foods. Store state is in memory. |
| Firebase test environment | Use two explicitly authorized test accounts, the registered Android signing fingerprint and matching Firebase configuration. Verify ownership using the active rules and test-account records. |
| Authorized live API verification | Use an approved Gemini key entered directly in secure settings, suitable food service credentials, and quota-limited inputs. Use HTTP test doubles for errors and retries. |
| iOS and wide/narrow layouts | Run the iOS app on an authorized device or simulator when available. Check a phone and a tablet in English and Arabic at normal and increased text scales. |

Reference profile is a 30-year-old male, 80 kg, 180 cm, moderate activity, weight-loss goal. Expected BMI is 24.69, BMR 1,780 kcal, TDEE 2,759 kcal and target 2,259 kcal. The fake food dataset gives 377.5 kcal, 49.2 g protein, 28.2 g carbohydrate and 5.7 g fat for 100 g cooked rice plus 150 g chicken breast. One hundred grams of the same rice gives 130 kcal. Add a user without a target, empty weeks, a partially logged month, duplicate candidate foods, malformed AI responses and both authorized test UIDs. Use explicit local timestamps around 23:59 and 00:00.

## Strategy

| Test type | Method and evidence |
| --- | --- |
| Unit | Calculate reference and invalid-input values. Verify parsers, lexical matching, portions, aggregation, report gaps, network policy and safety validators. Record runner counts and map tests to case IDs. |
| Widget | Exercise integrated screens with Riverpod overrides and observable repository writes. Test loading, empty and error states, visible result text, tab retention and RTL. |
| Integration | Complete onboarding, log one itemized meal, check a second, inspect history and both report periods, visit Swaps and settings, then change language and appearance. Use device development mode and a repeatable widget flow. |
| Manual regression | Verify the APK installs and starts, navigate to each screen, capture build and crash evidence, and record actual results by case and revision. Confirm the successful live path when credentials and permissions exist. |
| Security | Inspect auth scoping, Firestore rules, API host restrictions, key masking and deletion. With the approved test environment, verify owner and wrong-owner access using two test accounts. Redact account data and keys in any evidence. |
| Performance | On a stable online test device, record time from submission until the meal preview is first visible across five cold and five warm samples. Record network, locale, parser path, each elapsed time and the median against the draft five-second target. Collect crash-free rates from approved instrumentation if available. |
| Localization and accessibility | Navigate EN and AR, check layout direction, dates, quantities, voice labels, focus, contrast, touch targets, and long strings at 200% text size. Cover the visible scan placeholder and keyboard dismissal. |

Run `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test`, and `flutter test --coverage` when evaluating an implementation revision. For the Android development build use `flutter build apk --debug -t lib/main_dev.dart`. Store test counts, coverage hit totals and Android build outcomes in the execution report.

## Entry, exit and ownership

- Entry requires a fetched revision, a reviewed diff, the documented Flutter SDK, available fixtures, and the cases relevant to the change. Live tests also require an authorized Firebase project and test credentials.
- Exit requires passing critical deterministic tests, zero analyzer errors or warnings, accurate recorded case outcomes, and confirmed review of failing or blocked production criteria. Only the project manager can accept a release blocker or a draft scope gap.
- The contributor runs the checks and records evidence. A reviewer checks fixtures, results and regressions. The Firebase administrator owns auth-provider registration and access to the Firebase test environment. The project manager owns acceptance and risk decisions.
- File defects with ID, revision, prerequisites, reproduction, expected and actual results, severity, priority, likely cause, fix or dependency, and a regression case. Keep the owner and current status visible.
- Risk priorities are loss or exposure of account data, duplicate meal writes, invalid nutrition, auth/config drift and unsafe advice. Slow devices, quota, service outages and platform availability may limit live evidence.

## Execution summary

The latest full suite passed 384 tests. The [workbook](test_cases.xlsx) and [CSV](test_cases.csv) contain all 59 cases. The [execution report](test_execution_report.md) records the native development run, measured coverage and a step-by-step phone checklist. Production account persistence and live API requests require authorized access. Use the XLSX to import the workbook into Google Sheets or use the CSV for the case list only.
