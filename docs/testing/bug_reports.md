# SmartPlate bug reports and fixes

Audit baseline is `15c24f8`. Application source and regression tests were reviewed with Flutter 3.50.1 and Dart 3.14.0 on Windows 11. The Android incidents name the Pixel 6 emulator. Severity describes user impact. P0 is critical, and P1 is high.

## SP-001. First meal preview can stay in loading

- **GitHub issue** [#12](https://github.com/MOSCOO7/SmartPlateDEPI/issues/12) · Closed

- **Environment and priority** Flutter widget runner, screen build `2a6a717`. High, P0.
- **Preconditions and reproduction** Use a configured fake profile. Open Log or Check, enter `100 g cooked rice`, then calculate.
- **Expected and actual** A 130 kcal preview is expected. The initial test saw both the food and parser providers stay in loading while the spinner continued.
- **Root cause and fix** The screen first accessed the parser as a one-off future. The screen now watches and activates the parser and catalog while the route is open and exposes a retry control on loading failure.
- **Changes and evidence** `lib/features/log_meal/log_meal_sheet.dart` in `b929690`. The development flow and over-target widget test reproduced the problem and then passed.
- **Status** Fixed and verified in [PR #5](https://github.com/MOSCOO7/SmartPlateDEPI/pull/5).

## SP-002. Switching tabs discards History search

- **GitHub issue** [#13](https://github.com/MOSCOO7/SmartPlateDEPI/issues/13) · Closed

- **Environment and priority** Flutter UI and development meals. Medium, P1.
- **Preconditions and reproduction** Type a search in History, open Today, and return to History.
- **Expected and actual** The query should be retained. The earlier keyed switcher replaced the indexed subtree when the tab changed.
- **Root cause and fix** The selected index served as a subtree key. Keeping one indexed tab stack preserves the controllers and tab state.
- **Changes and evidence** `lib/app/smart_plate_app.dart`. The integrated development widget flow verifies the retained query while switching tabs.
- **Status** Fixed and verified in PR #5.

## SP-003. Today uses a sample date and general tip as daily content

- **GitHub issue** [#15](https://github.com/MOSCOO7/SmartPlateDEPI/issues/15) · Closed

- **Environment and priority** Earlier integrated Today source. Medium, P1.
- **Preconditions and reproduction** Open Today on a date other than the sample Tuesday and inspect the eyebrow and tip.
- **Expected and actual** The date should reflect the local day and the content should match available data. The earlier UI used a fixed date and a sample tip.
- **Root cause and fix** Prototype text was still bound to the live dashboard. Today now formats the local calendar day and displays the measured totals, without the sample tip.
- **Changes and evidence** `lib/features/today/today_screen.dart`. Source comparison and the populated and empty dashboard widget checks confirm the real-data path. Midnight timing remains a separate test case.
- **Status** Fixed and verified for the integrated rendering path.

## SP-004. Reports display unlogged days as zero

- **GitHub issue** [#16](https://github.com/MOSCOO7/SmartPlateDEPI/issues/16) · Closed

- **Environment and priority** Weekly or monthly report with gaps. Medium, P1.
- **Preconditions and reproduction** Open a week with one logged date, then a 30-day report on a phone.
- **Expected and actual** Unlogged days should be distinguishable and dates should fit. The earlier adapter gave unlogged dates a zero-calorie bar and assigned a label to every tightly spaced day.
- **Root cause and fix** The adapter ignored nullable chart entries. The chart now uses `chartY`, leaves missing bars blank, provides a missing-data label, and uses spaced date ticks on a scrollable month.
- **Changes and evidence** `lib/features/reports/reports_screen.dart` and `lib/widgets/charts.dart`. The development widget flow verifies seven and thirty entries, six weekly gaps for a single logged day, and no reported Flutter rendering exception.
- **Status** Fixed and verified on the measured widget viewport. Physical tablet and accessibility sweeps remain pending.

## SP-005. Key test result is generic

- **GitHub issue** [#17](https://github.com/MOSCOO7/SmartPlateDEPI/issues/17) · Closed

- **Environment and priority** Reports key settings, fake Gemini responses. Medium, P1.
- **Preconditions and reproduction** Save a format-valid key, give the tester an invalid response, and select Test key.
- **Expected and actual** The outcome should tell the user whether the key is invalid, usable, or affected by a service problem. The earlier card used the same completion message for every outcome.
- **Root cause and fix** The UI discarded the typed `KeyTestResult`. It now presents the localized result, confirms deletion and exposes feedback as a live region.
- **Changes and evidence** `lib/features/settings/api_key_settings_card.dart` and `lib/logic/api_key_controller.dart`. Widget checks passed for invalid and valid responses, masking, cancelled deletion and successful deletion.
- **Status** Fixed and verified against fake responses.

## SP-006. Profile edit is incomplete and stores a fabricated birthday

- **GitHub issue** [#18](https://github.com/MOSCOO7/SmartPlateDEPI/issues/18) · Closed

- **Environment and priority** Onboarding and profile editing with existing profiles. High, P1.
- **Preconditions and reproduction** Edit a profile with body, activity, goal and restriction values. Inspect the prefilled fields and saved representation of an entered age.
- **Expected and actual** Editing should retain the fields and store the user's actual input. The earlier form seeded only a name and converted an age into an invented date.
- **Root cause and fix** Form initialization received a single display name. It now receives the profile, prefills fields and stores `ageYears`. Old birth dates are retained and used only when an explicit age is absent.
- **Changes and evidence** `lib/features/onboarding/onboarding_screen.dart`, `lib/models/user_profile.dart` and `lib/logic/repositories/profile_repository.dart`. The profile widget checks for edit, cancel and metadata preservation and the age compatibility unit tests passed.
- **Status** Fixed and verified in development. Live Firestore write verification depends on SP-011.

## SP-007. Fake repositories can miss the first write

- **GitHub issue** [#19](https://github.com/MOSCOO7/SmartPlateDEPI/issues/19) · Closed

- **Environment and priority** Riverpod development and test repositories. High, P0.
- **Preconditions and reproduction** Subscribe to an empty user profile or meal list and save a fixture from the initial listener callback.
- **Expected and actual** The update should be observed. The previous `async*` watchers yielded the snapshot before subscribing to the broadcast changes, allowing the first write to fall between those operations.
- **Root cause and fix** The watch subscription started after the first event. The fake repositories now attach the filtered listener before delivering the initial snapshot and cancel the listener on disposal.
- **Changes and evidence** `lib/logic/repositories/fake_repositories.dart`. `test/repositories/repository_stream_contract_test.dart` exercises the initial-event save for both profiles and meals.
- **Status** Fixed and verified by the 379-test regression run.

## SP-008. Partial fake profile save replaces account fields

- **GitHub issue** [#20](https://github.com/MOSCOO7/SmartPlateDEPI/issues/20) · Closed

- **Environment and priority** Fake and Firestore profile repository contracts. High, P1.
- **Preconditions and reproduction** Seed a profile with account metadata and measurements. Save a partial update containing a calorie target.
- **Expected and actual** Omitted fields should survive. Firestore merges supplied fields while the fake previously replaced the entire record.
- **Root cause and fix** The fake stored the incoming object as the complete profile. It now mirrors Firestore merge and explicit optional target clearing. Restrictions use the supplied list in both paths.
- **Changes and evidence** `fake_repositories.dart`, `profile_repository.dart` and the repository stream contract tests. The fixture checks preserved email, age and target weight, updated calorie target and restrictions, and explicit target removal.
- **Status** Fixed and verified by the 379-test regression run.

## SP-009. Wellness under-age guard ignores reported age

- **GitHub issue** [#21](https://github.com/MOSCOO7/SmartPlateDEPI/issues/21) · Closed

- **Environment and priority** Local wellness prompt construction, with no network request. High, P0.
- **Preconditions and reproduction** Construct a stored profile with `ageYears: 17`, a loss goal and no birth date. Inspect the generated context.
- **Expected and actual** An under-age profile should get a neutral wellness goal. The guard checked only `birthDate` and previously admitted the loss goal for this record shape.
- **Root cause and fix** The advisor used a separate birthday calculation. It now reads `UserProfile.ageForProfile` and omits the actual age from the model request.
- **Changes and evidence** `lib/ai/wellness_advisor.dart` and the prompt regression in the repository stream contract test file.
- **Status** Fixed and verified by the 379-test regression run.

## SP-010. BMI and target weight missing from the profile flow

- **GitHub issue** [#22](https://github.com/MOSCOO7/SmartPlateDEPI/issues/22) · Closed

- **Environment and priority** Requirements FR-02 and FR-04, onboarding and Reports. Medium, P1.
- **Preconditions and reproduction** Use an adult profile at 180 cm and 80 kg, with a desired weight of 74 kg. Inspect setup review and edit.
- **Expected and actual** The setup preview should display BMI and its adult range category. The optional target weight should round-trip through profile editing. The earlier UI skipped BMI and had no backed target-weight field.
- **Root cause and fix** The calculator was used only for the calorie preview and the profile model lacked a target-weight value. The form now displays BMI with its category and saves an optional positive target weight. Reports shows that target where present.
- **Changes and evidence** `user_profile.dart`, profile repository implementations, onboarding and Reports. Integration widgets verify 24.7 with its healthy-range category, target persistence, prefill and clearing. Live Firestore target persistence remains pending.
- **Status** Fixed and verified by the 379-test regression run.

## SP-011. Android Google OAuth registration differs from the test build

- **GitHub issue** [#23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23) · Open

- **Environment and priority** Local Firebase configuration and Android debug APK for `com.smartplate.smartplate`. High, P0.
- **Preconditions and reproduction** Compare the APK certificate from `apksigner verify --print-certs` with the Android OAuth certificate hash for the app in the local Firebase config. The local file contains an Android OAuth entry and a web entry.
- **Expected and actual** The debug SHA-1 has to be registered for the package. The inspected APK and the configured Android entry differ. A prior project attempt reported an account reauthentication error.
- **Root cause and fix** The mismatch is confirmed in the local files. The Firebase administrator needs to verify the project registration, add the current debug SHA-1, confirm the Google provider and refresh the Android configuration. Live sign-in will establish whether additional account issues remain.
- **Changes and evidence** [Screen integration notes](../screen_integration.md) and the APK certificate comparison. [Firebase Android sign-in setup](https://firebase.google.com/docs/auth/android/google-signin)
- **Status** Blocked. The latest fetched Android configuration still has no OAuth match for the inspected APK. Register SHA-1 `E0:9C:34:4F:51:26:2B:DD:A4:CA:96:CF:9C:73:FC:07:DF:58:CA:A1` and SHA-256 `0A:A9:2D:5B:8E:FD:FB:65:78:A8:EF:A6:32:2A:84:D9:4C:AB:D8:62:8A:64:7E:7E:55:44:AE:DB:4F:8E:49:71`. Enable the Google provider, refresh `android/app/google-services.json`, rebuild and test with two authorized accounts. Live sign-in, sign-out, profile and meal persistence, and account isolation await that access.

## SP-012. History search focus persists across navigation

- **GitHub issue** [#24](https://github.com/MOSCOO7/SmartPlateDEPI/issues/24) · Closed

- **Environment and priority** Android integration runner and Flutter widget tests. Medium, P1.
- **Preconditions and reproduction** Enter a History search, move to Today, then return to History and search for the saved meal.
- **Expected and actual** The query should stay in the field and a hidden tab should release input focus. Earlier tab handling kept the focus node active. A device execution reached the second search and stopped when its meal row was unavailable to the test finder.
- **Root cause and fix** Retaining the tab subtree also retained its focus. Navigation now releases focus before selecting another tab. The shared regression dismisses the keyboard before inspecting results and scrolls when necessary.
- **Changes and evidence** `lib/app/smart_plate_app.dart` and `test/features/integrated_screens_test.dart`. The widget case asserts focus release while preserving the search query.
- **Device confirmation** The diagnostic showed one saved record in both the History provider and repository while the field still held its prior query. The runner now uses Clear, waits for focus, and asserts the replacement text before opening the saved row. The full Android integration case passed on emulator-5554.
- **Status** Fixed and verified with widget tests and the Android development runner.

## SP-013. Calculator depends on terminal output

- **GitHub issue** [#25](https://github.com/MOSCOO7/SmartPlateDEPI/issues/25) · Closed

- **Environment and priority** Shared Dart calculator source. Low, P1.
- **Preconditions and reproduction** Inspect the imports of the calculator used by the profile UI. Its CLI demonstration uses `stdout` and imports `dart:io`.
- **Expected and actual** The UI calculation library can be platform-neutral. Terminal-only code was part of the imported library.
- **Root cause and fix** The developer example lived alongside the exported calculation functions. The example now lives in `tool/calculator_example.dart`.
- **Changes and evidence** `lib/logic/calculator.dart`, `tool/calculator_example.dart`, `docs/calculator.md` and existing calculator tests. Full web app support remains outside the tested platform scope.
- **Status** Fixed and verified by the 379-test regression run.

## Audit summary

| Area | Evidence or remaining work |
| --- | --- |
| Build, emulator and VM | Debug development APK built, installed and reached setup. The final Android integration run passed the complete development journey after correcting how the device runner entered the History search. The earlier DevFS disconnect was not reproduced by this run. |
| Navigation, auth and account isolation | Tabs and account-scoped routes were exercised, including an injected sign-out and second test account. The live Google credential exchange and two-device isolation remain blocked by SP-011. |
| Data integrity and dates | Quantity, calculations, report windows, target gaps, duplicate saves and partial profiles have deterministic tests. Device-local midnight rollover, offline remote acknowledgment and production account migrations remain pending. |
| Network and AI | Fixed fake-response tests cover retries, secret masking, invalid keys, quotas, server errors and response safety. The configured Gemini model and remote food lookup still need authorized live checks. |
| Localization, design and accessibility | Widget checks cover English, Arabic RTL, four themes and the tested phone layout. Photo and barcode actions say coming soon. A physical tablet and TalkBack sweep remain pending. |
| Legacy code | The active app root uses the integrated shell. Prototype fixtures and the dormant legacy home file have no active production route. SDK migration notices were retained as informational. |
| Requested requirements review | User-authored custom food and recipe creation, exact three-option live snack output, and direct per-item editing still need scope or acceptance review. Baseline failures and status are recorded in [the test plan PR](https://github.com/MOSCOO7/SmartPlateDEPI/pull/7). |

Full bug-fix verification reported 379 passing tests and zero analyzer errors or warnings. The analyzer reported 29 informational notices. All 68 files represented in LCOV: 3551/4506 (78.81%).

## GitHub triage

All 13 findings have separate GitHub issues. Twelve were closed with verification notes and links to fix evidence. SP-011 remains open for the Firebase administrator. [GitHub Issues](https://github.com/MOSCOO7/SmartPlateDEPI/issues)
