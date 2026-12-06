# SmartPlate final handover

Verification date is 6 December 2026 (Cairo). The fetched `main` revision is `172a761`. Final automated verification used a local tree combining `e834415`, the app and development-demo revision, with the History grid test from `7b6ff91`. The final completion milestone is pending review, production and device evidence, and dashboard sign-off.

## Dashboard tasks 8–14

| Task | Status | Evidence and remaining action |
| --- | --- | --- |
| 8. Connect screens to logic | Waiting for external permissions | Verified production wiring and the Android development journey. `feature/screen-integration` head at original review `b929690` reached `main` in `172a761`. The Firebase administrator must register the debug signing certificate and authorize two test accounts. Verify live persistence and live APIs after access is available. [PR #5](https://github.com/MOSCOO7/SmartPlateDEPI/pull/5) · [Firebase #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23) |
| 9. Behaviour and class diagrams | Waiting for manager approval | Validated the context and Level-1 DFDs, Log and Check sequences, main activities, meal state and Dart class diagram. Exported 20 PNGs and a 20-page PDF. Original `docs/behaviour-class-diagrams` commit `7d4da68` merged into the screen branch. Manager reviews `docs/diagram-acceptance` at `509d480`. [PR #6](https://github.com/MOSCOO7/SmartPlateDEPI/pull/6) · [PR #26](https://github.com/MOSCOO7/SmartPlateDEPI/pull/26) |
| 10. Test plan and test cases | Waiting for manual testing | Verified 59 cases covering 44 requirements. The XLSX and CSV can be imported into Google Sheets. The team records actual phone results and reviews the two current failures. [PR #7](https://github.com/MOSCOO7/SmartPlateDEPI/pull/7) · [Execution report](https://github.com/MOSCOO7/SmartPlateDEPI/blob/docs/test-plan-and-cases/docs/testing/test_execution_report.md) |
| 11. Unit and widget tests | Waiting for manager approval | 384 passed. Result cards and Arabic RTL passed. History geometry passed at five phone and tablet breakpoints. `feature/unit-widget-tests` commit `15c24f8` is merged into the screen branch. Manager reviews `test/history-grid-acceptance` at `7b6ff91`. [PR #8](https://github.com/MOSCOO7/SmartPlateDEPI/pull/8) · [PR #14](https://github.com/MOSCOO7/SmartPlateDEPI/pull/14) |
| 12. Bug reports and fixes | Waiting for external permissions | Twelve verified fixes have closed issues. `fix/bug-reports-and-fixes` at `e2b7b66` links all 13 findings to the issue tracker. The manager reviews the fixes and confirms disposition of the open Firebase issue. [PR #9](https://github.com/MOSCOO7/SmartPlateDEPI/pull/9) · [GitHub Issues](https://github.com/MOSCOO7/SmartPlateDEPI/issues) |
| 13. Present app logic and quality | Waiting for manual testing | Editable 12-slide PowerPoint and five-minute notes include the 2,259 kcal example, Log, Check, reports and tested results. Mohamed rehearses with a timer and presents. Original presentation `c295e8b` merged into the bug-fix branch. [PR #10](https://github.com/MOSCOO7/SmartPlateDEPI/pull/10) · [Presentation follow-up](https://github.com/MOSCOO7/SmartPlateDEPI/pull/27) |
| 14. All my work is complete | Waiting for manager approval | Review the release order below. Confirm the remaining external checks or record acceptance, verify the delivered work and README links in `main`, and then tick the dashboard boxes. [PR #11](https://github.com/MOSCOO7/SmartPlateDEPI/pull/11) |

The earlier reviews cover the [Dio client and interceptors](https://github.com/MOSCOO7/SmartPlateDEPI/pull/1), [body calculator](https://github.com/MOSCOO7/SmartPlateDEPI/pull/2), and [Riverpod lifecycle, repositories, meal logging, daily totals and period reports](https://github.com/MOSCOO7/SmartPlateDEPI/pull/3). The integrated branch also includes [external food lookup and wellness advice](https://github.com/MOSCOO7/SmartPlateDEPI/pull/4).

## Production wiring and observed results

| Screen | Production logic |
| --- | --- |
| Login and setup | Firebase Google sign-in sets the active UID. Onboarding reads the active profile and saves through the Firestore profile repository. |
| Today and History | Riverpod watches UID-scoped meal streams. Derived providers calculate the daily totals and the chosen date range. History filters those meals and opens the stored meal details. |
| Log and Check | The parser uses local rules and eligible Gemini parsing. The logging service resolves catalog or external food matches, validates quantities and builds the nutrient preview. Check projects against the current day and target. The explicit Save action writes to the active UID. |
| Swaps and Reports | Swaps uses the current profile, secure key settings and wellness advisor. Reports watches the weekly and monthly nutrition providers. Profile edits and secure key controls are available from Reports. |
| Camera and barcode | The app displays these as coming-soon features. The covered entry path accepts typed descriptions. |

- Dependency resolution passed. Flutter analysis reported zero errors, zero warnings and 30 informational SDK deprecations.
- All 384 tests passed. Coverage was 3,558 of 4,506 measured lines across 68 files (78.96%). Calculator 38/38, meal logging 125/136, daily nutrition 63/67 and reports 76/77.
- The same full development journey was rebuilt and passed again on Pixel 6 (emulator-5554) at local verification revision `9a79806`. One Android integration test passed.
- The default debug APK was previously installed and displayed Google sign-in after Firebase initialized. The latest fetched configuration still differs from the APK certificate. The emulator journey and automated tests use in-memory accounts, mocked network responses or a local food catalog.
- The 59-case catalog has 30 Pass, 2 Fail, 7 Blocked and 20 Not executed. Custom food and recipe authoring is a draft scope gap. The four measured nutrition calculation files reach 302/318 lines (94.97%). The manager needs to agree the exact coverage scope and record the remaining requirements disposition.

## Firebase and live verification

1. In the authorized Firebase Console project, open **Project settings → Your apps** and select Android package `com.smartplate.smartplate`.
2. Add SHA-1 `E0:9C:34:4F:51:26:2B:DD:A4:CA:96:CF:9C:73:FC:07:DF:58:CA:A1` and SHA-256 `0A:A9:2D:5B:8E:FD:FB:65:78:A8:EF:A6:32:2A:84:D9:4C:AB:D8:62:8A:64:7E:7E:55:44:AE:DB:4F:8E:49:71`. Confirm the certificate with `apksigner verify --print-certs` on the actual APK if signing changes.
3. Under **Authentication → Sign-in method**, enable Google and set the project support email if prompted. Download the refreshed Android configuration to `android/app/google-services.json` and rebuild the default entry point.
4. Use two authorized test accounts. Sign in with account A, save a profile and meal, restart or sign in on a second device, and check that both persist. Sign out and sign in with B. Verify B cannot see A’s data or reopen routes from A. Test Airplane Mode, reconnect and verify offline writes appear exactly once.
5. Enter an authorized Gemini key in the app’s secure settings and exercise parsing and Swaps. Test external food lookup with the team’s approved API configuration. Record the outcomes in the test-case workbook and update issue #23 after confirming the Firebase fix.

[Firebase Android Google sign-in setup](https://firebase.google.com/docs/auth/android/google-signin) · [Firebase issue #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## Recommended manager merge order

PR #5 is already in `main`. PRs #6 and #8 landed later on `feature/screen-integration`; PR #10 landed on `fix/bug-reports-and-fixes`. Use merge commits for the stacked branches so GitHub retains ancestry and already-reviewed diffs stay identifiable.

1. Approve and merge the independent reviews [#26 diagrams](https://github.com/MOSCOO7/SmartPlateDEPI/pull/26), [#7 test plan](https://github.com/MOSCOO7/SmartPlateDEPI/pull/7), and [#14 History tests](https://github.com/MOSCOO7/SmartPlateDEPI/pull/14) into `feature/screen-integration`.
2. Review [#11 handover](https://github.com/MOSCOO7/SmartPlateDEPI/pull/11) and merge it into `docs/presentation-acceptance`.
3. Merge the [presentation follow-up](https://github.com/MOSCOO7/SmartPlateDEPI/pull/27) to `fix/bug-reports-and-fixes`.
4. Merge [#9 bug fixes](https://github.com/MOSCOO7/SmartPlateDEPI/pull/9) to `feature/screen-integration`.
5. Open the promotion PR from `feature/screen-integration` to `main`, verify it contains the already reviewed delivery stack, repeat the required checks, and merge with manager approval.
6. Verify the diagram and test artifacts, issue links and presentation open from the README in `main`. Confirm all earlier dashboard items, ensure phone testing and presentation rehearsal are recorded, and resolve or explicitly accept outstanding external gates before ticking the final box.

Keep each base branch until its dependent reviews are merged. Local Gradle settings and debug files are excluded from the PRs. The separate verification branches preserve the existing commits and the teammate’s merges.
