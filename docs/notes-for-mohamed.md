# ملاحظات لمحمد على كود اللوجيك والنتورك

دي الحاجات اللي ظهرت وأنا بوصّل شاشات ياسين بكودك.
ما عدّلتش أي ملف من ملفاتك، وكل حاجة اتعاملت معاها من برّه.

## 1. مشكلة في ملف الـ AuthInterceptor

```
lib/logic/network/interceptors/auth_interceptor.dart
```

لما الهيدر `x-goog-api-key` بيتشال ويتحط تاني، مش بيتحط صح.
بسببها 3 اختبارات في الملف ده بتفشل:

```
test/network/auth_interceptor_test.dart
```

- AuthInterceptor uses the explicit key for key testing
- AuthInterceptor normal requests replace manually supplied keys
- AuthInterceptor API key tester tests the intended key

وده بيعطل زرار اختبار المفتاح، وفهم الوجبات بـ Gemini.

الحل المقترح: بدل `removeWhere` اعمل خريطة هيدرز جديدة:

```dart
options.headers = {
  for (final e in options.headers.entries)
    if (e.key.toLowerCase() != 'x-goog-api-key') e.key: e.value,
};
```

## 2. `saveProfile` مش بيحفظ حقلين جداد

زوّدت الحقلين دول على `UserProfile`:

```
restrictions
targetWeightKg
```

شاشة الإعداد بتسألهم، وحاليًا بكتبهم في Firestore بنفسي من هنا:

```
lib/logic/providers/screen_providers.dart
```

لو `saveProfile` بقى يحفظهم، قولنا وهنشيل الجزء ده.
خد بالك: لو المستخدم مسح الوزن المستهدف، المفروض يتحفظ `null`.
مايتشالش من الـ merge، وإلا القيمة القديمة هتفضل.

## 3. حالتين `MealLoggingService` بيرفضهم

- "بيضتين": الوحدة `piece`، والأكل ليه حصة واحدة بس (`egg`)، فبيطلع `unknownPortion`.
- "كشري": فيه أكلة واحدة بس قريبة منه ("طبق كشري")، وبرضه بيطلع `ambiguousFood`.

عملت غلاف حواليه اسمه `MealResolver` في الملف ده:

```
lib/logic/services/meal_resolver.dart
```

الغلاف بيخمّن الكمية في الحالتين دول، ويطلب من المستخدم يتأكد منها.
لو حابب تحط المنطق ده جوه الـ service نفسها، يبقى أحسن.

## 4. رسالة المفتاح

```
lib/logic/network/api_exceptions.dart
```

السطر 41 بيقول إن المفتاح في `Settings`.
المفتاح في التطبيق بقى في شاشة التقارير، فالأحسن تقول `Reports`.
أنا غيّرت نفس الجملة في ملفات الذكاء الاصطناعي بتاعتنا.

## 5. حاجات خدت بالي منها من ملاحظاتك

- الحفظ المكرر لما الـ id فاضي: منعته من الشاشة، فالزرار مش بيحفظ مرتين.
- "راجع قبل ما تاكل" بقت تستخدم `checkBeforeYouEatProvider` بتاعك.
- الأيام اللي من غير تسجيل بتظهر مكان فاضي في الرسم.
- الحفظ في Firestore مش بيستنى النت، علشان مايعلقش الشاشة وهو offline.

## 6. الموديل

موضوع `gemini-3.8-flash` مقابل `gemini-3.5-flash-lite` هنقرره احنا.
مش محتاج تعمل فيه حاجة.
