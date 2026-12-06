# SmartPlate screen integration

## Entry points and navigation

| Entry point | Data and routing |
| --- | --- |
| `lib/main.dart` | Initializes Firebase and retains the external-food lookup override. The auth stream selects Google login, calorie-profile setup, or the authenticated shell. |
| `lib/main_dev.dart` | Debug-only entry point. It starts with an empty in-memory profile and the fake food and meal repositories. A process restart clears development data. |
| Authenticated shell | A navigator keyed by user ID owns profile editing, saved meal details, and meal entry routes. The indexed tab stack retains state between Today, History, Swaps, and Reports. Reports and onboarding expose production sign-out. |

## Data on each screen

- Onboarding uses the body calculator and saves through the profile repository. Editing prefills the body, goal, activity, and dietary restriction fields and preserves account metadata. New profiles store entered age in `ageYears`. Existing records with `birthDate` can derive an age for editing and keep their stored date during a save.
- Today displays real meal and nutrition totals. The shared report date provider supplies the local calendar date. The ring caps visual progress at 100% and shows the amount above the target explicitly.
- Log and Check share parsing, food resolution, nutrition validation, and preview. Ambiguous matches are presented for confirmation. Supported serving names, grams, and milliliters can be entered in the description. Check computes a projection from the current daily summary. Saving requires the explicit action and retries reuse the same meal document ID.
- History queries the current user's local date interval. Search matches meal types and both food-name languages. Opening a card shows that stored meal and its item quantities and totals.
- Reports display a seven- or thirty-day interval, logged-day average, target compliance, trend, and available profile weight. Blank chart positions represent days with no log, and monthly charts scroll horizontally. Macro percentages use the energy share of protein, carbohydrate, and fat.
- Swaps reuses the wellness advisor and displays its safety response when a suggestion is declined. Reports contains obscured key entry, masked storage status, typed key-test results, and confirmed deletion. Gemini keys use device-local secure storage shared by this app installation.
- Photo and barcode scanning are marked as coming soon. The profile model provides current weight and the three goal categories.

## Review and verification

Run `flutter pub get`, `flutter analyze --no-fatal-infos`, and `flutter test`. The debug development app can be run with `flutter run -t lib/main_dev.dart`.

1. Use a 30-year-old male profile, 180 cm, 80 kg, moderately active, with a loss goal. The calculated target is 2,259 kcal.
2. In Log, enter `100 g cooked rice, 150 g chicken breast`. The development foods yield 377.5 kcal, 49.2 g protein, 28.2 g carbohydrate, and 5.7 g fat.
3. Save once and confirm the same meal appears on Today and History. Open the stored details.
4. In Check, enter `100 g cooked rice`. The preview adds 130 kcal to the daily projection. Return without saving and verify the meal count.
5. Change the Reports period to Month, open profile editing, check Swaps with no key, and try Arabic and each appearance preference.

### Automated checks

Dependency resolution succeeded with Flutter 3.50.1 and Dart 3.14.0. The 363 existing tests passed. Static analysis reported 28 informational deprecation notices and zero warnings or errors.

### Development verification

The debug APK built and installed on emulator-5554 and displayed the first setup step. The later widget run reproduced a first-use meal preview stall and verified the fix. The meal screen now watches the parser for the life of its route, so the food stream can finish loading. Twelve targeted widget and unit tests passed, including onboarding, Log, Check, History, both report periods, and the key settings outcomes. Full device interaction remains pending.

### Production sign-in

The debug APK inspected on 6 December 2026 has a signing fingerprint that differs from the Android OAuth entry in the local Firebase configuration. The Firebase administrator should compare the certificate of the test build with the registration for `com.smartplate.smartplate`, register the correct debug SHA-1, confirm Google is enabled, and provide the refreshed configuration. Rebuild, then verify Google sign-in, profile and meal persistence, sign-out, and a second test account. [Firebase Android Google sign-in setup](https://firebase.google.com/docs/auth/android/google-signin)

Gemini and external food services require live verification using authorized credentials and network access. The fake repository workflow verifies local application behavior.
