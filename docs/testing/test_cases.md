# SmartPlate test cases

The workbooks contain the same 59 case IDs and outcomes. See the [latest execution report](test_execution_report.md) for the tested revision and phone checklist. A Pass applies to the evidence described in the Actual result field.

[XLSX workbook](test_cases.xlsx) · [Google Sheets import CSV](test_cases.csv)

## TC-001

**Android entry point opens onboarding**

- **Requirements** FR-01, NFR-02
- **Feature** Authentication
- **Priority and type** P0 · Manual
- **Preconditions** Development APK installed; fresh process
- **Test data** emulator-5554
- **Steps** Launch MainActivity and inspect visible controls
- **Expected result** First setup step is rendered with the name and language controls
- **Status** Pass
- **Actual result** ADB exposed the step 1 onboarding controls after install and startup
- **Evidence or entry point** [main_dev.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/main_dev.dart)

## TC-002

**Google sign-in and first profile route**

- **Requirements** FR-01
- **Feature** Authentication
- **Priority and type** P0 · Live integration
- **Preconditions** Registered debug fingerprint and authorized test account
- **Test data** New account A
- **Steps** Open production app; sign in; confirm initial route and user document
- **Expected result** Firebase accepts Google credential and routes first-time user to setup
- **Status** Blocked
- **Actual result** Debug APK fingerprint differs from local Android OAuth configuration
- **Evidence or entry point** [auth_service.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/logic/auth_service.dart)
- **GitHub issues** [SP-011 · #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## TC-003

**Sign out from onboarding and Reports**

- **Requirements** FR-01, NFR-08
- **Feature** Authentication
- **Priority and type** P0 · Live integration
- **Preconditions** Authenticated account with known profile
- **Test data** Account A
- **Steps** Sign out from Reports; sign back in on an incomplete test profile; sign out from setup
- **Expected result** Login returns and authenticated routes close in both flows
- **Status** Blocked
- **Actual result** Live Google sign-in and authorized test setup pending
- **Evidence or entry point** [smart_plate_app.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/app/smart_plate_app.dart)
- **GitHub issues** [SP-011 · #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## TC-004

**Complete onboarding and save a profile**

- **Requirements** FR-02, FR-07
- **Feature** Profile
- **Priority and type** P0 · Development flow or widget
- **Preconditions** Fresh fake profile repository
- **Test data** Male, 30, 180 cm, 80 kg, moderate, lose
- **Steps** Enter all inputs; confirm preview; save; open Today
- **Expected result** Target is 2259 kcal and profile appears on Today
- **Status** Pass
- **Actual result** The development journey saved age 30, a target of 2,259 kcal and a 74 kg optional goal, then opened Today.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)
- **GitHub issues** [SP-006 · #18](https://github.com/MOSCOO7/SmartPlateDEPI/issues/18), [SP-007 · #19](https://github.com/MOSCOO7/SmartPlateDEPI/issues/19), [SP-010 · #22](https://github.com/MOSCOO7/SmartPlateDEPI/issues/22)

## TC-005

**Prefill and save or cancel edits**

- **Requirements** FR-02, FR-03
- **Feature** Profile
- **Priority and type** P1 · Widget
- **Preconditions** Existing demo profile with identity and restrictions
- **Test data** Very active, vegetarian, reported age or legacy birth date
- **Steps** Open Edit; check all fields; cancel one draft; reopen and save updated weight
- **Expected result** Cancel keeps original data; save updates target and preserves account metadata
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [onboarding_screen.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/onboarding/onboarding_screen.dart)
- **GitHub issues** [SP-006 · #18](https://github.com/MOSCOO7/SmartPlateDEPI/issues/18), [SP-008 · #20](https://github.com/MOSCOO7/SmartPlateDEPI/issues/20)

## TC-006

**Target weight field and persistence**

- **Requirements** FR-02
- **Feature** Profile
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Inspect baseline model, repository and form
- **Test data** Current 80 kg; target 75 kg
- **Steps** Review form fields, serialization and profile model
- **Expected result** A target weight can be entered and reloaded
- **Status** Pass
- **Actual result** The optional 74 kg target was entered and read from the profile repository. Production reload is covered by TC-034.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)
- **GitHub issues** [SP-010 · #22](https://github.com/MOSCOO7/SmartPlateDEPI/issues/22)

## TC-007

**BMI and healthy range logic**

- **Requirements** FR-04
- **Feature** Calculator
- **Priority and type** P1 · Unit
- **Preconditions** Calculator fixture
- **Test data** 80 kg, 180 cm plus category boundary values
- **Steps** Run BMI and category tests
- **Expected result** BMI rounds to 24.69 and category boundaries are valid
- **Status** Pass
- **Actual result** BMI calculations and category tests passed
- **Evidence or entry point** [calculator_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/calculator_test.dart)

## TC-008

**BMI and healthy range visible in profile**

- **Requirements** FR-04
- **Feature** Calculator
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Onboarding preview and Reports source
- **Test data** 80 kg, 180 cm
- **Steps** Inspect the nutrition plan preview and profile display
- **Expected result** BMI and corresponding category or healthy range appear
- **Status** Pass
- **Actual result** The onboarding preview showed 24.7 and Healthy range for the reference profile.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)
- **GitHub issues** [SP-010 · #22](https://github.com/MOSCOO7/SmartPlateDEPI/issues/22)

## TC-009

**Reference BMR, activity and target**

- **Requirements** FR-05, FR-06, FR-07
- **Feature** Calculator
- **Priority and type** P0 · Unit
- **Preconditions** Calculator test fixtures
- **Test data** Male 30, 80 kg, 180 cm and moderate; lose, maintain, gain
- **Steps** Compute each result; run activity-factor and calorie-floor tests
- **Expected result** BMR 1780, TDEE 2759 and loss target 2259; valid maintenance and gain targets
- **Status** Pass
- **Actual result** Calculator regression tests for BMR, activity multipliers, goal adjustments and floors passed
- **Evidence or entry point** [calculator_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/calculator_test.dart)
- **GitHub issues** [SP-013 · #25](https://github.com/MOSCOO7/SmartPlateDEPI/issues/25)

## TC-010

**Invalid measurement and age rejection**

- **Requirements** FR-02, FR-05
- **Feature** Calculator
- **Priority and type** P0 · Unit
- **Preconditions** Calculator tests enabled
- **Test data** Zero, negative, NaN, infinity and under 18
- **Steps** Submit each invalid input to the appropriate calculator API
- **Expected result** Validation rejects values before using them
- **Status** Pass
- **Actual result** Calculator invalid-age and non-finite measurement cases passed
- **Evidence or entry point** [calculator_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/calculator_test.dart)

## TC-011

**Invalid onboarding controls**

- **Requirements** FR-02, NFR-05
- **Feature** Profile
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Fresh setup
- **Test data** Blank name, age 17, zero height and invalid weight; then valid values
- **Steps** Enter invalid values; inspect Continue; correct fields and accept disclaimer
- **Expected result** Continue is disabled until inputs and disclaimer are valid
- **Status** Not executed
- **Actual result** Continue stayed disabled with empty fields and age 17. This case still needs the zero-height and invalid-weight input matrix.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)

## TC-012

**Egyptian catalog and Arabic search**

- **Requirements** FR-08
- **Feature** Foods
- **Priority and type** P1 · Unit
- **Preconditions** Seeded catalog fixtures
- **Test data** Taameya, falafel and Arabic spelling variants
- **Steps** Search known names, normalized variants and missing terms
- **Expected result** Matches preserve food nutrition and omit unrelated dishes
- **Status** Pass
- **Actual result** Food search with Arabic variant and English alias passed
- **Evidence or entry point** [widget_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/widget_test.dart)

## TC-013

**Portion scaling and unit mismatch**

- **Requirements** FR-09, FR-15
- **Feature** Foods
- **Priority and type** P0 · Unit
- **Preconditions** Food service and model fixtures
- **Test data** Baladi bread 2 loaves, rice grams, milk milliliters
- **Steps** Convert portions and compare equivalent weights; reject incompatible units
- **Expected result** Named portions scale exactly and units match the food
- **Status** Pass
- **Actual result** Portion equivalence and service validation tests passed
- **Evidence or entry point** [meal_logging_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/meal_logging_service_test.dart)

## TC-014

**Confirm ambiguous food match**

- **Requirements** FR-09, FR-13
- **Feature** Foods
- **Priority and type** P1 · Widget
- **Preconditions** Two distinct fixture foods share a query
- **Test data** Partial food name and quantities
- **Steps** Calculate; close once; repeat and confirm a candidate
- **Expected result** No preview is accepted until a candidate is confirmed
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [log_meal_sheet.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/log_meal/log_meal_sheet.dart)

## TC-015

**Create and reuse custom foods and homemade recipes**

- **Requirements** FR-10
- **Feature** Foods
- **Priority and type** P1 · Source review
- **Preconditions** Inspect production routes and custom food repository
- **Test data** New user-authored dish with portions
- **Steps** Review current user-facing actions and supported persistence
- **Expected result** User can create and retrieve a custom food and a saved recipe
- **Status** Fail
- **Actual result** Automatic external-food cache exists; user-authored food and recipe editor routes are absent
- **Evidence or entry point** [custom_foods_repository.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/logic/repositories/custom_foods_repository.dart)

## TC-016

**Offline rules for English and Arabic**

- **Requirements** FR-11, FR-12
- **Feature** Parsing
- **Priority and type** P0 · Unit
- **Preconditions** Known food fixtures; no saved key
- **Test data** Known foods, Arabic digit and unit forms
- **Steps** Parse inputs through local rules and inspect each item
- **Expected result** Food, units and quantities resolve without Gemini
- **Status** Pass
- **Actual result** Existing rule and hybrid parser fixtures passed
- **Evidence or entry point** [meal_parser_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/meal_parser_test.dart)

## TC-017

**Gemini output schema and fallback**

- **Requirements** FR-12, NFR-11
- **Feature** Parsing
- **Priority and type** P0 · Unit
- **Preconditions** Fake HTTP adapter and parser fixture
- **Test data** Valid structured reply, invalid JSON, invalid units and unsafe quantities
- **Steps** Submit hard input, assert structured success, then replace reply with each failure
- **Expected result** Valid items parse; unusable results produce typed errors
- **Status** Pass
- **Actual result** Hybrid parser and Gemini response validation cases passed
- **Evidence or entry point** [meal_parser_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/meal_parser_test.dart)

## TC-018

**External lookup and reuse**

- **Requirements** FR-13
- **Feature** Foods
- **Priority and type** P1 · Unit
- **Preconditions** Fake nutrition clients and scoped custom repository
- **Test data** Local miss and packaged item with Open Food Facts failure
- **Steps** Search; verify external fallback and cached repeat
- **Expected result** Lookup prefers a saved food and retries an eligible fallback; unrelated results are excluded
- **Status** Pass
- **Actual result** Cache reuse, Open Food Facts/USDA fallback and near-match rejection passed
- **Evidence or entry point** [food_lookup_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/food_lookup_test.dart)

## TC-019

**Live remote nutrition lookup**

- **Requirements** FR-13
- **Feature** Foods
- **Priority and type** P1 · Live integration
- **Preconditions** Authorized food lookup access and stable internet
- **Test data** Shared-catalog miss with known external result
- **Steps** Search, choose returned result, review nutrients and re-query
- **Expected result** Valid food appears and source plus user-scoped cache are consistent
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [food_lookup_service.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/logic/services/food_lookup_service.dart)

## TC-020

**Review and revise a meal preview**

- **Requirements** FR-14, FR-15
- **Feature** Meals
- **Priority and type** P1 · Widget
- **Preconditions** Development profile and known fixtures
- **Test data** 100 g cooked rice, 150 g chicken breast
- **Steps** Calculate; compare visible items and amounts; revise description and recalculate
- **Expected result** Preview shows 377.5 kcal, 49.2 g protein, 28.2 g carbs, 5.7 g fat; changed input invalidates stale preview
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [log_meal_sheet.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/log_meal/log_meal_sheet.dart)
- **GitHub issues** [SP-001 · #12](https://github.com/MOSCOO7/SmartPlateDEPI/issues/12)

## TC-021

**Confirm persistence of validated nutrition**

- **Requirements** FR-15, FR-20
- **Feature** Meals
- **Priority and type** P0 · Unit
- **Preconditions** MealLoggingService and fake repository available
- **Test data** Valid parsed food and invalid quantities
- **Steps** Build and save valid meal; attempt invalid meal; read repository
- **Expected result** Stored item macros and calories are correct and invalid data is rejected
- **Status** Pass
- **Actual result** Meal logging and validation suites passed
- **Evidence or entry point** [meal_logging_validation_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/meal_logging_validation_test.dart)
- **GitHub issues** [SP-007 · #19](https://github.com/MOSCOO7/SmartPlateDEPI/issues/19)

## TC-022

**Suppress duplicate submit and retry safely**

- **Requirements** FR-20, NFR-08
- **Feature** Meals
- **Priority and type** P0 · Widget
- **Preconditions** Fake repository write held pending
- **Test data** One calculated meal
- **Steps** Press Save twice rapidly; complete write; inspect calls and saved records
- **Expected result** One write completes and one record is visible
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [log_meal_sheet.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/log_meal/log_meal_sheet.dart)

## TC-023

**Calculate consumed and remaining values**

- **Requirements** FR-16, FR-17
- **Feature** Daily
- **Priority and type** P0 · Unit
- **Preconditions** Nutrition service has a positive target and dated meal fixtures
- **Test data** Current-day meals and an out-of-day meal
- **Steps** Summarize today and verify item totals and remaining amount
- **Expected result** Only local-day meals count; remaining equals target minus consumed
- **Status** Pass
- **Actual result** Daily nutrition summary cases passed
- **Evidence or entry point** [daily_nutrition_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/daily_nutrition_service_test.dart)
- **GitHub issues** [SP-003 · #15](https://github.com/MOSCOO7/SmartPlateDEPI/issues/15)

## TC-024

**Check a within-target meal without a write**

- **Requirements** FR-18, FR-19, FR-20
- **Feature** Daily
- **Priority and type** P0 · Development flow or widget
- **Preconditions** Profile and current-day meal already saved
- **Test data** 130 kcal planned rice meal
- **Steps** Open Check; calculate; return without saving; inspect Today and repository
- **Expected result** Projection increases by 130 kcal; consumed total and meal count remain the same
- **Status** Pass
- **Actual result** The projection was 507.5 kcal and Within target. Back left exactly one stored meal, the one logged beforehand.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)

## TC-025

**Over-target and missing target results**

- **Requirements** FR-19
- **Feature** Daily
- **Priority and type** P0 · Unit
- **Preconditions** DailyNutritionService fixtures
- **Test data** Projected amount above a target, then null target
- **Steps** Check each fixture and inspect status and projected calories
- **Expected result** Overage is precise; absent target has its own result
- **Status** Pass
- **Actual result** Over-target and no-target service cases passed
- **Evidence or entry point** [daily_nutrition_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/daily_nutrition_service_test.dart)

## TC-026

**Over-target warning on Check screen**

- **Requirements** FR-19, NFR-05
- **Feature** Daily
- **Priority and type** P1 · Widget
- **Preconditions** Configured target and high-calorie fixture
- **Test data** Logged calories plus a preview above the daily target
- **Steps** Open Check; calculate; inspect warning and explicit save option
- **Expected result** Overage and projection are visible and the meal is unsaved
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [log_meal_sheet.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/log_meal/log_meal_sheet.dart)

## TC-027

**Render stored meals and filter by food or slot**

- **Requirements** FR-20
- **Feature** History
- **Priority and type** P1 · Widget
- **Preconditions** Current and prior day meals
- **Test data** Arabic rice, chicken lunch and milk breakfast
- **Steps** Open Today then History; switch Day/Week; search Arabic and meal type; open result
- **Expected result** Filters and search select correct meals and the stored detail opens
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [history_screen.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/history/history_screen.dart)
- **GitHub issues** [SP-002 · #13](https://github.com/MOSCOO7/SmartPlateDEPI/issues/13), [SP-012 · #24](https://github.com/MOSCOO7/SmartPlateDEPI/issues/24)

## TC-028

**Weekly average and days within target**

- **Requirements** FR-24
- **Feature** Reports
- **Priority and type** P1 · Unit
- **Preconditions** NutritionReportsService fixture
- **Test data** Two logged days, five empty days and positive target
- **Steps** Generate weekly report; check dates, average and compliance counts
- **Expected result** Seven dates, logged average, and unlogged days excluded from compliance
- **Status** Pass
- **Actual result** Weekly dates, averages and within-target classification passed
- **Evidence or entry point** [nutrition_reports_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/nutrition_reports_service_test.dart)

## TC-029

**Monthly date range and trend**

- **Requirements** FR-25
- **Feature** Reports
- **Priority and type** P1 · Unit
- **Preconditions** NutritionReportsService fixture
- **Test data** Thirty calendar days with increasing and decreasing target gaps
- **Steps** Generate monthly report; inspect dates and classified trend
- **Expected result** Thirty entries and trend matches actual logged-day differences
- **Status** Pass
- **Actual result** Monthly period and trend cases passed
- **Evidence or entry point** [nutrition_reports_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/nutrition_reports_service_test.dart)

## TC-030

**Switch periods and distinguish missing data**

- **Requirements** FR-24, FR-25, NFR-03
- **Feature** Reports
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Weekly and monthly fake history
- **Test data** Empty intervals and one known meal day
- **Steps** Open Reports; switch periods; inspect chart, averages and any overflow
- **Expected result** Periods change; unlogged days have gaps; empty average shows a missing value
- **Status** Not executed
- **Actual result** The report changed from 7 to 30 points. The weekly chart kept six missing days empty. The empty average and narrow-layout overflow remain to check.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)
- **GitHub issues** [SP-004 · #16](https://github.com/MOSCOO7/SmartPlateDEPI/issues/16)

## TC-031

**Support tips, restricted recipes and safety stops**

- **Requirements** FR-21, FR-22, NFR-13
- **Feature** Wellness
- **Priority and type** P0 · Unit
- **Preconditions** WellnessAdvisor with fake Gemini adapter
- **Test data** Recipe with forbidden ingredient and a safety-flagged request
- **Steps** Request advice under restrictions; assert unsafe replies are rejected
- **Expected result** Safe suggestions renderable; disallowed material stops with fixed safe guidance
- **Status** Pass
- **Actual result** Wellness advisor tests for restrictions and safety stops passed
- **Evidence or entry point** [wellness_advisor_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/wellness_advisor_test.dart)
- **GitHub issues** [SP-009 · #21](https://github.com/MOSCOO7/SmartPlateDEPI/issues/21)

## TC-032

**Three relevant snack alternatives with reasons**

- **Requirements** FR-23, FR-28
- **Feature** Wellness
- **Priority and type** P1 · Live integration
- **Preconditions** Authorized Gemini key and valid profile
- **Test data** Suggest alternatives for a familiar snack with vegetarian restriction
- **Steps** Generate snack swaps; count options and check reasons plus restrictions
- **Expected result** Exactly three relevant, explained options honor the restriction
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [wellness_advisor.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/ai/wellness_advisor.dart)

## TC-033

**Missing-key guidance**

- **Requirements** FR-21, FR-27, NFR-05
- **Feature** Wellness
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Fake profile; empty API key store
- **Test data** Daily tip fixture with no key
- **Steps** Open Swaps and generate a daily tip
- **Expected result** Settings guidance appears and advisor receives no request
- **Status** Pass
- **Actual result** Swaps showed the prompt to add a Gemini key and Settings showed No key saved. The key-gating behavior is checked by the widget flow.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)

## TC-034

**Two-device persistence for one account**

- **Requirements** FR-26, NFR-08
- **Feature** Sync
- **Priority and type** P0 · Live integration
- **Preconditions** Test account A on two authenticated devices
- **Test data** Save one identifiable test meal
- **Steps** Create meal on device 1; observe History and Reports on device 2
- **Expected result** Saved meal and updated totals appear on both within test timeout
- **Status** Blocked
- **Actual result** Live Firebase test-account flow pending
- **Evidence or entry point** [meals_repository.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/logic/repositories/meals_repository.dart)
- **GitHub issues** [SP-011 · #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## TC-035

**Save, mask, test and delete secure key**

- **Requirements** FR-27, NFR-06
- **Feature** API key
- **Priority and type** P0 · Unit
- **Preconditions** Fake secure store and Gemini adapter
- **Test data** Format-valid fake key and HTTP 200
- **Steps** Save, reload, test, then delete; inspect settings state
- **Expected result** Masked value only in state, test works, and deletion clears key
- **Status** Pass
- **Actual result** Settings controller PASS for masked persistence, test and deletion
- **Evidence or entry point** [api_key_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/api_key_test.dart)

## TC-036

**Interactive validation and delete confirmation**

- **Requirements** FR-27, NFR-05
- **Feature** API key
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Key settings with fake store
- **Test data** Empty input then format-valid fake key and successful test reply
- **Steps** Save empty; save valid; test; cancel deletion; confirm deletion
- **Expected result** Error is shown for empty input; result and masked key are visible; deletion requires confirmation
- **Status** Pass
- **Actual result** The widget exercise checked interactive key-test feedback and asked for confirmation before deleting the key.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)
- **GitHub issues** [SP-005 · #17](https://github.com/MOSCOO7/SmartPlateDEPI/issues/17)

## TC-037

**Restrict key attachment and mask logs**

- **Requirements** FR-28, NFR-07
- **Feature** API key
- **Priority and type** P0 · Unit
- **Preconditions** Dio fake adapters and logger capture
- **Test data** Gemini HTTPS, other host, insecure endpoint and explicit test header
- **Steps** Run matching/mismatching requests and inspect captured logs without exporting keys
- **Expected result** Key attaches only for permitted requests; header, query and body secrets are masked or omitted
- **Status** Pass
- **Actual result** Authentication and logging interceptor suites passed
- **Evidence or entry point** [auth_interceptor_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/network/auth_interceptor_test.dart), [logging_interceptor_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/network/logging_interceptor_test.dart)

## TC-038

**Distinguish invalid key, quota, offline and server errors**

- **Requirements** NFR-12
- **Feature** Network
- **Priority and type** P0 · Unit
- **Preconditions** Fake Dio adapter
- **Test data** 400 invalid, 403 forbidden, 429 quota, 500, timeout
- **Steps** Exercise key test and API error mapping for each fixture
- **Expected result** Each error maps to a specific result and safe text
- **Status** Pass
- **Actual result** Key test result and ApiException mapping suites passed
- **Evidence or entry point** [api_key_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/api_key_test.dart), [api_exceptions_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/network/api_exceptions_test.dart)

## TC-039

**Bounded retry and request eligibility**

- **Requirements** NFR-10
- **Feature** Network
- **Priority and type** P0 · Unit
- **Preconditions** Network client with fake delay and adapter
- **Test data** Transient timeout, HTTP 503, native POST without opt-in
- **Steps** Observe attempts and backoff between retries
- **Expected result** Eligible requests cap at three retries; ineligible requests run once
- **Status** Pass
- **Actual result** Retry interceptor regression suite passed
- **Evidence or entry point** [retry_interceptor_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/network/retry_interceptor_test.dart)

## TC-040

**Switch from account A to B with an open meal route**

- **Requirements** NFR-08
- **Feature** Isolation
- **Priority and type** P0 · Integration
- **Preconditions** Two separate profiles and meal histories
- **Test data** A meal visible only for account A
- **Steps** Open A route; sign out; sign in as B; inspect route stack and visible records
- **Expected result** Old route and meal disappear; only B records and profile are visible
- **Status** Blocked
- **Actual result** Live account-switch verification pending; deterministic injection planned
- **Evidence or entry point** [smart_plate_app.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/app/smart_plate_app.dart)
- **GitHub issues** [SP-011 · #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## TC-041

**Firestore owner and wrong-owner rules**

- **Requirements** NFR-08
- **Feature** Isolation
- **Priority and type** P0 · Rules integration
- **Preconditions** Approved Firebase test environment and two test UIDs
- **Test data** A profile, meal and custom food; B identity
- **Steps** Assert own read/write and denied access to other UID; verify shared foods read and client write denial
- **Expected result** Rules isolate owner data and protect shared foods
- **Status** Blocked
- **Actual result** Firebase rules execution environment and authorized test identities pending
- **Evidence or entry point** [firestore.rules](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/firestore.rules)
- **GitHub issues** [SP-011 · #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## TC-042

**Arabic RTL and English LTR**

- **Requirements** FR-29, NFR-04
- **Feature** Localization
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Development app on narrow device
- **Test data** Arabic and English, Arabic food and profile values
- **Steps** Switch language; check direction, navigation, date and input text; switch back
- **Expected result** Arabic uses RTL and translated labels; English returns to LTR
- **Status** Not executed
- **Actual result** Arabic rendered in RTL with a translated Today label and English returned to LTR in the widget. Keyboard, dates and text scale still need the phone pass.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)

## TC-043

**Light, dark, OLED and system modes**

- **Requirements** NFR-03, NFR-04
- **Feature** Appearance
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Configured development profile
- **Test data** All four modes and simulated OS dark setting
- **Steps** Switch each mode; verify theme and contrast on cards and navigation
- **Expected result** Each appearance applies consistently, including the device theme for system
- **Status** Not executed
- **Actual result** The widget exercised Light, Dark, OLED and System, including the distinct OLED background. Physical contrast and OS-theme switching remain on the phone list.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)

## TC-044

**Phone and tablet with increased font size**

- **Requirements** NFR-03
- **Feature** Layout
- **Priority and type** P1 · Widget and manual
- **Preconditions** Phone and tablet test sizes
- **Test data** 320 and 1024 logical pixels, 200 percent text size
- **Steps** Visit all tabs, monthly chart and setup steps in both languages
- **Expected result** Controls are reachable and essential text has no overlap or clipping
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [app_nav.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/widgets/app_nav.dart)

## TC-045

**Focus, labels, contrast and touch targets**

- **Requirements** NFR-05
- **Feature** Accessibility
- **Priority and type** P1 · Manual
- **Preconditions** Android TalkBack and keyboard navigation
- **Test data** Today, Log, key settings and Reports
- **Steps** Traverse actionable elements; inspect names, order, focus, contrast and activation
- **Expected result** Controls are discoverable, usable and visually readable
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [smart_plate_card.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/widgets/smart_plate_card.dart)

## TC-046

**Persist pending meal and synchronize after reconnect**

- **Requirements** NFR-09
- **Feature** Offline
- **Priority and type** P0 · Live integration
- **Preconditions** Signed-in cached test profile and controllable networking
- **Test data** One known meal, offline then online
- **Steps** Disable internet; log meal; inspect pending state; reconnect and query remote
- **Expected result** Meal is retained locally then appears remotely exactly once
- **Status** Blocked
- **Actual result** Authenticated Firestore and controlled connection needed
- **Evidence or entry point** [meals_repository.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/logic/repositories/meals_repository.dart)
- **GitHub issues** [SP-011 · #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## TC-047

**Loading, empty and recoverable repository error**

- **Requirements** NFR-05
- **Feature** States
- **Priority and type** P1 · Widget
- **Preconditions** Inject controllable profile and meal streams
- **Test data** Pending, empty snapshot and controlled stream error
- **Steps** Observe each state; retry error; deliver successful snapshot
- **Expected result** Progress, empty guidance and retry appear in the correct states
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [today_screen.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/today/today_screen.dart)
- **GitHub issues** [SP-003 · #15](https://github.com/MOSCOO7/SmartPlateDEPI/issues/15)

## TC-048

**Main tabs, sheet routes and Back**

- **Requirements** FR-16, FR-20, NFR-03
- **Feature** Navigation
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Development profile complete
- **Test data** Today, History, Swaps, Reports, Log and Check
- **Steps** Switch tabs; set History search; open meal entry; press Back; return to History
- **Expected result** Routes are reachable and tab-local search is preserved
- **Status** Pass
- **Actual result** The development flow opened the four main tabs, Log and Check, and retained History search through navigation.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)
- **GitHub issues** [SP-002 · #13](https://github.com/MOSCOO7/SmartPlateDEPI/issues/13), [SP-012 · #24](https://github.com/MOSCOO7/SmartPlateDEPI/issues/24)

## TC-049

**Day and period include correct local records**

- **Requirements** FR-16, FR-24, FR-25
- **Feature** Date boundaries
- **Priority and type** P0 · Unit
- **Preconditions** Local dates and dated meals in fake repository
- **Test data** First and last allowed dates and meals on adjacent days
- **Steps** Query daily and inclusive report ranges; verify membership
- **Expected result** Only meals inside the local calendar boundaries count
- **Status** Pass
- **Actual result** Daily, range and first-report-day tests passed
- **Evidence or entry point** [nutrition_reports_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/nutrition_reports_service_test.dart), [meals_repository_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/repositories/meals_repository_test.dart)

## TC-050

**Midnight rollover with app open**

- **Requirements** FR-16, FR-24, FR-25
- **Feature** Date boundaries
- **Priority and type** P0 · Provider and widget
- **Preconditions** Controllable clock or emulator test clock
- **Test data** Local 23:59:59 changing to 00:00:00
- **Steps** Observe Today, History and Reports before and after midnight
- **Expected result** Today starts a new day and period endpoints advance without using another day's meals
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [data_providers.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/logic/providers/data_providers.dart)

## TC-051

**Meal-analysis latency target**

- **Requirements** NFR-01
- **Feature** Performance
- **Priority and type** P1 · Manual performance
- **Preconditions** Stable online authorized test environment
- **Test data** Known meal plus remote lookup, five cold and five warm samples
- **Steps** Measure submission to usable preview and record elapsed time and conditions
- **Expected result** Preview is available within five seconds under defined normal conditions
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [log_meal_sheet.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/features/log_meal/log_meal_sheet.dart)

## TC-052

**iOS install and feature smoke**

- **Requirements** NFR-02
- **Feature** Compatibility
- **Priority and type** P1 · Device
- **Preconditions** Authorized iOS device or simulator and configuration
- **Test data** Same development fixtures as Android
- **Steps** Build and open iOS app; log a meal; visit History and Reports
- **Expected result** iOS flow works and supports the main app actions
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [main.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/lib/main.dart)

## TC-053

**Crash-free session rate**

- **Requirements** NFR-14
- **Feature** Quality
- **Priority and type** P1 · Metrics
- **Preconditions** Approved production-like instrumentation and representative test traffic
- **Test data** Session and fatal crash counts
- **Steps** Record sample period and compute crash-free percentage
- **Expected result** Crash-free session rate exceeds 99 percent for the defined sample
- **Status** Not executed
- **Actual result** —
- **Evidence or entry point** [SmartPlate_Requirements.pdf](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/docs/SmartPlate_Requirements.pdf)

## TC-054

**Nutrition calculation unit-test coverage**

- **Requirements** NFR-15
- **Feature** Quality
- **Priority and type** P1 · Development flow or widget
- **Preconditions** Flutter coverage tooling and scope agreed by team
- **Test data** Calculator, daily nutrition, reports and meal calculation files
- **Steps** Run Flutter coverage; compare hit and executable lines by file
- **Expected result** 100 percent of agreed nutrition calculation scope is covered
- **Status** Fail
- **Actual result** Calculator lines reached 38/38. Calculator, meal logging, daily nutrition and reports together reached 302/318 lines (94.97%). Confirm the agreed coverage scope with the manager.
- **Evidence or entry point** [calculator_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/calculator_test.dart), [nutrition_reports_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/nutrition_reports_service_test.dart)

## TC-055

**Empty meal submission**

- **Requirements** FR-11, FR-14, NFR-05, NFR-11
- **Feature** Meal entry
- **Priority and type** P0 · Widget and unit
- **Preconditions** Open Log a meal with an empty input and a fake meal repository.
- **Test data** Empty text and whitespace.
- **Steps** 1. Open Log a meal with an empty description. 2. Inspect Calculate nutrition. 3. Validate whitespace with the parser and try building a meal with zero rows.
- **Expected result** The button is disabled. The parser reports empty input and the service rejects an empty meal.
- **Status** Pass
- **Actual result** The widget disabled Calculate nutrition; the parser returned emptyInput and the service returned emptyMeal.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart), [meal_parser_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/meal_parser_test.dart), [meal_logging_validation_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/meal_logging_validation_test.dart)

## TC-056

**Oversized meal submission**

- **Requirements** FR-11, NFR-01, NFR-11
- **Feature** Meal entry
- **Priority and type** P1 · Unit
- **Preconditions** Use a configured parser with an instrumented API transport and the meal logging service.
- **Test data** 301 Arabic characters and 3,001 g cooked rice.
- **Steps** 1. Submit 301 characters and check API calls. 2. Submit a 3,001 g meal item to the logging service.
- **Expected result** The parser rejects overlong input before any AI call. The service rejects amounts above 3,000 g.
- **Status** Pass
- **Actual result** The parser returned inputTooLong and made zero API calls. The meal service returned invalidQuantity for 3,001 g.
- **Evidence or entry point** [meal_parser_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/meal_parser_test.dart), [meal_logging_service_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/services/meal_logging_service_test.dart)

## TC-057

**No internet during API request**

- **Requirements** FR-13, NFR-09, NFR-10, NFR-12
- **Feature** Connectivity
- **Priority and type** P0 · Unit and real phone
- **Preconditions** Use a simulated connection failure for automation. Sign in online before running the phone check.
- **Test data** Dio connectionError. On a phone, enable Airplane Mode after signing in.
- **Steps** 1. Send a lookup with no network. 2. Observe the error and retry. 3. On a phone, log a cached food offline; reconnect and check the saved log once.
- **Expected result** The transport maps the failure to a network error. On reconnect, the offline write appears once for the signed-in user.
- **Status** Blocked
- **Actual result** The simulated connectionError maps to the expected network exception. Production Airplane Mode and retry/sync need a signed-in test account.
- **Evidence or entry point** [api_exceptions_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/network/api_exceptions_test.dart)
- **GitHub issues** [SP-011 · #23](https://github.com/MOSCOO7/SmartPlateDEPI/issues/23)

## TC-058

**Missing AI key**

- **Requirements** FR-12, FR-21, FR-27, NFR-05
- **Feature** AI settings
- **Priority and type** P1 · Widget and integration
- **Preconditions** Open Swaps with a completed development profile and an empty key store.
- **Test data** Unset Gemini API key.
- **Steps** 1. Open Swaps. 2. Tap Generate suggestion. 3. Open Settings and read the key status.
- **Expected result** Swaps links the user to key setup and Settings displays No key saved.
- **Status** Pass
- **Actual result** The development journey displayed Add your Gemini API key in Settings first and No key saved.
- **Evidence or entry point** [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)

## TC-059

**Arabic meal input**

- **Requirements** FR-11, FR-29, NFR-04
- **Feature** Localization
- **Priority and type** P1 · Parser, widget and real phone
- **Preconditions** Use the Arabic rules parser and enable Arabic UI.
- **Test data** Arabic quantities, Arabic digits and attached conjunction.
- **Steps** 1. Parse the Arabic fixture with the rules parser. 2. Open the Arabic layout and check direction. 3. On a phone, enter an Arabic meal with the Arabic keyboard and inspect the preview.
- **Expected result** The rules parser resolves the fixture quantities and Arabic layout uses RTL. The physical keyboard preserves the meal description and expected preview.
- **Status** Not executed
- **Actual result** The parser fixture and RTL widget passed. Arabic keyboard-to-preview on a physical phone remains pending.
- **Evidence or entry point** [meal_parser_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/meal_parser_test.dart), [integrated_screens_test.dart](https://github.com/MOSCOO7/SmartPlateDEPI/blob/106f79a3641e2ec48bdc82caadb469a64f7172b0/test/features/integrated_screens_test.dart)
