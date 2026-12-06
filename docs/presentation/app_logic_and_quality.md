# SmartPlate app logic and quality

**Mohamed Hesham Ismail Ibrahim · SmartPlate project presentation**

SmartPlate helps people record meals, compare their intake with a daily calorie target, and review weekly and monthly patterns. The interface supports English and Arabic with right-to-left layout, plus light, dark, OLED and system appearance.

## My contribution

I implemented the shared Dio client and interceptors, body calculator, repository and Riverpod state management, meal logging, daily nutrition and planned meal checks, and report calculation. I connected Yassin's UI to that logic and reused Ahmed's external food lookup and wellness advice. I added automated verification, reviewed the remaining defects and prepared the architecture and QA evidence for review.

## Application flow

1. Firebase Authentication selects login, onboarding or the account-scoped navigation shell. The separate debug entry point selects in-memory repositories.
2. Riverpod supplies profile and meal streams and derives the daily target, current total and report data. Repository interfaces let the same screens work with Firestore and development fixtures.
3. The calculator uses BMI, Mifflin-St Jeor BMR, activity-based energy expenditure and the selected weight goal. The reference profile calculates 24.69 BMI, a BMR of 1,780 kcal, daily energy expenditure of 2,759 kcal, and a loss target of 2,259 kcal.
4. Known foods parse through local rules, including Arabic and English. Gemini handles eligible requests when a key is configured. The logging service resolves the food, confirms ambiguous matches, validates portions and units, and scales nutrients from each food's available values.
5. Saving a meal updates the user's Today, History and Reports streams. Check adds planned calories to the current consumed amount and shows the target result. The user controls whether to save the preview.
6. Reports query the last seven or thirty calendar days. Logged-day averages and compliance use meal records. A chart gap represents a day with no log.
7. The shared client applies timeouts, allowed retries and debug-safe logging. User-supplied Gemini keys live in device-local secure storage. Settings show masked values and typed results for a key test.

## Quality evidence

| Check | Result on `376c1a2` |
| --- | --- |
| Full automated suite with coverage | 379 passed and zero failed. Includes seven widget cases and the full development journey. |
| Analyzer | Zero errors, zero warnings, 29 informational notices. |
| Line coverage | 3,551 of 4,506 measured lines across 68 files, or 78.81%. Calculator coverage is 38 of 38 measured lines. |
| Android development verification | A debug build installed and displayed setup. The Android integration runs reached History after setup and meal checking. The device runner could not locate the saved row after search. The full development journey passed under the widget runner. |
| Live production verification | Firebase Google OAuth and production persistence need approved configuration and test access. Live Gemini and remote nutrition lookups need authorized credentials. |

The defect review addressed a first-use meal-loading stall, account-scoped route cleanup, repository update races, profile merging, target and BMI presentation, and key feedback. The seven- and thirty-day report views preserve missing entries. The test plan tracks additional verification for offline synchronization, performance, accessibility and iOS.

## Presentation materials

- [Speaking script](speaker_notes.md)
- [Demo script](demo_script.md)
- [Questions and answers](questions_and_answers.md)
- [PowerPoint deck](SmartPlate_App_Logic_and_Quality.pptx)
- [Diagrams review](https://github.com/MOSCOO7/SmartPlateDEPI/pull/6)
- [Test plan review](https://github.com/MOSCOO7/SmartPlateDEPI/pull/7)
- [Automated tests](https://github.com/MOSCOO7/SmartPlateDEPI/pull/8)
- [Bug reports and fixes](https://github.com/MOSCOO7/SmartPlateDEPI/pull/9)
