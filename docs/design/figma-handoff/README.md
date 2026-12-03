# y05 — Design Handoff & Screen Documentation (Latest UI)

> **SmartPlate** · AI-Driven Dietary Health Assistant (DEPI Group `CLS CAI5_SWD8_S2`)  
> **Deliverable:** Design handoff package + Figma source for the latest implemented UI  
> **Prepared by:** Yassin Mohamed Ahmed Sayed (Team Lead & UI/UX Design Lead)  
> **Date:** 2026-12-02  
> **Source of truth:** current Flutter implementation in `ui-prototype/lib/` (local mock data)  
> **Companion:** [`../uiux-guidelines.pdf`](../uiux-guidelines.pdf) — the UI/UX guidelines for this design

---

## Why this document exists

The UI was implemented in Flutter and then mirrored into a Figma file. This document captures the **current screen designs** as a design handoff package: screen inventory, layout specs, component mapping, token usage, and exported screen visuals for documentation/presentation.

## Figma source

- **Figma file:** [SmartPlate design file](https://www.figma.com/design/CTmKWwsvcCDpnUnYRENTwR)
- **Page:** `Screens`
- **Frames:** 10 device frames at 440 × 940, laid out in flow order (plus board title/subtitle labels)
- **Source of truth:** the Flutter implementation in `ui-prototype/lib/`; the Figma file mirrors its layout, copy, and tokens

| # | Figma frame | Node ID | Flutter screen |
|---|---|---|---|
| 01 | SmartPlate · Splash | `17:4` | `SplashScreen` |
| 02 | SmartPlate · 1. Body profile | — | `OnboardingScreen` step 1 (Arabic RTL) |
| 03 | SmartPlate · 2. Activity and goal | — | `OnboardingScreen` step 2 (Arabic RTL) |
| 04 | SmartPlate · 3. Dietary preferences | — | `OnboardingScreen` step 3 (Arabic RTL) |
| 05 | SmartPlate · Today | `17:11` | `TodayScreen` |
| 06 | SmartPlate · History | `17:113` | `HistoryScreen` |
| 07 | SmartPlate · Swaps | `18:76` | `AlternativesScreen` |
| 08 | SmartPlate · Reports | `18:174` | `ReportsScreen` |
| 09 | SmartPlate · Check a meal | `18:2` | `LogMealScreen` (check mode) |
| 10 | SmartPlate · Log meal | `43:2` | `LogMealScreen` (log mode) |

## Screen capture package

- Exported screen captures: `docs/design/figma-handoff/screens/`
- Capture source: Flutter web-server run with deterministic screen routes (`?screen=...`)
- Figma frame size: `440 × 940`; keep the same 20–24px horizontal content gutter
- **Grid:** 4px base, 8px layout rhythm
- **Styles:** colors/text mapped from the “Design tokens used” table below

## Screen inventory

| # | Screen | Route / Entry | Capture | Primary purpose |
|---|---|---|---|---|
| 01 | Splash | App launch / `?screen=splash` | `screens/01-splash.png` | Branded animated launch with light background and SmartPlate SVG logo |
| 02 | Onboarding | First run / Edit profile / `?screen=onboarding` | `screens/02-onboarding.png` | Wellness disclaimer, body/profile setup, language selection, plan preview |
| 03 | Today | Tab 1 / `?screen=today` | `screens/03-today.png` | Daily calories remaining hero, macros, meal actions, today’s meals, tip |
| 04 | History | Tab 2 / `?screen=history` | `screens/04-history.png` | Past meal/day browsing, filters/search, meal cards |
| 05 | Alternatives | Tab 3 / `?screen=alternatives` | `screens/05-alternatives.png` | Lighter recipes and snack swaps, restriction-aware suggestions |
| 06 | Reports & Profile | Tab 4 / `?screen=reports` | `screens/06-reports.png` | Charts/reports + profile/settings, appearance/language, editable name |
| 07 | Log / Check Meal | FAB / CTA / `?screen=today&open=log` | `screens/07-log-meal.png` | Log or check-before-eating flow, parsed result, quick add, recents |

## Design tokens used (latest UI)

| Token | Value | Usage |
|---|---:|---|
| Canvas | `#F6F8F4` | App background |
| Surface Primary | `#FFFFFF` | Cards, sheets |
| Surface Secondary | `#EEF3EC` | Tonal fills, chips, tracks |
| Forest / Inverse | `#0F2A23` | Strong brand, FAB/light nav contrast |
| Mint / Action | `#34D399` | Primary action, progress, highlights |
| Text Primary | `#102A22` | Main text |
| Text Secondary | `#5D7068` | Supporting text |
| Text Tertiary | `#6B7D75` | Captions/placeholders |
| On-track | bg `#DDF5EA` / fg `#0B6B47` | Positive status |
| Near target | bg `#FFF4D6` / fg `#94631A` | Gentle caution |
| Over target | bg `#FEE6DC` / fg `#B44F36` | Warm, non-punitive overage |
| Protein | `#177A4F` | Macro bar |
| Carbs | `#D97706` | Macro bar |
| Fat | `#0284C7` | Macro bar |

Typography: **Space Grotesk** for display/KPI, **Inter** for EN UI, **Cairo/Tajawal** for AR UI. Numbers should use tabular figures where possible.

## Component mapping (Flutter -> Figma)

| Flutter component | Figma component suggestion | Notes |
|---|---|---|
| `SmartPlateCard` | `Card/Surface` | 24 radius, subtle border, light shadow in light mode |
| `AppBottomNav` | `Nav/Bottom/4-tab+dock` | Center 72px FAB gap, selected mint pill |
| `NavigationRail` | `Nav/Rail` | Wide layout >=700px |
| `AppSegmented` | `Control/Segmented` | Used for mode, appearance, filters |
| `HeroMacroStat` / `MacroProgress` | `Macro/ProgressRow` | P/C/F with labels; no color-only meaning |
| `WeeklyBarChart` / `MacroDonut` / `WeightSparkline` | `Chart/*` | Calm, tabular labels, dashed target |
| `WellnessTipCard` | `Card/Tip` | Supportive wellness framing |
| `SplashScreen` | `Screen/Splash` | Light background, animated logo fade/scale/slide |
| `LogMealScreen` | `Sheet/LogCheck` | Check-first/log modes, quick add, recents |

## Screen notes

### 01 Splash
- Light canvas background only.
- Centered SmartPlate SVG logo.
- Motion: fade + scale + slight upward slide; reduced motion shows briefly.

### 02 Onboarding
- Includes wellness disclaimer and setup flow.
- Language toggle EN/AR.
- Plan preview uses calm supportive tone.

### 03 Today
- Hero calorie ring/card shows remaining/eaten/target.
- Macro bars: Protein/Carbs/Fat.
- CTAs: Log meal, Check before eating.
- Today’s meals list and tip card.

### 04 History
- Date/filter/search patterns.
- Meal/day cards with calories and macro summary.
- Empty state should guide to logging.

### 05 Alternatives
- Recipes and snack swaps.
- Restriction-aware, wellness-only suggestions.
- Save/over-target framing stays warm.

### 06 Reports & Profile
- Weekly/monthly charting and macro split.
- Profile card with editable name (new): Edit opens dialog, updates Today greeting/avatar initial.
- Settings: language, appearance (System/Light/Dark/OLED), AI key placeholder.

### 07 Log / Check Meal
- Dual intent: log meal or check before eating.
- Quick add chips and recent meals.
- Result card with calories/macros and supportive impact messaging.

## Fidelity / status

- **Visual design:** high-fidelity in the Flutter implementation; all screens are mirrored as static Figma frames at `440 × 940`.
- **Figma parity:** 10/10 frames present. The 3 onboarding steps count as one screen; Log and Check are the two intent states of the meal screen. The Figma file is a static design source, not an interactive prototype; it has no wired flows or variants.
- **Interaction/data:** mock data / UI-state only; backend, auth, AI, and sync wiring belong to the App Logic & AI tracks.
- **Accessibility:** RTL/AR supported, reduced motion respected, tabular numbers preferred, contrast tuned.

## Files added/updated for this handoff

- [Figma file](https://www.figma.com/design/CTmKWwsvcCDpnUnYRENTwR) — page `Screens`, 10 frames
- `docs/design/figma-handoff/README.md` (this file)
- `docs/design/figma-handoff/screens/*.png`
- `docs/design/figma-handoff/figma/log-meal.html` — 440 × 940 HTML source for the Log meal frame
- `docs/design/figma-handoff/figma/log-meal-preview.png` — 440 × 940 render of that source
- `ui-prototype/lib/main.dart` — debug/documentation screen routes (`screen`, `open`)
- `ui-prototype/lib/app/smart_plate_app.dart` — initial tab/flow support for capture routes
