# y02 — Personas & User Research Summary

> **SmartPlate** · AI-Driven Dietary Health Assistant  
> Prepared by: Yassin Mohamed Ahmed Sayed (UI/UX Design Lead)  
> Date: 30 Nov 2026

---

## Part 1 — User Research: How People Track Food Today

### 1.1 Current Landscape

Millions download calorie-tracking apps (MyFitnessPal, Yazio, Lose It, Samsung Health), yet the category suffers a **severe retention crisis**:

| Metric | Value | Source |
|---|---|---|
| Day-30 retention rate | **3–10 %** | Industry & academic data |
| Abandonment within 100 days | **≈ 70 %** | Scoping reviews (JMIR, NIH) |
| Consistent daily logging past 6 months | **< 18 %** | Longitudinal studies |
| Average daily time on manual food entry | **12–22 min** | Health-tech tracking studies |

### 1.2 Top Four Frustrations (Why People Quit)

1. **Data-entry fatigue** — Opening the app, searching a polluted database, scrolling 20+ near-identical entries, guessing weights, and repeating this 3–5× a day creates a "digital tax" that burns users out within weeks.

2. **Missing local & home-cooked foods** — Databases are built around Western barcode-scanned packaged foods. Egyptian dishes like *koshari, ful medames, mahshi, molokhia,* and *ta'meya* are absent or wildly inaccurate. Users forced to substitute local dishes with culturally mismatched items get frustrated and quit.

3. **Psychological strain** — Rigid calorie counters trigger shame, guilt, and "all-or-nothing" thinking. The "broken streak" effect (missing one meal → feeling of failure → total uninstall) is widely documented. Studies in the *British Journal of Health Psychology* link rigid tracking to heightened food anxiety.

4. **Unrealistic targets & algorithm fatigue** — Apps promise linear weight loss but fail to account for biological plateaus, water weight, or hormonal changes. When users don't see the promised progress, they blame themselves and uninstall.

### 1.3 What Makes Users Stay (Retention Drivers)

- **Friction reduction over micro-precision:** Simplified input (natural language, voice, photo) beats gram-scale weighing — even at the cost of some accuracy.
- **Intrinsic motivation over extrinsic metrics:** Long-term users shift from rigid calorie obsession to goals like energy levels, mood, and general health.
- **Supportive, non-judgmental UI:** Punitive red warnings and broken-streak punishments increase churn. Forgiving, flexible frameworks retain users.

### 1.4 Egypt & MENA — The Specific Gap

- Egypt ranks among the highest adult obesity rates globally; overweight prevalence among women exceeds **44–47 %**.
- Young adults (university students, early professionals) undergo a lifestyle shift: high screen time, low activity, heavy reliance on cheap, energy-dense convenience food.
- Nutritional **knowledge exists** among young Arabs but rarely translates into practice.
- **Global calorie trackers fail in Egypt** because USDA/UK food databases lack staple Egyptian dishes. Logging *mahshi* as "generic stuffed cabbage" or skipping *koshari* entirely produces meaningless data and app abandonment.
- **Arabic RTL and language barriers** in English-only apps further exclude a large user segment.

### 1.5 User Demographics

| Segment | Share | Notes |
|---|---|---|
| 25–34 y/o | ~33 % | Largest segment; fitness culture & digital natives |
| 35–44 y/o | ~25 % | Balancing family life with metabolic health |
| 18–24 y/o | ~21 % | Growing fast; influenced by social media fitness |
| 45–54 y/o | ~13 % | Fastest-growing adoption rate; often physician-driven |
| 55+ y/o | ~8 % | Chronic disease management (diabetes, hypertension) |
| **Gender** | **58 % F / 39 % M / 3 % other** | Gap narrowing due to macro-tracking for fitness |

### 1.6 Primary Health Goals

1. **Weight loss & management** — The #1 driver for initial downloads.
2. **Muscle building & body recomposition** — Driven by Gen Z / male cohorts prioritizing protein & macro splits.
3. **Preventative health & longevity** — Growing among 35+ users, overlapping with wearable data.
4. **Chronic condition management** — Doctor-prescribed diets for type 2 diabetes, cardiovascular risk, hypertension.

---

## Part 2 — Personas

### Persona 1: Mariam

| | |
|---|---|
| **Full name** | Mariam Hassan |
| **Age** | 28 |
| **Location** | Cairo, Egypt |
| **Occupation** | Marketing coordinator at a mid-size company |
| **Health goal** | Lose 8 kg over 3 months; manage mild insulin resistance flagged by her doctor |
| **Activity level** | Lightly active — walks to the metro, occasional weekend yoga |
| **Dietary restriction** | Trying to reduce refined carbs and sugar; prefers home-cooked Egyptian food |
| **Tech comfort** | High — uses Instagram, WhatsApp, and has tried MyFitnessPal twice |
| **Language preference** | Arabic (comfortable with English UI but prefers Arabic for food names) |

**Needs:**
- Log Egyptian home-cooked meals (molokhia with rice, koshari, mahshi) quickly without guessing ingredients.
- See how close she is to her daily calorie and carb target *before* eating, not just after.
- Get healthier alternatives to her usual snacks that respect her taste and restrictions.
- Weekly/monthly reports she can share with her nutritionist.

**Frustrations:**
- MyFitnessPal had no entry for most Egyptian dishes; she spent 15 min logging lunch and gave up after a week.
- English-only food databases don't understand "نص رغيف بلدي" or "طبق كشري صغير."
- Previous apps made her feel guilty with red "over budget" warnings after one bad meal.

**Quote:**
> *"I know what I should eat — I just need a quick way to see the numbers without it becoming a second job."*

---

### Persona 2: Karim

| | |
|---|---|
| **Full name** | Karim Mostafa |
| **Age** | 22 |
| **Location** | Alexandria, Egypt |
| **Occupation** | Computer science student (final year); part-time freelance developer |
| **Health goal** | Build lean muscle and track macros (especially protein); maintain energy for long study sessions |
| **Activity level** | Moderately active — gym 4×/week, otherwise sedentary (desk + lectures) |
| **Dietary restriction** | None strict, but avoids excessive fried food; interested in high-protein Egyptian options |
| **Tech comfort** | Very high — Android power user, comfortable with API keys and developer tools |
| **Language preference** | English UI preferred, but wants to search foods in Arabic (e.g., "فراخ مشوية") |

**Needs:**
- Fast natural-language logging: type "2 eggs, foul with tahina, and tea" and get instant macros.
- Check whether a planned meal fits his remaining protein/calorie budget before ordering.
- Discover high-protein Egyptian recipes (e.g., grilled chicken with lentil soup instead of fried ta'meya).
- Data synced across phone and tablet so he can log at the gym or at his desk.

**Frustrations:**
- Existing apps force him to scroll through hundreds of "chicken breast" entries with conflicting calorie counts.
- Portion sizes default to American standards (cups, oz) instead of what he actually sees on his plate.
- No app lets him *check a meal before eating it* — they all assume you log after the fact.

**Quote:**
> *"I want to type what I'm about to eat in my own words — Arabic, English, mixed — and get a straight answer in 5 seconds."*

---

## Part 3 — How SmartPlate Addresses These Findings

| Research Finding | SmartPlate Response |
|---|---|
| Data-entry fatigue (12–22 min/day) | Natural-language input: describe meals in plain Arabic or English words; AI parses to structured JSON instantly. |
| Missing Egyptian food database | Built-in Egyptian food DB (Firestore) with Arabic & English names, calories, and macros; fallback to USDA + Open Food Facts for unlisted items. |
| No pre-meal checking | "Check before you eat" feature: preview a planned meal against today's remaining budget *before* eating. |
| Psychological strain & guilt | Supportive UI: no punitive red warnings, no broken streaks. Focus on "what's left" rather than "you went over." |
| Arabic RTL language barrier | Full Arabic (RTL) and English (LTR) support with seamless language toggle. |
| Privacy & cost concerns | BYOK model: users bring their own free Gemini API key, encrypted on-device. App is free; AI features work on the free tier. |
| Want for healthier alternatives | AI-generated restriction-aware recipes and snack swaps — strictly general wellness, never medical advice. |

---

## Sources

- Industry abandonment data: health-tech tracking studies (Nutrola, Macrite), digital health scoping reviews (NIH, JMIR)
- User frustrations: AI sentiment analysis (UCL / *British Journal of Health Psychology*), UX case studies (Medium, Autentika)
- Egypt obesity & dietary data: Frontiers in Public Health, Global Nutrition Report, NIH studies on MENA young adults
- Demographics: Statista, YouGov, nutrition research surveys
- Arabic food database gap: myfood24 Middle East, regional nutrition app analyses

