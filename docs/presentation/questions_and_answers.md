# Examiner questions and answers

## Why Riverpod?

It keeps shared state out of screens. A dashboard can watch the daily summary and update when a meal changes. Tests can replace a provider with a controlled dependency.

## Why use repositories?

They give the feature a stable data interface. The same UI can watch a real Firestore repository in production and a fake repository in development. The separation makes it easier to test behavior without a network connection.

## How does the body calculator work?

BMI is weight in kilograms divided by squared height in meters. Mifflin-St Jeor estimates basal calorie expenditure from height, weight, age and sex. Multiplying by an activity factor gives daily expenditure, and the goal adjusts that value. Saved target weight is a profile preference.

## How are calories and macros calculated?

Each available food has nutrients for a known serving size. SmartPlate multiplies the nutrient values by actual amount divided by serving size. It adds the resulting calories, protein, carbohydrate and fat for each item.

## How do portions work?

Named portions have a size in grams or milliliters. The quantity is multiplied by the portion size. A food measured by weight and a food measured by volume stay in their supported units.

## What happens if a food is ambiguous or unknown?

The service first checks the food catalog. Matching candidates require a user choice when the result is ambiguous. Production can use supported external lookup on a catalog miss. An unresolved result gets clear feedback before the meal can be saved.

## How does Check before eating work?

The app adds the meal's preview calories to the calories already recorded today and compares the sum with the daily target. It shows the amount over the target when applicable. A meal write requires the user's explicit Save action.

## How do weekly and monthly reports work?

The date range covers seven or thirty calendar days, including today. The report shows nutritional totals, the average on logged days, target compliance and a trend when sufficient data exists. Days without logs are gaps on the chart.

## How are API keys protected?

The key is stored in the device's secure storage. The UI keeps the entry obscured and shows a masked saved value. The interceptor attaches it only to the intended HTTPS Gemini endpoint, and the network logger masks credential material.

## How do retries work?

The Dio interceptor retries eligible transient failures with increasing delays and a limit of three retries. Request methods and explicit retry settings determine eligibility. The app returns a typed error after the retry policy is exhausted.

## How are network or invalid-key errors displayed?

The networking layer classifies timeouts, unavailable services, quota issues and key errors. The UI turns those outcomes into clear feedback. Known foods can still use the local parsing path when a key is unavailable.

## What prevents invalid nutrition and duplicate saves?

The logging service validates quantity, unit and nutrient values before preview or persistence. The UI blocks concurrent save actions and retains the same meal ID for a retry.

## How is user data isolated?

Firebase auth provides the current UID. The profile, meal and custom-food data paths are scoped to that account. Firestore owner rules enforce access, and the app disposes the route subtree when the active account changes.

## How did you test it?

I ran the existing suite and added focused unit tests, integrated widget tests and an Android test entry point for the same development journey. The reviewed bug-fix revision passed 379 tests with 78.81% measured line coverage. The analyzer reported zero errors and zero warnings.

## Which bug did you find while testing?

On the first meal calculation, the food stream could remain in loading. I changed the route to watch its parser for its active lifetime. The same Log and Check widget cases then passed. Other fixes covered a fake repository's first update, profile field merging, and the keyboard focus when switching tabs.

## Which parts still need verification?

A Firebase administrator needs to confirm the Android signing fingerprint and Google-provider configuration. Live Google sign-in, Firestore persistence and cross-device or offline sync need an authorized test environment. The live Gemini and nutrition services, iOS, and performance and accessibility targets need their respective verification.
