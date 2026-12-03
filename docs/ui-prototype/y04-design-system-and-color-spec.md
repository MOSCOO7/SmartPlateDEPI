# SmartPlate — Exhaustive Design System, Navigation Architecture & Bilingual Localization Specification

> **Document ID:** `y04-design-system-and-color-spec`  
> **Project:** SmartPlate — AI-Driven Dietary Health Assistant (DEPI Group `CLS CAI5_SWD8_S2`)  
> **Author:** Yassin Mohamed Ahmed Sayed (Team Lead & UI/UX Design Lead)  
> **Date:** 30 Nov 2026  
> **Status:** Authoritative design target for Flutter UI implementation (`y05`, `y07`, `y08`, `y09`, `m08`)  
> **Companion Documents:** `docs/ui-prototype/README.md` · `docs/ui-prototype/y02-personas-and-user-research.md` · `docs/ui-prototype/y03-stakeholders-and-user-stories.md`  
> **Implementation status (3 Dec 2026):** This document defines the intended system, not proof that every capability is built. The current Flutter app implements the visual tokens, responsive navigation, 7 screens/routes, EN/AR + RTL, Light/Dark/OLED/System, and charts on local mock data. Firebase, food APIs, AI parsing, secure BYOK storage, body calculations in the UI, and sync are still being integrated.

---

## How to Use This Document

This specification consolidates UX strategy, behavioral psychology, navigation architecture, color & surface tokens (Light + Dark), bilingual typography (English LTR + Arabic RTL), component geometry, and localization rules into one self-contained blueprint. Downstream engineers and AI assistants implementing `y07` (reusable Flutter widgets) and `y08` (the 6 core screens) should treat every token name, contrast rule, flow state, and directional convention here as canonical—without re-deriving colors, guessing layout behavior, or inventing new navigation patterns.

---

## 1. Competitive Play Store UX Critique & Navigation Advantage

Mainstream Play Store nutrition trackers (MyFitnessPal, Yazio, Lose It!, Cronometer) collectively suffer a **~70% abandonment rate within 100 days** and **3–10% Day-30 retention**. A structural audit of their navigation, database UX, and visual feedback reveals five recurring failures that SmartPlate explicitly eliminates.

### 1.1 Why Competing Apps Fail

| Failure Area | What Mainstream Play Store Apps Do Wrong | Real Impact on Users (Mariam & Karim) |
|---|---|---|
| **1. Navigation Bloat & Feature Burial** | Jam 5+ bottom tabs, hamburger drawers, social feeds, blog cards, GLP-1 trackers, and "Go Premium" banners into the home screen. Core diary and macro summaries get pushed below the fold or behind 3+ taps. | Increases cognitive load on opening; simple daily logging feels like navigating an enterprise dashboard (12–22 min/day friction). |
| **2. Search Fatigue & Database Pollution** | Rely on massive uncurated crowdsourced tables. Searching *"chicken breast"* or *"koshari"* returns 20–40 conflicting entries with inconsistent units (`oz`, `cup`, `100g`) or completely lacks Egyptian staples. | Users waste minutes verifying macros or settle for wrong Western substitutes (*"stuffed cabbage"* instead of *mahshi*). |
| **3. Retroactive-Only Logging Blindspot** | Assume users only open the app *after* eating. Checking whether a planned lunch fits remaining calories/macros requires faking a log entry, reading the damage, and manually deleting it afterward. | Fails to prevent overages in real time; leaves users reactive instead of empowered. |
| **4. Punitive Red Alerts & Streak Shame** | Flash harsh alarm-red bars (`#DC2626`/`#FF0000`) when a limit is crossed and reset visible daily streaks on a single missed day. | Triggers guilt, food anxiety, and the "all-or-nothing" broken-streak spiral—the #1 emotional driver of uninstalls. |
| **5. Monetization Walls & Broken RTL** | Lock key helpers behind aggressive paywall pop-ups and treat Arabic as an afterthought (LTR icons pointing wrong, clipped diacritics, unmirrored progress charts, no support for mixed Arabic/English queries). | Alienates Egyptian/MENA users who switch naturally between Arabic dish names and English UI. |

### 1.2 SmartPlate's 5 Structural Navigation Advantages

1. **4-Destination Calm Shell + Universal 1-Tap Action:**  
   All 6 core screens from the wireframe plan map into a clean, clutter-free architecture where every screen is **at most 1 tap away**:
   - **4 Primary Destinations:** `Today` · `History` · `Alternatives` · `Reports & Profile` (with `Onboarding` as the first-run setup gate, re-accessible from Profile).
   - **Universal Primary Action:** A high-contrast `Log / Check` action sits permanently within thumb reach—launching Screen 03 in **1 tap** from any screen. Zero ads, zero social feeds, zero paywall modals.
2. **Unified "Check Before You Eat" & "Log Meal" Dual-Mode Flow:**  
   Instead of separate screens or fake entries, Screen 03 (`Log or Check a Meal`) places a segmented mode switch at the top: **Check First** vs. **Log Meal**. Users describe or pick a meal once, preview its exact impact on today's remaining budget, and tap **Log This Meal** (1 tap) or **Find Lighter Swap** (1 tap to Screen 05).
3. **Verified-First Cascade Lookup with Natural Language Entry:**  
   - **Tier 1 (Instant, Zero Key):** Local/Firestore **Egyptian Food Database** (Arabic + English aliases, familiar Egyptian portions).
   - **Tier 2 (Natural Language AI — BYOK):** Free-text Arabic, English, or mixed Arabizi/English (`"طبق كشري صغير وعلبة زبادي"`) → strict JSON (`food`, `qty`, `unit`) → automatically matched to verified DB values.
   - **Tier 3 (Verified External Fallback):** USDA FoodData Central + Open Food Facts via Dio, cached locally/Firestore so the next user or next meal resolves instantaneously.
4. **Editable Stack Result Card + Zero-Friction Undo:**  
   Before anything hits today's total, results appear on a focused **Stack Result Card** with tap-to-step portion chips (`0.5×`, `1×`, `1.5×`, custom `g/ml/unit`) and clear source badges. Deleting or editing a logged meal never blocks with *"Are you sure?"* dialogs; it executes immediately with a **4-second non-blocking Undo Snackbar**.
5. **Graceful Non-AI & Offline Resilience:**  
   Without a BYOK Gemini key or internet, SmartPlate never locks down. Manual search, Egyptian food DB, custom foods, BMI/BMR/TDEE, meal checking, history, and reports all work seamlessly offline via Firestore persistence, while AI actions gently explain how to paste a free Gemini key in 30 seconds.

---

## 2. User Psychology & Behavioral Design Principles

Grounded in behavioral health psychology and cognitive ergonomics, every UI decision in SmartPlate obeys five strict behavioral rules:

### Principle 1: Eliminate Decision Fatigue (Hick's Law & Progressive Disclosure)
- **Rule:** Maximum **1 primary CTA** per viewport. Summarize today's status with **1 hero metric** (Calories Remaining / Target) and **3 compact macro bars** (Protein, Carbs, Fat). Hide per-ingredient breakdowns inside expandable cards until tapped.
- **Why:** Users deciding what to eat at lunch are already cognitively fatigued. Clean focal hierarchy keeps meal logging under 5 seconds online and under 3 taps manually.

### Principle 2: Replace Guilt with Supportive Self-Efficacy
- **Rule:** **Never use alarm red (`#FF0000` / `#DC2626`) for food intake or calorie overages.** Never punish missed days with broken-streak counters. Frame daily progress positively around **"Left today"** and **"Daily balance."** When a meal goes over target, use warm terracotta/coral (`#C2410C` / `#FF8A65`) paired with calm, forward-looking copy: *"+180 kcal above today's plan — no stress, you can lighten dinner or pick a swap."*
- **Why:** Self-compassionate framing sustains long-term tracking; shame triggers immediate churn.

### Principle 3: Epistemic Trust & Wellness-Only Boundaries
- **Rule:** Never let AI invent nutrition numbers. Every macro card displays a quiet **verification badge** (`Egyptian DB`, `USDA`, `Open Food Facts`, `Custom Food`). Every AI-parsed card marks quantities as *"Estimated portion — tap to adjust."* All tips, recipes, and onboarding screens maintain **strict general wellness framing**—never medical diagnosis, clinical claims, or treatment language.
- **Why:** Health users trust tools that separate AI convenience from verified nutritional math and clearly respect medical boundaries.

### Principle 4: Mobile-First Visual Scan-ability
- **Rule:** Lock all calorie, macro, weight, and date digits to **tabular lining figures (`tabular-nums`)** so numbers align vertically in lists, steppers, and live-updating result cards without horizontal jitter. Group cards with consistent 16dp outer margins and hairline borders rather than heavy drop shadows.
- **Why:** Calm visual rhythm lowers eye strain and allows 1-second glance comprehension on a phone held in one hand.

### Principle 5: Bilingual & Cultural Fluency (Zero Translation Friction)
- **Rule:** Support mixed-script input, Arabic RTL mirroring, and culturally authentic portion units (`طبق صغير`, `رغيف بلدي`, `معلقة كبيرة`, `كوباية`) natively—never forcing Egyptians into Western "cups" and "ounces."
- **Why:** Mental unit conversion (*"how many ounces is half a baladi loaf?"*) is a major hidden source of logging abandonment.

---

## 3. Information Architecture, Navigation Map & Core User Flows

### 3.1 Screen Inventory & Navigation Shell

SmartPlate consists of **6 core screens** (matching PDF Slide 14) plus **3 focused modal/sub-sheets** that never create dead ends:

| ID | Screen Name | Role in Navigation Shell | Primary Purpose |
|---|---|---|---|
| **S01** | **Onboarding & Setup** | First-run gate (re-openable via Profile) | Auth (Email/Google), Wellness Disclaimer, Body metrics (sex, age, height, weight, activity, goal, target weight, restrictions), live BMI/BMR/TDEE/Target preview. |
| **S02** | **Today (Home)** | Tab 1 (Default Landing) | Today's calorie hero ring/arc, remaining allowance, 3 macro progress bars, quick-action triggers (`Log Meal`, `Check Before Eating`), today's logged meals list, 1 contextual wellness tip. |
| **S03** | **Log or Check a Meal** | Universal Modal / Full-Screen Sheet (1 tap from anywhere) | Segmented mode (`Check First` / `Log Meal`), 3 entry modes (Natural-Language Text, Food DB Search, Quick Chips + Custom Food), **Stack Result Card** with editable portions & source badges. |
| **S04** | **History** | Tab 2 | Chronological meal cards in a responsive `GridView` (`2` cols phone, `3–4` cols tablet), date/meal-type filter chips, tap card for detail/edit/duplicate/delete with Undo. |
| **S05** | **Alternatives** | Tab 3 | Two clean segments: **Lighter Recipes** & **Snack Swaps** (3 healthier options + 1-line reason each), automatically filtered by user's dietary restrictions (locked safety pills). |
| **S06** | **Reports & Profile** | Tab 4 | Top segmented view or clean scroll: Weekly/Monthly `fl_chart` trends (avg intake, days within target, weight trend) + Profile, Goals/Restrictions editor, **BYOK AI Key Setup (`a07`)**, EN/AR Language toggle, Theme (Light/Dark), Data Attribution (Open Food Facts / USDA). |

**Sub-Sheets (Accessed In-Context, Never Top-Level Tabs):**
- **Sub-01:** `BYOK AI Key Sheet` (inside S06 Profile): Paste key, masked display, `"Test key"` button, `"Get free Gemini key"` guide link, `"Delete key"` button.
- **Sub-02:** `Custom Food / Home Recipe Sheet` (triggered from S03 Search empty state or `"+"` action): Save name (EN/AR), serving unit, calories, P/C/F once for instant reuse.
- **Sub-03:** `Meal Detail & Edit Sheet` (triggered by tapping any meal card on S02 or S04): Adjust portions, switch meal slot, duplicate to today, or delete (with 4s Undo).

### 3.2 Responsive Navigation Chrome (Phone vs. Tablet)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                       SMARTPLATE NAVIGATION SHELL                       │
└─────────────────────────────────────────────────────────────────────────┘

  FIRST-RUN GATE (Unauthenticated or Incomplete Profile)
  [Splash] ──► [Welcome + Auth (Email/Google)] ──► [S01 Onboarding (3 Steps)]
                                                          │
                                                          ▼
  PHONE (< 600dp)                             TABLET (>= 600dp)
  ┌───────────────────────────────┐           ┌─────────┬─────────────────┐
  │ Top Bar (Title + Profile Chip)│           │ NavRail │  Content Canvas │
  │                               │           │  (Start │  (Max 1040dp    │
  │     Active Tab Content        │           │   Edge) │   centered or   │
  │                               │           │         │   2-pane split) │
  │                        ┌─────┐│           │ [+ Log] │                 │
  │                        │ +   ││◄── 1-Tap  │  Today  │  S04 GridView:  │
  │                        │Log/ ││    to S03 │  Hist   │  3 cols (Med)   │
  │                        │Check││           │  Alts   │  4 cols (Exp)   │
  ├───────┬───────┬────────┴─────┤│           │  Report │                 │
  │ Today │History│ Alts │Reports││           └─────────┴─────────────────┘
  └───────┴───────┴──────┴───────┘
```

### 3.3 Core Step-by-Step User Flows & State Transitions

#### Flow A: First-Time Onboarding & Empty State (`S01 → S02`)
1. **Language & Wellness Gate:** Instant `English | العربية` pill toggle at top; clear card stating *"SmartPlate provides general wellness guidance only — never medical advice"* with explicit acknowledgment checkbox/action.
2. **Body Profile Stepper (3 lightweight steps, progress indicator at top):**
   - *Step 1:* Sex, Age, Height (`cm`), Weight (`kg`), Target Weight (`kg`).
   - *Step 2:* Activity Level (4 visual cards with everyday descriptions, e.g., *"Desk job + light walks"*) & Goal (`Lose`, `Maintain`, `Gain`).
   - *Step 3:* Dietary Restrictions chips (`Lactose-free`, `Vegetarian`, `Low sugar`, `Gluten-free`, `Nut allergy`, `Custom`) + Live **Plan Preview Card** showing computed **BMI**, **BMR**, **TDEE**, and **Safe Daily Calorie Target**.
3. **Transition to `S02 Today` (Empty State):** Today starts with an encouraging empty card (`"Ready for your first meal?"`), 3 one-tap Egyptian starter chips (e.g., *Ful + Baladi Bread*, *Omelette*, *Koshari*), and a clear `"Log or Check a Meal"` CTA—never a blank white void.

#### Flow B: Natural-Language Meal Parsing (`S03` — Target `< 5 s` online)
1. **Entry:** User taps `+ Log / Check` from any screen → opens `S03` in `Log Meal` mode (or `Check First` if launched from *"Check before eating"*).
2. **Input:** User types free text in Arabic, English, or mixed (*"a small plate of koshari and a glass of orange juice"* / *"طبق كشري صغير وكوباية عصير برتقال"*) OR taps quick-portion chips (`Baladi Loaf`, `Ful Bowl`, `Grilled Chicken`).
3. **Loading State:** Non-blocking shimmer skeleton on the result card area with calm micro-copy (*"Understanding your meal & checking nutrition databases…"*). Input stays visible so the user never feels stuck.
4. **Stack Result Card (`S03` Result State):**
   - **Header Stack:** Total Meal Calories (bold tabular numeral) + Protein/Carbs/Fat mini-pills + Target Impact Badge (*"Fits today's remaining 820 kcal"* or *"+120 kcal over target"*).
   - **Item Rows (Editable):** Each parsed item shows:
     - Matched food name + Source badge (`Egyptian DB` / `USDA` / `OFF`)
     - Quantity & familiar unit stepper (`−` `300 g (Small plate)` `+`) — tapping opens an inline bottom picker with familiar units (`Small plate`, `Medium plate`, `g`, `ml`, `tbsp`).
     - Live-recalculated item kcal + macros.
   - **Wellness Pairing:** 1 short general wellness tip + 1 optional lighter swap link.
5. **Commit:** Tapping **Save to Today** writes optimistically to local Riverpod state + Firestore offline queue, dismisses `S03`, updates `S02` progress ring smoothly, and shows a 4s confirmation snackbar with `Undo`.

#### Flow C: Pre-Meal "Check Before You Eat" (`S02 / S03 → S05`)
1. User selects **Check First** toggle in `S03` (or taps **"Check a meal"** shortcut on `S02`).
2. User enters or searches what they *plan* to eat (e.g., *"2 pieces of fried chicken and fries"*).
3. **Preview Impact Card** displays a dual-segment bar:
   - `[Already eaten today]` + `[This planned meal]` vs. `[Daily Target]`.
   - **Outcome Branch 1 (Within Target):** Mint-emerald pill *"Fits comfortably — 240 kcal left for later"* → Primary CTA: **Log When Eaten** / **Save for Later**; Secondary: **Close**.
   - **Outcome Branch 2 (Goes Over Target):** Warm coral pill *"+210 kcal over today's plan"* → Primary CTA: **See Lighter Alternatives** (deep-links directly to `S05` pre-seeded with the meal!) · Secondary CTA: **Adjust Portions** (scrolls up to steppers) · Tertiary: **Log Anyway** (zero judgment).

#### Flow D: Error, Offline & Missing-Key Fallback States
| Condition | User Experience & Recovery Path |
|---|---|
| **No BYOK AI Key Set** | Natural-language box stays visible with a calm inline pill: *"Add your free Gemini key to parse sentences automatically"* (`1 tap → Sub-01 BYOK Sheet`). Meanwhile, **Egyptian Food DB Search**, **Custom Foods**, and **Quick Chips** remain front-and-center and 100% functional. |
| **Invalid / Quota-Reached AI Key** | Inline banner on `S03`/`S05` with human-readable message (mapped via Mohamed's Dio interceptor): *"Your AI key couldn't verify or hit its free limit."* Actions: `Update Key` · `Search Database Instead`. |
| **Offline / Weak Internet** | Persistent subtle top/bottom connectivity pill (*"Offline mode — meals save on device & sync automatically"*). Local Egyptian DB cache works offline; AI features gracefully disable with `Search Cached Foods` fallback. |
| **Malformed AI JSON / Unknown Food** | Schema validator rejects invalid AI JSON silently; UI avoids raw errors and shows: *"Couldn't recognize that exact item—try typing simpler words or search our food list."* with pre-filled search button. |

---

## 4. Master Color Palette & Semantic Token System

SmartPlate's color system extends the brand's established botanical forest-and-mint identity (`#0F2A22`, `#3DDC97`, `#F5F8F2`, `#FF8A65`) into a complete, accessible, dual-theme semantic token architecture.

### 4.1 Core Brand Palette (Source of Truth)

| Brand Token | HEX | Role |
|---|---|---|
| `brandForest` | `#0F2A22` | Primary dark brand anchor, dark-surface base, light-mode display headings |
| `brandForestElevated` | `#143A2F` | Elevated dark card/surface, pressed dark controls |
| `brandMint` | `#3DDC97` | Vibrant primary accent, progress fill, active indicators on dark, primary highlight |
| `brandDeepEmerald` | `#177A4F` | Primary interactive action fill & accessible text/link green on light backgrounds |
| `brandSageCanvas` | `#F5F8F2` | Light-mode main scaffold canvas (calm off-white botanical tint, reduces eye glare) |
| `brandSageTint` | `#E9F0E6` | Light-mode secondary surface, chip fills, icon wells, progress bar tracks |
| `brandCoral` | `#FF8A65` | Warm gentle-caution accent (over-target direction, energy highlights) |
| `brandCoralInk` | `#C2410C` | Accessible burnt-coral text/icon ink on light surfaces (supportive, never harsh red) |

### 4.2 Complete Semantic Tokens (Light Mode & Dark Mode)

#### A. Surfaces, Canvas & Borders
| Semantic Token | Light Mode HEX / RGBA | Dark Mode HEX / RGBA | Usage |
|---|---|---|---|
| `bgCanvas` | `#F5F8F2` | `#0A1D17` | Root `Scaffold` background |
| `surfacePrimary` | `#FFFFFF` | `#0F2A22` | Standard cards, meal cards, bottom bar, rails |
| `surfaceSecondary` | `#E9F0E6` | `#143A2F` | Icon containers, chip backgrounds, input fills, empty-state wells |
| `surfaceElevated` | `#FFFFFF` (with `borderSubtle`) | `#1A4639` | Modal bottom sheets, Stack Result Card, popovers |
| `surfaceInverse` | `#0F2A22` | `#F5F8F2` | Snackbars, tooltips, high-emphasis hero banners |
| `borderSubtle` | `#DCE7DA` | `#1F4F40` | Default `1dp` card & divider borders |
| `borderStrong` | `#B8CDB6` | `#2E6D59` | Input borders, hovered/selected inactive borders |
| `borderFocus` | `#177A4F` | `#3DDC97` | Active text field & accessibility focus outline (`2dp`) |

#### B. Text & Ink Hierarchy
| Semantic Token | Light Mode HEX | Dark Mode HEX | Contrast Target vs. `surfacePrimary` |
|---|---|---|---|
| `textPrimary` | `#0F2A22` | `#F2F7F3` | `>= 12:1` (AAA) — Headings, food titles, hero numbers |
| `textSecondary` | `#3F5A50` | `#B2C7BE` | `>= 6.5:1` (AA+) — Body copy, timestamps, labels |
| `textTertiary` | `#627D72` | `#7E9B8F` | `>= 4.5:1` (AA) — Placeholders, captions, source tags |
| `textBrandAccent` | `#177A4F` | `#3DDC97` | `>= 4.8:1` (AA) — Links, active tab labels, DB badges |
| `textOnBrandPrimary` | `#FFFFFF` | `#0A1D17` | `>= 5.0:1` — Text inside primary buttons (`#177A4F` light / `#3DDC97` dark) |
| `textOnInverse` | `#FFFFFF` | `#0F2A22` | `>= 12:1` — Snackbar & hero dark card text |

#### C. Interactive Brand Controls
| Semantic Token | Light Mode HEX | Dark Mode HEX | Usage |
|---|---|---|---|
| `actionPrimaryBg` | `#177A4F` | `#3DDC97` | Primary CTA buttons, `+ Log / Check` FAB, active step |
| `actionPrimaryPressed` | `#115E3D` | `#2AC784` | Pressed state for primary buttons |
| `actionSecondaryBg` | `#E9F0E6` | `#1A4639` | Secondary tonal buttons, quick food chips |
| `actionSecondaryFg` | `#0F2A22` | `#E9F0E6` | Label & icon inside secondary tonal buttons |
| `accentHighlight` | `#3DDC97` | `#3DDC97` | Progress bar active fill, hero ring arc, selected chip accent |

#### D. Semantic Wellness & Technical States (Anti-Guilt Color Architecture)
| Semantic Token | Light Mode (Bg / Ink) | Dark Mode (Bg / Ink) | Strict Rule & Usage |
|---|---|---|---|
| `statusOnTrack` | Bg `#3DDC97` @ 18% (`#DCF7EB`) · Ink `#115E3D` | Bg `#3DDC97` @ 18% (`#173E31`) · Ink `#6EE7B7` | Within daily target, meal fits comfortably, goal met |
| `statusNearTarget` | Bg `#F59E0B` @ 16% (`#FEF3C7`) · Ink `#92400E` | Bg `#F59E0B` @ 18% (`#332813`) · Ink `#FCD34D` | 85–100% of daily calories used (gentle pacing cue) |
| `statusOverTarget` | Bg `#FF8A65` @ 18% (`#FFE8DF`) · Ink `#C2410C` | Bg `#FF8A65` @ 18% (`#3A241E`) · Ink `#FFA689` | **Used for calorie overages** (warm terracotta/peach—never harsh alarm red!) |
| `statusInfoAI` | Bg `#0EA5E9` @ 14% (`#E0F2FE`) · Ink `#0369A1` | Bg `#38BDF8` @ 16% (`#132D3B`) · Ink `#7DD3FC` | AI parsing indicators, USDA/OFF attribution, helpful onboarding tips |
| `statusTechnicalError` | Bg `#EF4444` @ 12% (`#FEE2E2`) · Ink `#B91C1C` | Bg `#F87171` @ 16% (`#3B191B`) · Ink `#FCA5A5` | **Reserved strictly for system failures** (invalid API key, network timeout, auth failure, validation error). **Never used for nutrition values.** |

#### E. Charts & Macro Bars (Accessible & Color-Blind Differentiated)
Always pair macro colors with explicit short labels (`P` / `C` / `F` or `بروتين` / `كربوهيدرات` / `دهون`) so color is never the sole carrier of meaning:
- **Calories / Primary Arc:** Light `#177A4F` (fill `#3DDC97`) | Dark `#3DDC97` (track `#1F4F40`)
- **Protein (`P`):** Light `#177A4F` | Dark `#3DDC97` (Emerald — strength & satiety)
- **Carbohydrates (`C`):** Light `#D97706` | Dark `#FBBF24` (Warm Amber — primary energy)
- **Fat (`F`):** Light `#0284C7` | Dark `#38BDF8` (Clear Sky-Teal — essential lipids)
- **Weekly/Monthly Target Reference Line:** Dashed `1.5dp` `#627D72` (Light) / `#7E9B8F` (Dark)

### 4.3 State Overlays, Opacity Layers & Elevation

| State / Layer | Token / Spec | Behavior |
|---|---|---|
| **Hover Overlay** | `textPrimary` @ `4%` (`0x0A...`) | Subtle tint on desktop/tablet pointer hover |
| **Pressed / Ripple** | `actionPrimaryBg` @ `12%` (`0x1F...`) | InkWell splash / scale `0.98` micro-press |
| **Disabled State** | Container `surfaceSecondary` @ `60%` · Text/Icon @ `38%` | Non-interactive buttons & unavailable offline AI actions |
| **Skeleton Shimmer** | Light: `#E9F0E6` → `#F5F8F2` · Dark: `#143A2F` → `#1E5243` | Smooth `1200ms` horizontal pulse (auto-mirrors direction in RTL) |
| **Modal Scrim** | `#0A1D17` @ `55%` (`rgba(10, 29, 23, 0.55)`) | Backdrop behind `S03` sheets and `Sub-*` modals |
| **Card Elevation** | Light: `elevation: 0` + `1dp` `borderSubtle` · Dark: `elevation: 0` + tonal surface step (`#0F2A22` on `#0A1D17`) + `1dp` `borderSubtle` | Avoids muddy gray shadows; uses crisp botanical surfaces |

---

## 5. Typography, Layout, Spacing & Component Style System (EN + AR)

### 5.1 Bilingual Font Pairing & Script Rules

| Role | English (LTR) Font | Arabic (RTL) Font | Why This Pairing Works |
|---|---|---|---|
| **Display & KPI Numerals** | `Space Grotesk` (Bold `700`, SemiBold `600`) | `Cairo` (Bold `700`, SemiBold `600`) | Both share crisp geometric apertures and confident modern personality matching the brand slides. |
| **UI Body, Labels & Inputs** | `Inter` (Regular `400`, Medium `500`, SemiBold `600`) | `Tajawal` (Regular `400`, Medium `500`, Bold `700`) | `Tajawal` has low stroke contrast and balanced proportions that pair harmoniously with `Inter` at small mobile sizes. |
| **System Fallback Stack** | `Inter`, `Roboto`, `SF Pro Text`, `sans-serif` | `Tajawal`, `Cairo`, `Noto Sans Arabic`, `sans-serif` | Zero broken glyphs if offline before font cache loads (`google_fonts` + bundled font assets recommended for APK reliability). |

**Critical Bilingual Script Rules:**
1. **Line Height (`height`):** Arabic glyphs have taller ascenders, deeper descenders, and optional diacritics (*tashkeel*). Increase line-height by `+0.15` to `+0.20` for Arabic (`height: 1.45–1.55` for body vs. `1.35` in English) so text never clips vertically inside fixed-height pills or cards.
2. **Letter Spacing (`letterSpacing`):** **Strictly `0.0` for all Arabic text.** Positive letter-spacing fractures cursive Arabic letter connections. Apply negative tracking (`-0.5` to `-0.2`) only on English display titles (`>= 24sp`).
3. **Optical Size Compensation:** Arabic scripts look ~8% visually smaller than Latin at identical point sizes. For body/caption roles (`<= 14sp`), bump Arabic font size by `+1.0sp` (e.g., `14sp` EN → `15sp` AR; `12sp` EN → `13sp` AR).
4. **Numeric Standard & Tabular Figures:**
   - Use **Western Arabic numerals (`0 1 2 3 4 5 6 7 8 9`)** across both English and Arabic UIs (standard across Egyptian/MENA fitness & tech apps for instant macro scanning).
   - Always apply `fontFeatures: [FontFeature.tabularFigures()]` on every calorie count, macro gram, weight, percentage, and chart axis label—paired with `Inter`/`Space Grotesk` fallback for numbers if an Arabic font's digits are proportional.

### 5.2 Unified Type Scale

| Token Name | Size (EN / AR) | Weight | Line Height (EN / AR) | Tracking (EN / AR) | Usage |
|---|---|---|---|---|---|
| `displayHero` | `36sp` / `36sp` | `700` | `1.10` / `1.25` | `-0.7` / `0` | Today calories remaining hero number |
| `headlineLarge` | `26sp` / `27sp` | `700` | `1.20` / `1.35` | `-0.4` / `0` | Screen titles (`Today`, `History`, `Onboarding`) |
| `headlineMedium` | `20sp` / `21sp` | `600` | `1.25` / `1.40` | `-0.2` / `0` | Section headings, Stack Result Card meal title |
| `titleCard` | `16sp` / `17sp` | `600` | `1.30` / `1.45` | `0` / `0` | Card titles, food item names, bottom sheet headers |
| `bodyPrimary` | `15sp` / `16sp` | `400` | `1.40` / `1.55` | `0` / `0` | Meal descriptions, wellness tips, recipe instructions |
| `bodySecondary` | `13sp` / `14sp` | `400` | `1.40` / `1.55` | `0` / `0` | Subtitles, portion details, timestamps |
| `labelButton` | `15sp` / `15sp` | `600` | `1.20` / `1.35` | `0` / `0` | Primary & secondary button labels |
| `labelChip` | `12sp` / `13sp` | `500` | `1.20` / `1.35` | `0` / `0` | Restriction chips, source badges (`Egyptian DB`), tabs |
| `labelMicro` | `11sp` / `12sp` | `500` | `1.20` / `1.35` | `0.2` / `0` | Chart axis ticks, disclaimer footnotes |

### 5.3 Spacing, Radii & Responsive Layout Grid

- **Base Unit:** `4dp` micro-grid (`8dp` primary rhythm).
  - `spaceXs = 4dp` · `spaceSm = 8dp` · `spaceMd = 12dp` · `spaceLg = 16dp` · `spaceXl = 24dp` · `space2xl = 32dp`
- **Page Gutter:** `16dp` horizontal on phones (`< 600dp`), `24dp` on tablets (`>= 600dp`).
- **Card Padding:** `16dp` standard (`20dp` on hero summary cards).
- **Corner Radii:**
  - `radiusSm = 8dp` (chips, small badges, inner progress tracks)
  - `radiusMd = 12dp` (text inputs, secondary buttons, nested item tiles)
  - `radiusLg = 16dp` (all standard cards, `History` grid cards, meal tiles)
  - `radiusXl = 24dp` (bottom sheets, hero `Today` card, Stack Result Card)
  - `radiusPill = 999dp` (status pills, primary CTA pill buttons, search bar)
- **Responsive Breakpoints (`LayoutBuilder` / `MediaQuery.sizeOf`):**
  - **Compact Phone (`< 600dp`):** Bottom Navigation Bar (`height: 68dp` + safe area); `History` `GridView` = **2 columns** (`crossAxisSpacing: 12dp`, `mainAxisSpacing: 12dp`); single-column scrollable content.
  - **Medium Tablet (`600dp – 839dp`):** Start-edge `NavigationRail` (`width: 80dp`); `History` `GridView` = **3 columns**; `Today` uses a 2-column split (Hero ring + Macros left/start, Today's meals right/end); max form width `560dp` centered.
  - **Expanded Tablet (`>= 840dp`):** Extended `NavigationRail` (`width: 220dp` with labels); `History` `GridView` = **4 columns**; max dashboard width `1040dp` centered.

### 5.4 Core Flutter Component Specifications

1. **Buttons (Min Touch Target `48dp` height across all controls):**
   - **Primary CTA:** Height `52dp`, `radiusPill`, fill `actionPrimaryBg`, text `textOnBrandPrimary` (`labelButton`), `elevation: 0`.
   - **Secondary Tonal:** Height `48dp`, `radiusMd` or `radiusPill`, fill `actionSecondaryBg`, text `actionSecondaryFg`.
   - **Outlined / Ghost:** Height `44dp` (padded to `48dp` tap target), `1dp` `borderStrong`, transparent fill, text `textBrandAccent`.
2. **Natural-Language Meal Composer (`S03`):**
   - Multi-line `TextFormField` (`minLines: 2`, `maxLines: 4`), `radiusLg`, fill `surfacePrimary`, `1.5dp` `borderStrong` (`2dp` `borderFocus` when focused).
   - Quick-insert portion chips row directly underneath (`4dp` gap) for 1-tap combo building (*"+ ربع رغيف بلدي"*, *"+ 1 egg"*, *"+ كوباية لبن"*).
3. **Stack Result Card (`S03` — Uses Flutter `Stack` as required):**
   - Base elevated card (`radiusXl`, `surfaceElevated`, `1dp` `borderSubtle`) layered via `Stack` with a floating top-end status pill (`Fits Today` in `statusOnTrack` or `+X kcal` in `statusOverTarget`) overlapping the card header edge cleanly without clipping or overflow (`OverflowBox` / safe padding `top: 14dp` so RTL & LTR both align cleanly via `PositionedDirectional`).
   - Internal list uses `Wrap` / flexible `Row` with `Expanded` food titles (`maxLines: 2`, `ellipsis`) so long Arabic or English names never cause `RenderFlex` overflow.
4. **History Meal Cards (`S04` `GridView`):**
   - `radiusLg`, `surfacePrimary`, `1dp` `borderSubtle`, `14dp` internal padding.
   - Top row: Meal slot chip (`Breakfast / فطور`) + timestamp; Middle: Dish title (`maxLines: 2`); Bottom: Bold tabular kcal + 3 compact macro dots (`P · C · F`).
   - Aspect ratio tuned (`childAspectRatio` ~`0.95–1.10` or `SliverGridDelegateWithFixedCrossAxisCount` + adaptive height / `LayoutBuilder`) with `textScaler` clamped gracefully (`1.0–1.3`) to prevent vertical overflow.
5. **Charts (`fl_chart` in `S06` Reports):**
   - Rounded bar top corners (`BorderRadius.vertical(top: Radius.circular(6))`), horizontal dashed target reference line, touch tooltip in `surfaceInverse`, no cluttered vertical grid lines.
6. **Calm Motion & Micro-Interactions:**
   - Hero progress arc / linear bars animate smoothly over `600ms` (`Curves.easeOutCubic`).
   - Card tap feedback: subtle scale `0.985` over `120ms`.
   - Shimmer & transitions respect `MediaQuery.disableAnimationsOf(context)` (`0ms` instant state snap when reduced motion is enabled).

---

## 6. Complete Bilingual Localization & RTL/LTR System (EN + AR)

### 6.1 Architectural Rules for Flutter Localization
- Configure `MaterialApp` with `supportedLocales: [Locale('en'), Locale('ar')]`, `GlobalMaterialLocalizations`, `GlobalWidgetsLocalizations`, and `GlobalCupertinoLocalizations`.
- Persist the user's selected locale in Riverpod + local preferences + Firestore user profile (`languageCode: 'en' | 'ar'`). Switching language updates the entire tree immediately without restarting the app.
- **Strictly forbid physical directional APIs:**
  - Use `EdgeInsetsDirectional` instead of `EdgeInsets.only(left/right)`.
  - Use `AlignmentDirectional` (`centerStart`, `centerEnd`, `topEnd`) instead of `Alignment.centerLeft/Right`.
  - Use `PositionedDirectional(start: ..., end: ...)` inside all `Stack` cards instead of `Positioned(left/right)`.
  - Use `BorderRadiusDirectional` instead of `BorderRadius.only(topLeft/topRight)`.

### 6.2 Icon & Chart Mirroring Matrix

| Element | Behavior on RTL (`ar`) | Rationale |
|---|---|---|
| Back / Forward Arrows, Chevrons | **Mirror** (`matchTextDirection: true`) | Navigation direction flows right-to-left in Arabic. |
| Linear Progress Bars (`Today` macros) | **Mirror** (fills from Right → Left) | Follows natural Arabic reading direction. |
| Weekly/Monthly Bar Charts (`S06`) | **Keep Chronological Left → Right OR Mirror consistently with localized axis**; recommended: **Time flows Start → End (`Mon → Sun` mirrored R→L in AR)** with axis labels right-aligned, while **Tooltip & Y-axis move to Start edge**. | Prevents cognitive mismatch with Arabic calendar flow; verify `fl_chart` `TextDirection` wrapper. |
| Checkmarks (`✓`), Clocks, Search Magnifier, Fire/Flame, Food Icons | **Do NOT Mirror** | Universal asymmetric icons lose meaning if flipped. |
| Circular Progress Ring (`Today` calories) | **Clockwise from 12 o'clock** (both EN & AR) | Analog clock direction is universally clockwise in both cultures. |

### 6.3 Mixed-Script (BiDi) & Query Input Handling
- When an Arabic UI displays an English brand/USDA food name (e.g., `"Greek Yogurt 170g"`), wrap the Latin span or input with `Directionality` / Unicode Bidi isolate (`\u2066...\u2069`) or `TextDirection` auto-detection on text fields so numbers and parentheses `(300 g)` never jump to the wrong side of the line.
- Search & Natural-Language TextField accepts Arabic (with or without *hamza* / *ta marbuta* normalization: `أ/إ/آ → ا`, `ة → ه`, `ى → ي`), English, or mixed sentences seamlessly.

### 6.4 Canonical Familiar Portion Unit Glossary (EN ↔ AR)

| Unit Key | English Display | Arabic Display | Typical Default Reference |
|---|---|---|---|
| `plate_sm` | Small plate | طبق صغير | ~250–300 g (e.g., Koshari, Pasta) |
| `plate_md` | Medium plate | طبق وسط | ~400–450 g |
| `loaf_baladi` | Baladi loaf | رغيف بلدي | 1 loaf (~100 g) / ½ loaf (`نص رغيف`) |
| `bowl` | Bowl | بولة / طبق غويط | ~250 ml (e.g., Molokhia, Lentil soup) |
| `tbsp` | Tablespoon | معلقة كبيرة | ~15 g / 15 ml |
| `tsp` | Teaspoon | معلقة صغيرة | ~5 g / 5 ml |
| `cup` | Cup / Glass | كوباية | ~240–250 ml |
| `piece` | Piece | قطعة / حبة | 1 item (e.g., Ta'meya patty, Egg, Apple) |
| `g` / `ml` | g / ml | جم / مل | Exact metric fallback |

### 6.5 Copy Tone & Wellness Guardrail Rules (EN + AR)

| Situation | Avoid (Punitive / Medical / Cluttered) | Use in SmartPlate (Warm / Clear / Wellness-Only) |
|---|---|---|
| **Calories Over Target** | *"OVER LIMIT! You failed today's goal."* | **EN:** *"180 kcal above today's plan — no worries, balance lightly at dinner."* <br> **AR:** *"أعلى من خطة اليوم بـ 180 سعر — عادي جداً، تقدر تخفف العشا أو تختار بديل أخف."* |
| **Missing AI Key** | *"Error 401: Unauthorized API key."* | **EN:** *"Add your free Gemini key in Settings to type meals in plain words. Food search works anytime."* <br> **AR:** *"أضف مفتاح Gemini المجاني من الإعدادات لوصف وجباتك بالكلام. البحث في قاعدة الأكلات متاح دائماً."* |
| **Disclaimer Footer** | *"Consult your physician to prevent diabetes or disease."* | **EN:** *"General wellness guidance only — not medical advice."* <br> **AR:** *"إرشادات صحية عامة فقط — ليست استشارة طبية."* |

---

## 7. Quick Implementation Checklist for `y05`, `y07`, `y08` & `m08`

- [ ] **Theme File (`app_theme.dart`):** Implement `SmartPlateColors` `ThemeExtension` with exact Light + Dark token pairs from **Section 4.2** so widgets never hardcode `Color(0x...)`.
- [ ] **Typography Helper (`app_typography.dart`):** Switch dynamically between `Space Grotesk` + `Inter` (`en`) and `Cairo` + `Tajawal` (`ar`) with `+0.15` Arabic line-height, `0.0` Arabic tracking, and `FontFeature.tabularFigures()` on all numbers (**Section 5.1–5.2**).
- [ ] **Directional Audit:** Zero occurrences of `EdgeInsets.only(left/right)`, `Positioned(left/right)`, or `Alignment.centerLeft/Right` across all widgets (**Section 6.1**).
- [ ] **6 Core Screens Wired cleanly (`y08` → `m08`):** S01 Onboarding, S02 Today, S03 Log/Check (with `Stack` result card & editable portions), S04 History (`GridView` 2/3/4 cols), S05 Alternatives (restriction-locked), S06 Reports & Profile (with `fl_chart` + BYOK settings).
- [ ] **State Completeness:** Every screen implements Empty, Loading (Shimmer), Offline, Error, and Success states with zero dead ends (**Section 3.3**).
