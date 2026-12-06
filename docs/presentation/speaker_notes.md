# Speaker notes

## Five-minute script

### 0:00–0:40 · What SmartPlate does

SmartPlate is a nutrition tracking app. A user sets up a body profile, records meals, and checks how those meals affect a daily calorie target. They can also open a seven-day or thirty-day report. The app supports English and Arabic, and the main screens adapt to the user's appearance settings.

My work focused on the app logic, connecting it to the screens and verifying the result. Yassin provided the UI design. I reused Ahmed's food lookup and wellness advice in the integrated app.

### 0:40–1:25 · Architecture and body calculator

The screens watch Riverpod providers. A provider can show loading, data, or an error. Repositories supply the profile, foods and meals. In production they use Firestore, and in the development app they use in-memory fixtures. That lets me exercise the real screens and calculations in repeatable tests.

During setup, the calculator derives BMI and estimates basal metabolic rate using the Mifflin-St Jeor equation. It multiplies that by an activity factor and applies the selected goal. For a 30-year-old male who is 180 centimeters tall, weighs 80 kilograms and has moderate activity, the loss-goal example is 2,259 calories per day. The value is a general estimate.

### 1:25–2:20 · Logging and checking a meal

When I type a meal, SmartPlate first tries local parsing rules. For example, it understands a quantity of cooked rice and a quantity of chicken breast. Gemini can help parse more complex descriptions when a key is configured.

The logging service finds the matching foods. If several foods match, the user confirms the intended result. A portion is converted to grams or milliliters. The service scales the calories and macros using the food data, then shows the itemized preview. Saving writes the meal for the active user. The dashboard and history update through the same data streams.

Check before eating adds the preview calories to today's consumed amount. It shows the projected total and whether it is within the target. The user can return to the dashboard after checking or actively choose to save.

### 2:20–3:05 · Reports and network quality

A weekly report shows seven calendar days and a monthly report shows thirty. The charts leave a gap on days with no meal record. The logged-day average uses the days where the user recorded food. The report can also show how many logged days were within the target.

The app uses a shared Dio client for network requests. It applies timeouts, limits retries to eligible requests, and masks credentials in debugging output. The user can enter, test or delete a Gemini key in settings. The key stays in secure storage on the device.

### 3:05–4:00 · Testing and limitations

The final acceptance run passed 384 automated tests, including five History grid checks across phone and tablet widths. The analyzer reported zero errors and zero warnings. Line coverage was 78.96 percent across measured files. The suite included a widget journey that starts at setup, logs a meal, checks a second meal, opens history and reports, then visits the AI settings. The same full development journey also passed on the Android emulator.

The test journey reproduced a meal-preview loading stall. Keeping the food provider active while the meal route is open fixed it. The bug review also improved profile merges and navigation focus. The integrated development journey can be demonstrated without live credentials. The production Google and Firestore checks still need the correct Android OAuth registration, and live API checks need authorized credentials.

### 4:00–5:00 · Demonstration and close

I will show a prepared development profile and log cooked rice and chicken. The preview reports 377.5 calories. Then I will check another 100 grams of rice. It adds 130 calories to the projection. Back on Today, only the first meal is logged. I can open that meal in History and switch between weekly and monthly Reports.

If there is time, I will show where to switch to Arabic and dark appearance. The diagrams and test report give the team a record of the implementation and the checks still needed for production.

## Optional detail

Use the class diagram if asked about repository boundaries. Use the retry and key-testing sequence if asked about networking. Show the exact case or bug ID when discussing a verification result that the examiner wants to inspect.
