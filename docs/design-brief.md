# SmartPlate — Design Brief for UI Generation

> Give this whole file to the design tool. It describes the app, its users, every screen, every state, and the real data the screens must show. Design only what is described here.

---

## 1. The product in one paragraph

**SmartPlate** is a mobile calorie and nutrition assistant built for **Egypt**. The user types (or picks) what they ate in plain words — Arabic or English — for example *"طبق كشري صغير وكوباية شاي بسكر"* ("a small plate of koshary and a glass of tea with sugar"). The app turns it into a list of foods and portions, calculates calories and macros from a **trusted Egyptian food database**, shows today's total and **what is left** of the daily target, plus **one short wellness tip** and **one lighter alternative**. Users can also **check a meal before eating it**. Everything syncs across devices and works offline.

**Tagline:** Log in seconds. Understand every meal. Eat a little better each day.
**Arabic feel:** سجّل أكلك في ثواني، افهم كل وجبة، وكل يوم كُل أحسن شوية.

### Core promise (must be visible in the design)
- **Fast:** from typing a meal to seeing the result in under 5 seconds.
- **Trustworthy:** the AI only *understands the words*; the **numbers come from the food database** and real calculations. Never present AI as a doctor.
- **Egyptian:** knows koshary, ful, taameya, baladi bread, molokhia, mahshi, shawarma…
- **Wellness only:** tips are general wellness, **never medical advice, diagnosis or treatment**.

---

## 2. Who it's for

**Mariam, 22 — university student**
- Goal: lose a few kilos without weighing every gram.
- Restriction: lactose intolerant.
- Needs: log meals quickly, in Arabic or English.
- Frustration: food apps don't know Egyptian dishes.

**Karim, 34 — office worker**
- Goal: eat better on busy workdays.
- Restriction: cutting down on sugar.
- Needs: quick snack swaps; same data on phone and tablet.
- Frustration: advice that is generic and not actionable.

Design for people who are **not** fitness experts. Plain words, few numbers at once, big clear totals.

---

## 3. Platform and hard constraints

| Topic | Requirement |
|---|---|
| Framework | **Flutter, Material 3** (designs must be buildable with standard Material 3 components) |
| Platforms | Android and iOS — **phones and tablets** |
| Languages | **Arabic (RTL)** and **English (LTR)**, switchable in the app. Every screen must work in both. |
| RTL | In Arabic the whole layout mirrors: back arrows, chevrons, progress direction, list alignment. Numbers and units stay readable (e.g. `240 kcal`, `90 g`). |
| Responsive | History grid: **2 columns on phones, 3–4 on tablets**. Other screens: single column on phones, can use two panes on tablets. |
| Themes | Light and dark. |
| Accessibility | Text contrast ≥ 4.5:1, touch targets ≥ 48 dp, must survive 130% text size without overflow, never rely on color alone (e.g. "over target" needs an icon/label, not only red). |
| Offline | The app works offline. Logging a meal saves instantly and syncs later. Show a calm, small offline indicator — not a blocking error. |
| Charts | Built with `fl_chart` (line, bar, pie/donut). Keep charts simple. |
| Sign-in | **Google Sign-In** only (one button). |

### Brand direction (suggestion, designer may refine)
Fresh, friendly, food-positive, trustworthy. Primary color in the **green** family (health, fresh food); warm accent allowed (Egyptian food warmth). Rounded cards, generous spacing, food emoji or simple food illustrations are welcome. Avoid a clinical/hospital look and avoid "diet shame" language (no "bad food", no red everywhere).

Use one **Arabic-friendly font family** that also covers Latin (e.g. *IBM Plex Sans Arabic*, *Cairo*, *Tajawal* or *Noto Sans Arabic*).

---

## 4. Navigation

Six main areas, **one tap from each other** (bottom navigation on phones, navigation rail on tablets):

1. **Today** (home)
2. **Log / Check** (center action — can be a prominent FAB or center tab)
3. **History**
4. **Alternatives** (recipes & snack swaps)
5. **Reports & Profile** (includes Settings)

Plus a one-time **Onboarding** flow and a **Sign-in** screen before it.

---

## 5. Screens

### 5.0 Sign-in
- App name, short tagline, one **"Sign in with Google" / "تسجيل الدخول بجوجل"** button.
- States: idle · loading (button shows spinner, disabled) · error snackbar ("Sign-in failed. Try again." / "فشل تسجيل الدخول. جرّب تاني.") · user cancelled (no error).

### 5.1 Onboarding (first launch after sign-in)
Step-by-step (progress indicator), each step one question:

1. **Language**: العربية / English.
2. **Sex**: male / female.
3. **Birth date** (to compute age).
4. **Height** (cm) and **weight** (kg).
5. **Daily activity**: sedentary · light · moderate · active · very active (each with a one-line plain description, e.g. "Mostly sitting" / "معظم اليوم قاعد").
6. **Goal**: lose · maintain · gain weight, and **target weight** (kg).
7. **Restrictions** (multi-select chips): lactose intolerant, vegetarian, less sugar, gluten-free, nut allergy, + "other" free text.
8. **Your plan** summary card:
   - **BMI** with the healthy range shown (e.g. a small horizontal scale: under 18.5 · 18.5–24.9 · 25–29.9 · 30+). Neutral wording.
   - **BMR** (energy at rest) and **daily burn (TDEE)** in kcal.
   - **Daily calorie target** (big number) + macro split (protein / carbs / fat in grams).
   - Disclaimer line: "General wellness guidance, not medical advice." / "إرشادات عامة للصحة، مش نصيحة طبية."
   - Button: "Start" / "يلا نبدأ".

The same fields are editable later from Profile.

### 5.2 Today (home)
Purpose: in one glance, "how am I doing today?"
- **Hero card**: calories eaten vs target, and **what is left** (e.g. ring/donut or progress bar: `1,240 / 1,535 kcal — 295 left` / `فاضل 295 سعر`). If over target: show "over by 120 kcal" with an icon and neutral color, not alarming.
- **Macros row**: protein, carbs, fat — eaten / target in grams with small bars.
- **Today's meals**, grouped by meal type: Breakfast فطار · Lunch غدا · Dinner عشا · Snack سناك. Each meal: food names, amount label (e.g. "2 × رغيف (180 g)"), time, kcal. Empty group: subtle "Add breakfast" prompt.
- **Two primary actions**: "Log a meal" / "سجّل وجبة" and "Check before eating" / "اختبر وجبة قبل ما تاكلها".
- **One tip of the day** card (short, wellness only).
- States: loading skeleton · empty day (friendly illustration + "What did you eat today?") · offline badge · sync pending on a meal (tiny cloud icon).

### 5.3 Log a meal / Check a meal
One screen, two modes (segmented control: **Log** · **Check first**). "Check" uses the same flow but **does not save**; its result says whether the meal keeps the user within today's target or by how much it goes over.

**Input area — three ways to enter food:**
1. **Free text** (main): a large text field with placeholder "Describe your meal… e.g. طبق كشري صغير وكوباية شاي بسكر". Max 300 characters.
2. **Quick chips** for common foods and portions (e.g. "عيش بلدي · رغيف", "طعمية · قرص", "فول", "كشري · طبق", "بيضة"). Tapping adds to the text/list.
3. **Search the food database** (Arabic or English; spelling-tolerant: "ارز" finds "أرز", "طعميه" finds "طعمية").

Also pick the **meal type** (breakfast / lunch / dinner / snack — default from time of day).

**Understanding step (after "Continue"):**
- Short loading state ("Understanding your meal…" / "بنفهم وجبتك…"). Usually instant (offline rules); sometimes 1–3 s (AI).

**Review list (user confirms before saving):** one row per food:
- Food name (in the user's language), **quantity stepper** (supports 0.5), **unit/portion picker**, kcal for that row.
- Unit/portion picker always offers **grams (or ml)**, the **standard serving**, and the food's **named portions** (e.g. bread: رغيف 90 g, نص رغيف 45 g).
- Optional size tag if the user said it: small / medium / large (صغير / وسط / كبير).
- Row warning if the food is "not verified" (numbers still under review): small info icon + "Values are estimates".
- Remove row, add another food.

**Result card** (layered card / Stack on top of the review):
- Meal total kcal + protein / carbs / fat.
- **Today after this meal**: new total and what's left (or "over by X").
- **One tip** (one sentence).
- **One lighter alternative** (e.g. "Try a medium plate instead of large — saves ~200 kcal").
- Buttons: **Save** (Log mode) / **Save anyway** + **Back** (Check mode).

**Error and help states (exact copy — use these strings):**

| Situation | English | Arabic |
|---|---|---|
| Empty input | Write what you ate first. | اكتب أكلت إيه الأول. |
| Too long | That's too long. Describe one meal in a short sentence. | الكلام طويل. اكتب الوجبة في جملة قصيرة. |
| Not sure | Not sure what you ate. Name each food, e.g. "1 plate koshary and 2 taameya". | مش متأكدين أكلت إيه. اكتب كل أكلة باسمها، مثلاً "طبق كشري و٢ طعمية". |
| Not food | That doesn't look like food. Write what you ate or drank. | ده مش شكله أكل. اكتب أكلت أو شربت إيه. |
| Needs AI key | Couldn't understand this without AI. Write it more simply, e.g. "2 baladi bread loaves", or add a free AI key in Settings. | مقدرناش نفهم ده من غير الذكاء الاصطناعي. اكتبها أبسط، مثلاً "رغيفين عيش بلدي"، أو ضيف مفتاح ذكاء اصطناعي مجاني من الإعدادات. |
| Key doesn't work | Your AI key doesn't work. Check it in Settings. | مفتاح الذكاء الاصطناعي مش شغال. راجعه من الإعدادات. |
| Free limit hit | Free AI limit reached for now. Wait a minute and try again. | وصلت للحد المجاني دلوقتي. استنى دقيقة وجرّب تاني. |
| No internet | No internet connection. Try again. | مفيش إنترنت. جرّب تاني. |
| AI unclear | The AI gave an unclear answer. Try again or write it differently. | الذكاء الاصطناعي رد برد مش واضح. جرّب تاني أو اكتبها بطريقة تانية. |

"Not sure" can also show the AI's own one-line explanation in the user's language (e.g. "مش واضح أكلت إيه بالظبط، ممكن تكتب اسم الأكلة؟") — design the error area to fit 1–2 lines of text.

"Needs AI key" must offer a **"Get a free key" / "هات مفتاح مجاني"** action that opens the help sheet (section 5.7).

### 5.4 History
- **GridView of meal cards** — 2 columns on phones, 3–4 on tablets.
- Card: date + meal type, food names (max 2 lines, ellipsis), total kcal, small macro dots, sync-pending icon if offline.
- Filter by day/week, search by food.
- Tap card → meal details (items with amount labels, totals); actions: edit portions, delete (with undo snackbar).
- States: loading skeleton grid · empty ("No meals yet — log your first one") · offline.

### 5.5 Alternatives (recipes & snack swaps)
Two tabs:
- **Snack swaps**: user enters a favourite snack (e.g. "شيبس", "Nescafe 3-in-1") → **three healthier options**, each with a **one-line reason** and kcal difference.
- **Lighter recipes**: recipe cards **filtered by the user's restrictions** (show active restriction chips at top, e.g. "Lactose-free", "Less sugar"). Card: title, kcal per serving, time, macro summary; detail page with ingredients and steps.
- Both use AI → need the AI key. Without a key: show the **"Add your free AI key"** help card instead of results (rest of the app still works).
- Disclaimer footer: "General wellness tips, not medical advice."

### 5.6 Reports & Profile
**Reports** (segmented: Week · Month):
- Average daily intake vs target (bar chart per day).
- **Days within target** (e.g. "5 of 7 days").
- Weight / goal trend line toward target weight.
- Macro split donut.
- Empty state when there isn't enough data yet.

**Profile**: name and photo (from Google), body data, goal, target weight, restrictions, recalculated BMI/target — all editable. Language switch (العربية / English). Theme. Sign out.

### 5.7 Settings → AI key (inside Profile)
The user brings their **own AI key** (Gemini free tier by default). This is a security-sensitive screen: make it feel safe and simple.

- Explanation: "Your key stays encrypted on this phone. It's only sent to the AI provider — never to our servers." / "المفتاح بيفضل متشفّر على موبايلك، وبيتبعت لمزوّد الذكاء الاصطناعي بس."
- Provider: **Google Gemini** (show as a selected option; other providers "coming later").
- **No key saved**: text field to paste the key (paste button, obscured input) + **Save**. Link: "How to get a free key".
- **Key saved**: show it **masked only**, e.g. `AIza••••1234` (never the full key). Buttons: **Test key**, **Replace**, **Delete key** (delete asks for confirmation).
- **Paste validation** (inline under the field): empty · contains spaces · doesn't look like a Gemini key (should start with "AIza").
- **Test key** states: testing (spinner, buttons disabled) and one result:

| Result | English | Arabic |
|---|---|---|
| Works | Key works ✓ | المفتاح شغال ✓ |
| Invalid | This key is not valid. Copy it again from AI Studio. | المفتاح ده مش صحيح. انسخه تاني من AI Studio. |
| Not allowed | This key can't use Gemini. Create a new key in AI Studio. | المفتاح ده مش مسموح له يستخدم Gemini. اعمل مفتاح جديد من AI Studio. |
| Rate limited | Free limit reached for now. Wait a minute and try again. | وصلت للحد المجاني دلوقتي. استنى دقيقة وجرّب تاني. |
| No internet | No internet connection. Try again. | مفيش إنترنت. جرّب تاني. |
| Unknown | Couldn't check the key right now. Try again later. | مقدرناش نختبر المفتاح دلوقتي. جرّب بعدين. |

**"Get a free key" help sheet** (bottom sheet, reused from any AI feature):
- Title: "Add your free AI key" / "ضيف مفتاح الذكاء الاصطناعي المجاني"
- Steps:
  1. Open aistudio.google.com/apikey and sign in with your Google account. / افتح aistudio.google.com/apikey وسجّل دخول بحساب جوجل.
  2. Tap "Create API key" and copy it. / دوس "Create API key" وانسخ المفتاح.
  3. Open SmartPlate Settings, paste the key, then tap "Test key". / افتح الإعدادات في SmartPlate، الصق المفتاح، ودوس "اختبار المفتاح".
- Buttons: "Open AI Studio" and "Go to Settings".

**Important:** without a key, **everything except AI features works** (login, logging simple meals, food search, history, reports). AI-powered entry points show the help sheet instead of failing.

---

## 6. Real data to use in mockups

Use these real foods (from the app's database). Values are **per serving** shown.

| Arabic | English | Serving | kcal | Protein g | Carbs g | Fat g | Named portions |
|---|---|---|---|---|---|---|---|
| عيش بلدي | Baladi bread | 100 g | 240 | 8.8 | 52 | 1.6 | رغيف 90 g · نص رغيف 45 g |
| طبق كشري | Koshary plate | 500 g | 950 | 38 | 220 | 18 | طبق 500 g |
| طعمية | Taameya (Egyptian falafel) | 17 g | 57 | 2.3 | 5.4 | 3 | قرص 17 g |
| فول | Ful medames | 100 g | 170 | 7 | 16 | 8 | — |
| رز مطبوخ | Rice, cooked | 100 g | 130 | 2.7 | 28 | 0.3 | كوب 160 g · معلقة أكل 15 g |
| بيض مقلي | Fried egg | 50 g | 95 | 6 | 0 | 7.5 | بيضة 50 g |
| ملوخية | Molokhia | 100 g | 60 | 3.5 | 6 | 2 | طبق 250 g |
| محشي ورق عنب | Stuffed vine leaves | 100 g | 180 | 3 | 25 | 8 | صباع 10 g |
| وجبة شاورما لحمة عربي | Beef shawarma Arabi meal | 400 g | 1000 | 40 | 55 | 40 | وجبة 400 g |
| جبنة قريش | Qareesh cheese | 100 g | 98 | 11 | 3 | 4 | — |
| لبن قليل الدسم | Milk / Laban, low-fat | 100 ml | 50 | 3.5 | 5 | 2 | كوباية 240 ml |
| نسكافيه ٣ في ١ | Nescafe 3-in-1 | 30 g | 90 | 0.5 | 16 | 2 | — |

**Units** the app understands (show these in pickers): g, ml, piece, plate, bowl, cup, glass, loaf, slice, tablespoon, teaspoon, can, bag, bottle, serving.
Arabic: جرام، مل، قطعة، طبق، سلطانية، كوب، كوباية، رغيف، شريحة، معلقة أكل، معلقة صغيرة، علبة، كيس، إزازة، حصة.

**Amount label format**: "2 × رغيف (180 g)" when logged by portion; "150 g" when logged by weight.

**Example user profile** for mockups: Mariam, 22, female, 165 cm, 72 kg, light activity, goal: lose, target 65 kg, lactose intolerant → BMI 26.4 · BMR ≈ 1,480 kcal · daily burn ≈ 2,035 kcal · daily target ≈ 1,535 kcal (500 kcal below daily burn).

**Example meal** for the result card: input "طبق كشري صغير وكوباية شاي بسكر" → items: كشري · 1 plate · small; شاي بسكر · 1 glass.

---

## 7. Reusable components to define

Design these once and reuse them:
- Calorie progress (ring and bar variants) with "left" / "over" states
- Macro bar (protein, carbs, fat) — consistent colors across the app
- Meal card (list version for Today, grid version for History)
- Food row with quantity stepper + unit/portion picker
- Result card (layered on top of content)
- Chips: quick foods, restrictions, meal type
- Tip card and Alternative card
- Empty state, loading skeleton, error banner, offline badge, sync-pending icon
- Bottom sheet (AI key help)
- Masked key field

---

## 8. What NOT to design

- No medical claims, diagnoses, "cure", or doctor-like language.
- No photo-of-plate recognition (planned later, not now).
- No social feed, chat with the AI, or subscriptions/payments.
- No screen that ever shows the full AI key.
- No calorie numbers "invented" by the AI in copy — numbers always come from the database and are labeled as estimates when unverified.

---

## 9. Deliverables requested from the design tool

For each screen in section 5:
1. Phone **English (LTR)** and phone **Arabic (RTL)**.
2. At least one **tablet** layout (History grid and Today).
3. Light and dark.
4. All listed states: loading, empty, error, offline, no AI key.
5. A small **design system** page: colors (with dark-mode values), type scale (Arabic + Latin), spacing, corner radius, component specs from section 7.
