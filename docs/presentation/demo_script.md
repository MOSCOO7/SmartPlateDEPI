# SmartPlate demo script

## Before presenting

Open the development entry point on an Android emulator or device and leave it on Today after setup. Use a fictitious profile. The fixture data and preferences are suitable for a recording or live demonstration without production accounts.

```powershell
flutter pub get
flutter devices
flutter run -t lib/main_dev.dart -d emulator-5554
```

Use the actual serial from `flutter devices` when it differs. Enter age 30, male, 180 cm, 80 kg, moderate activity and Lose. An optional target weight of 74 kg demonstrates persistence. The preview shows a 2,259 kcal target and BMI of about 24.7. Keep the demo starting without recorded meals.

## Live walkthrough

| Time | Action | Say or check |
| --- | --- | --- |
| 0:00 | Open Today. | Show the name, local date, target and empty meals state. |
| 0:10 | Tap Log a meal. Enter `100 g cooked rice, 150 g chicken breast`, then Calculate nutrition. | Show 377.5 kcal, 49.2 g protein, 28.2 g carbs and 5.7 g fat. |
| 0:25 | Save the meal. | Today updates to one logged meal and displays rounded dashboard totals. |
| 0:35 | Tap Check before eating. Enter `100 g cooked rice` and calculate. | The projection is 507.5 kcal when only the first meal is logged. Return without using the Save button. The count remains one. |
| 0:50 | Open History and select the saved meal. | Show its time, quantities and exact recorded nutrition. |
| 1:00 | Open Reports. Switch from Week to Month. | Point to the blank days, the logged-day average and the period. |
| 1:15 | Open Swaps, request a tip with the unconfigured key store, and visit Reports settings. | Show guidance for optional Gemini setup. Avoid entering a real key during the presentation. |
| 1:30 | Select Arabic and Dark. | Point out direction changes and the applied theme. |

For a five-minute slot, prepare the profile and reserve the final minute for Log, Check and History. Keep the longer walkthrough for questions.

## If a device is unavailable

Show the editable diagrams or PowerPoint visually and run the deterministic widget journey. The runner exercises the integrated screen path with controlled data.

```powershell
flutter test test/features/integrated_screens_test.dart --name "development flow"
```

State the environment used during the demo. The production Google and Firestore scenario requires the administrator's Android OAuth update and authorized test access.
