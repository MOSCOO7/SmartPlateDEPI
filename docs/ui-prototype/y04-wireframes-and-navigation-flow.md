# y04 — Low-Fidelity Wireframes & Navigation Flow

> **SmartPlate** · AI-Driven Dietary Health Assistant (DEPI Group `CLS CAI5_SWD8_S2`)  
> **Deliverable:** `y04` — Low-fidelity wireframes for all 6 screens + navigation flow  
> **Prepared by:** Yassin Mohamed Ahmed Sayed (Team Lead & UI/UX Design Lead)  
> **Date:** 30 Nov 2026  
> **Design System Reference:** [`y04-design-system-and-color-spec.md`](./y04-design-system-and-color-spec.md)

---

## 1. Master Navigation Flow

Every core screen is **1 tap away** inside the authenticated shell (`4` primary tabs + `1` persistent `+ Log / Check` action).

```mermaid
flowchart TD
    Launch([App Launch]) --> AuthCheck{Signed in &<br/>Profile complete?}
    AuthCheck -- No --> S01[S01: Onboarding & Setup<br/>Auth · Wellness Notice · Body Profile]
    S01 --> S02

    AuthCheck -- Yes --> S02[S02: Today - Home<br/>Calorie Ring · Macros · Today's Meals]

    subgraph Shell [Main Navigation Shell - 1 Tap Between Tabs]
        S02 <--> S04[S04: History<br/>Responsive GridView]
        S02 <--> S05[S05: Alternatives<br/>Recipes & Snack Swaps]
        S02 <--> S06[S06: Reports & Profile<br/>Charts · Goals · BYOK · EN/AR]
    end

    S02 -- "+ Log / Check" --> S03[S03: Log or Check a Meal]
    S04 -- "+ Log / Check" --> S03
    S05 -- "+ Log / Check" --> S03
    S06 -- "+ Log / Check" --> S03

    S03 -- "Check First -> Over Target -> See Swaps" --> S05
    S03 -- "Save to Today -> Undo Snackbar" --> S02
    S03 -- "Search Empty / +" --> Sub02[Sub-02: Custom Food Sheet]

    S02 -- "Tap Meal Card" --> Sub03[Sub-03: Meal Detail & Edit Sheet]
    S04 -- "Tap Grid Card" --> Sub03
    S06 -- "AI Key Settings" --> Sub01[Sub-01: BYOK AI Key Sheet]
    S06 -- "Edit Body Profile" --> S01
```

---

## 2. Screen-by-Screen Low-Fidelity Wireframes

### S01 — Onboarding & Setup (3-Step Flow)

**Entry:** First launch (or *Edit Body Profile* from `S06`).  
**Key Rules:** Non-medical wellness notice required before continuing; live BMI/BMR/TDEE/Target preview on Step 3.

```text
+---------------------------------------+
|  [EN | العربية]       Step 1 of 3     |
|  [==========----------]  (Progress)   |
+---------------------------------------+
|                                       |
|  Welcome to SmartPlate                |
|  Let's set up your daily plan.        |
|                                       |
|  +---------------------------------+  |
|  | [i] General wellness only —     |  |
|  |     never medical advice.       |  |
|  | [x] I understand                |  |
|  +---------------------------------+  |
|                                       |
|  Sex:      ( Male )  ( Female )       |
|  Age:      [ 28     ] yrs             |
|  Height:   [ 165    ] cm              |
|  Weight:   [ 74     ] kg              |
|  Target:   [ 66     ] kg              |
|                                       |
|  +---------------------------------+  |
|  |           Continue  ->          |  |
|  +---------------------------------+  |
+---------------------------------------+

--- Step 2: Activity & Goal ---
+---------------------------------------+
|  <- Back              Step 2 of 3     |
|  [====================----------]     |
+---------------------------------------+
|  Daily activity & goal                |
|                                       |
|  +---------------------------------+  |
|  | (*) Lightly active              |  |
|  |     Desk job + short walks      |  |
|  +---------------------------------+  |
|  | ( ) Moderately active           |  |
|  |     Exercise 3-4x / week        |  |
|  +---------------------------------+  |
|                                       |
|  Goal:  [ Lose ] [ Maintain ] [ Gain ]|
|                                       |
|  +---------------------------------+  |
|  |           Continue  ->          |  |
|  +---------------------------------+  |
+---------------------------------------+

--- Step 3: Restrictions & Plan Preview ---
+---------------------------------------+
|  <- Back              Step 3 of 3     |
|  [==============================]     |
+---------------------------------------+
|  Dietary preferences (optional)       |
|  [x Lactose-free] [x Low sugar]       |
|  [  Vegetarian  ] [  Gluten-free]     |
|                                       |
|  +---------------------------------+  |
|  | YOUR DAILY PLAN PREVIEW         |  |
|  |  BMI: 27.2   BMR: 1,460 kcal    |  |
|  |  TDEE: 2,010  Target: 1,650 kcal|  |
|  +---------------------------------+  |
|                                       |
|  [Optional] Paste Gemini AI key later |
|                                       |
|  +---------------------------------+  |
|  |        Start SmartPlate         |  |
|  +---------------------------------+  |
+---------------------------------------+
```

---

### S02 — Today (Home Dashboard)

**Entry:** Default landing tab.  
**States:** Normal (shown), Empty State (starter Egyptian meal chips), Offline Banner (top subtle pill).

```text
+---------------------------------------+
|  Today · Mon 30 Nov         [YS] (Ava)|
+---------------------------------------+
|  +---------------------------------+  |
|  |        (   820 kcal   )         |  |
|  |        (  left today  )         |  |
|  |     830 eaten · 1,650 target    |  |
|  |                                 |  |
|  |  Protein [======----] 54 / 95g  |  |
|  |  Carbs   [=======---] 110 / 165g|  |
|  |  Fat     [====------] 24 / 55g  |  |
|  +---------------------------------+  |
|                                       |
|  [ + Log Meal ]   [ ? Check First ]   |
|                                       |
|  +---------------------------------+  |
|  | Wellness tip: Pair ful with     |  |
|  | lemon & olive oil for steady... |  |
|  +---------------------------------+  |
|                                       |
|  TODAY'S MEALS                        |
|  +---------------------------------+  |
|  | Breakfast · 09:15 AM   410 kcal |  |
|  | Ful medames, 1/2 baladi loaf    |  |
|  +---------------------------------+  |
|  +---------------------------------+  |
|  | Lunch · 02:10 PM       420 kcal |  |
|  | Grilled chicken + green salad   |  |
|  +---------------------------------+  |
|                                       |
|                        ( + Log/Check )|
+---------------------------------------+
| [Today] | [History] | [Alts] | [Repts]|
+---------------------------------------+
```

*Empty State (0 meals logged today):* Replaces `TODAY'S MEALS` list with `"Ready for your first meal?"` + 3 one-tap starter chips (`Ful + Baladi`, `2 Eggs + Toast`, `Small Koshari`).

---

### S03 — Log or Check a Meal (Universal 1-Tap Modal / Sheet)

**Entry:** `+ Log / Check` FAB, `Log Meal`, or `Check First` from `S02`.  
**Key Widgets:** Segmented mode toggle (`Check First` vs. `Log Meal`), Natural-Language input + Quick Chips + DB Search, **Stack Result Card** with floating impact pill & editable portion steppers.

```text
+---------------------------------------+
|  [x] Close     [ Check First | Log ]  |
+---------------------------------------+
|  Describe your meal (AR or EN):       |
|  +---------------------------------+  |
|  | a small plate of koshari and a  |  |
|  | glass of orange juice           |  |
|  +---------------------------------+  |
|  [+ Baladi loaf] [+ Ful] [+ Egg] [DB] |
|  [         Analyze Meal  ->        ]  |
|---------------------------------------|
|          STACK RESULT CARD            |
|                 +------------------+  |
|                 | Fits Today (+240)|  | <-- Floating Stack Badge
|  +--------------+------------------+  |
|  | Total: 580 kcal                 |  |
|  | P 18g · C 102g · F 11g          |  |
|  |---------------------------------|  |
|  | 1. Koshari          [Egyptian DB]  |
|  |    [-]  300g (Small plate)  [+] |  |
|  |    465 kcal                     |  |
|  |---------------------------------|  |
|  | 2. Orange juice          [USDA] |  |
|  |    [-]  250ml (1 glass)     [+] |  |
|  |    115 kcal                     |  |
|  |---------------------------------|  |
|  | Tip: Add boiled chickpeas or    |  |
|  | grilled chicken for extra protein.|  |
|  +---------------------------------+  |
|                                       |
|  [ Save to Today ]  [ Lighter Swap ]  |
+---------------------------------------+
```

*Missing AI Key / Offline State:* Shows calm inline banner above input (`"Add your free Gemini key in Settings for sentence parsing — Food DB search works anytime"`) with `[Search Food DB]` and `[+ Custom Food]` immediately usable.

---

### S04 — History (Responsive `GridView`)

**Entry:** Bottom Tab 2 (`History`).  
**Layout:** `2` columns on Phone (`< 600dp`), `3` columns on Medium Tablet (`600–839dp`), `4` columns on Expanded Tablet (`>= 840dp`).

```text
PHONE (2 Columns)                         TABLET (3-4 Columns + NavRail)
+---------------------------------------+ +----+----------------------------------+
|  History             [Search] [Filter]| |Nav | History       [All][Today][Week] |
|  [All] [Today] [Breakfast] [Lunch]    | |Rail|                                  |
+---------------------------------------+ |    | +----------+ +----------+ +------+
|  +---------------+ +---------------+  | |Today| | Breakfast| | Lunch    | |Snack |
|  | Breakfast     | | Lunch         |  | |Hist| | 410 kcal | | 420 kcal | |160kc |
|  | 09:15 · Today | | 14:10 · Today |  | |Alts| | Ful...   | | Chicken..| |Yogurt|
|  | Ful + Baladi  | | Chicken+Salad |  | |Rept| +----------+ +----------+ +------+
|  |               | |               |  | |    |                                  |
|  | 410 kcal      | | 420 kcal      |  | |+Log| +----------+ +----------+ +------+
|  | P16 C58 F12   | | P42 C18 F14   |  | |    | | Dinner   | | Lunch    | | ...  |
|  +---------------+ +---------------+  | |    | | 510 kcal | | 580 kcal | |      |
|  +---------------+ +---------------+  | +----+----------------------------------+
|  | Snack         | | Dinner        |  |
|  | 17:00 · Yest. | | 20:30 · Yest. |  |
|  | Apple + Nuts  | | Lentil Soup   |  |
|  | 185 kcal      | | 340 kcal      |  |
|  +---------------+ +---------------+  |
|                        ( + Log/Check )|
+---------------------------------------+
| [Today] | [History] | [Alts] | [Repts]|
+---------------------------------------+
```

*Tap any card:* Opens `Sub-03 Meal Detail & Edit Sheet` (Edit portions, Duplicate to today, Delete with 4s Undo).

---

### S05 — Alternatives (Recipes & Snack Swaps)

**Entry:** Bottom Tab 3 (`Alternatives`), or deep-linked from `S03 Check First` (*"See Lighter Alternatives"*).  
**Key Rules:** User's dietary restrictions are locked as active filter pills so every suggestion respects them.

```text
+---------------------------------------+
|  Alternatives                         |
|  [ Snack Swaps ]  [ Lighter Recipes ] |
+---------------------------------------+
|  Active filters: [Lactose-free] [Low sugar]
|                                       |
|  What snack or meal are you craving?  |
|  +---------------------------------+  |
|  | e.g. Chocolate biscuit / Chips  |  |
|  +---------------------------------+  |
|  [      Find 3 Healthier Swaps     ]  |
|---------------------------------------|
|  3 HEALTHIER OPTIONS                  |
|  +---------------------------------+  |
|  | 1. Roasted chickpeas + cumin    |  |
|  |    130 kcal · Crunchy & high    |  |
|  |    fiber without added sugar.   |  |
|  |                 [ Check / Log ] |  |
|  +---------------------------------+  |
|  +---------------------------------+  |
|  | 2. Apple slices + 1 tsp tahina  |  |
|  |    145 kcal · Natural sweetness |  |
|  |    with healthy sesame fats.    |  |
|  +---------------------------------+  |
|  +---------------------------------+  |
|  | 3. Cucumber & mint labneh (LF)  |  |
|  |    95 kcal · Cooling, light &   |  |
|  |    lactose-free.                |  |
|  +---------------------------------+  |
|                                       |
|  [i] General wellness only — not medical advice.
|                        ( + Log/Check )|
+---------------------------------------+
| [Today] | [History] | [Alts] | [Repts]|
+---------------------------------------+
```

---

### S06 — Reports & Profile

**Entry:** Bottom Tab 4 (`Reports`).  
**Sections:** Top toggle (`Reports` | `Profile & Settings`) or clean unified scroll.

```text
+---------------------------------------+
|  Reports & Profile                    |
|  [  Reports  ]   [ Profile & Settings ]
+---------------------------------------+
|  --- REPORTS VIEW ---                 |
|  [ 7 Days ]  [ 30 Days ]              |
|  +---------------------------------+  |
|  | Avg intake: 1,580 kcal / day    |  |
|  | Days within target: 5 of 7      |  |
|  |                                 |  |
|  |   |   |   |   |   |   |   |     |  |
|  | --+---+---+---+---+---+---+-- Target
|  |   M   T   W   T   F   S   S     |  |
|  +---------------------------------+  |
|                                       |
|  --- PROFILE & SETTINGS VIEW ---      |
|  Mariam Hassan · Target: 1,650 kcal   |
|  [ Edit Body Profile & Restrictions ] |
|                                       |
|  AI Key (BYOK): ••••••••3F9A  [Edit]  |
|  Language:      [ English | العربية ] |
|  Appearance:    [ Light   | Dark    ] |
|  Data Sources:  Egyptian DB · USDA · OFF
|  [ Sign Out ]                         |
+---------------------------------------+
| [Today] | [History] | [Alts] | [Repts]|
+---------------------------------------+
```

---

## 3. Sub-Sheets (`Sub-01` to `Sub-03`)

| Sub-Sheet | Trigger | Key Controls |
|---|---|---|
| **`Sub-01` BYOK AI Key Sheet** | `S06` Profile (`AI Key`) or `S03` Missing-Key pill | Masked key input (`flutter_secure_storage` only), `Test Key` button, `How to get a free Gemini key` link, `Delete Key` button. |
| **`Sub-02` Custom Food Sheet** | `S03` Search (`+ Custom Food`) | Name (EN/AR), Serving Unit (`plate`, `loaf`, `g`, `ml`, `piece`), Calories, Protein/Carbs/Fat, `Save & Add`. |
| **`Sub-03` Meal Detail & Edit** | Tap any meal on `S02` or `S04` | Itemized breakdown, inline portion steppers, `Duplicate to Today`, `Delete` (triggers 4s Undo Snackbar). |

---

## 4. Arabic RTL Mirroring Wireframe Note

When `Locale('ar')` is active (`Directionality(textDirection: TextDirection.rtl)`):
* **Bottom Nav & `NavigationRail`:** `Today` (`اليوم`) starts on the **right** (`History` → `Alternatives` → `Reports`).
* **Floating Action Button (`+ Log / Check`):** Moves to the **bottom-left** (`AlignmentDirectional.bottomEnd`).
* **`Stack` Floating Pill on `S03`:** Positioned with `PositionedDirectional(top: -10, end: 16)` so it snaps cleanly to the **top-left** in Arabic and **top-right** in English.
* **Linear Macro Bars:** Fill **Right → Left**; circular calorie ring on `S02` continues **clockwise from 12 o'clock**.
