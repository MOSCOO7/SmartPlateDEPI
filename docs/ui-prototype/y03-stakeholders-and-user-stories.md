# y03 — Stakeholders & User Stories

> **SmartPlate** · AI-Driven Dietary Health Assistant  
> Prepared by: Yassin Mohamed Ahmed Sayed (Team Lead & UI/UX Design Lead)  
> Date: 30 Nov 2026

---

## Part 1 — Stakeholder Analysis

SmartPlate serves four primary stakeholder groups across end users, the development team, DEPI evaluators, and external data/AI providers.

### 1. End Users (Primary Stakeholders)

| Stakeholder | Description | Core Needs & Expectations | Success Criteria |
|---|---|---|---|
| **Weight-loss & Wellness Users** *(Persona: Mariam)* | Adults in Egypt/MENA managing weight or cutting sugar/lactose without weighing every gram. | Quick Arabic/English meal logging, accurate Egyptian dish nutrition, non-judgmental feedback, restriction-aware snack swaps. | Log a meal in `< 5 s` online; zero medical advice; restrictions respected 100% of the time. |
| **Fitness & Macro Trackers** *(Persona: Karim)* | Students and busy professionals tracking protein/macros and planning meals on the go. | Natural-language entry, pre-meal checking ("check before you eat"), cross-device sync (phone & tablet). | Real-time Firestore sync across devices; editable portions; accurate macro breakdown. |

### 2. Project Team (Internal Stakeholders)

| Member | Role | Core Needs & Dependencies |
|---|---|---|
| **Yassin Mohamed Ahmed Sayed** | Team Lead & UI/UX Design Lead | Clear requirements from `y02`/`y03`, timely Flutter skeleton (`a03`) to build theme/screens (`y07`, `y08`), smooth handoff to Mohamed (`m08`), aligned presentation slides. |
| **Ahmed Mohamed Ahmed Mohamed** | AI & Cloud | Clean GitHub branching (`main`/`develop`/feature), well-defined Firestore schema & security rules, stable Dio/API contracts from Mohamed, UI settings screen for BYOK (`a07`). |
| **Mohamed Hesham Ismail Ibrahim** | App Logic & Quality | Completed Flutter UI screens (`y08`) by Wed 2 Dec to wire Riverpod providers (`m08`), documented AI JSON schema (`a08`), and clear requirements for unit/widget/integration tests (`m11`). |

### 3. DEPI Evaluators & Instructors (Academic / Governance Stakeholders)

| Stakeholder | Role | Core Needs & Expectations |
|---|---|---|
| **DEPI Track Evaluators & Instructor** *(Group `CLS CAI5_SWD8_S2`)* | Evaluate graduation project quality, documentation, and live demo on **4 Dec 2026**. | All 22 required DEPI deliverables uploaded to GitHub `/docs`, clean architecture, `100%` unit-test coverage of calculation logic, `> 99%` crash-free sessions, signed release APK, and clear team presentation. |

### 4. External Data & Infrastructure Providers

| Provider | Role in SmartPlate | Requirements, Limits & Constraints |
|---|---|---|
| **USDA FoodData Central API** | Verified fallback nutrition data for generic/international foods. | Requires `data.gov` API key (`1,000 req/hr/IP`; demo key limited to `30 req/hr`); public domain (CC0) — standard attribution recommended. |
| **Open Food Facts API** | Packaged & branded food nutrition values. | Requires descriptive `User-Agent` header; strict per-endpoint rate limits (must cache repeated lookups locally/in Firestore); ODbL/DbCL license requires **clear attribution** in the UI/docs. |
| **AI Providers (Google Gemini free tier default / BYOK)** | Natural-language meal parsing, recipe generation, snack-swap discovery. | Users supply their own API key encrypted locally (`flutter_secure_storage`), never logged or stored in Firestore; strict JSON output + general-wellness-only guardrails. |
| **Firebase (Auth & Cloud Firestore)** | User authentication, Egyptian food DB, per-user meal sync & offline persistence. | Free Spark plan (no billing); strict security rules (`users/{uid}/meals` readable/writable only by owner); offline-first persistence enabled. |

---

## Part 2 — User Stories (All Features)

### Epic 1: Onboarding, Body Profile & Non-Medical Guardrails

* **US-01 (Account & Sign-In):**  
  *As a* new user,  
  *I want* to sign up or sign in using email or Google,  
  *so that* my profile, custom foods, and meal logs are securely tied to my account and synced across devices.
* **US-02 (Non-Medical Disclaimer):**  
  *As a* first-time user,  
  *I want* to see a clear notice that SmartPlate provides general wellness guidance only and never medical advice,  
  *so that* I understand its boundaries and consult a doctor for medical conditions.
* **US-03 (Body Profile & Targets):**  
  *As a* user setting up my profile,  
  *I want* to enter my sex, age, height, weight, daily activity level, goal (lose, maintain, or gain), target weight, and dietary restrictions,  
  *so that* the app automatically calculates my BMI, BMR (Mifflin-St Jeor), TDEE, and a safe daily calorie target.

### Epic 2: Egyptian Food Database & Custom Foods

* **US-04 (Search Egyptian Food DB):**  
  *As a* user in Egypt,  
  *I want* to search popular local dishes (such as *koshari, ful, baladi bread, molokhia, mahshi, shawarma*) in Arabic or English,  
  *so that* I can log everyday meals accurately without guessing foreign substitutes.
* **US-05 (Add Custom Foods & Recipes):**  
  *As a* user who cooks at home,  
  *I want* to save my own custom foods or home recipes with calories and macros once,  
  *so that* I can reuse them in one tap anytime.

### Epic 3: Natural-Language Logging & AI Food Search

* **US-06 (Natural-Language Meal Parsing):**  
  *As a* busy user,  
  *I want* to describe what I ate in plain Arabic or English (e.g., *"a small plate of koshari and a glass of orange juice"*),  
  *so that* the AI extracts the structured foods, quantities, and units in seconds.
* **US-07 (Confirm & Edit Portions):**  
  *As a* user reviewing a parsed meal,  
  *I want* to edit food items or portion sizes on the result card before saving,  
  *so that* any AI estimation error is corrected and only verified database numbers are saved.
* **US-08 (AI Fallback Food Search & Caching):**  
  *As a* user logging an unlisted food,  
  *I want* the AI to identify the item and fetch its nutrition values from USDA or Open Food Facts (then cache it for next time),  
  *so that* I rarely hit a dead end when logging varied meals.

### Epic 4: Daily Total, Meal Checking & History

* **US-09 (Today's Running Total):**  
  *As a* user opening the Today screen,  
  *I want* to see my total calories and macros eaten today alongside what is left in my daily target,  
  *so that* I know where I stand at a glance without feeling shamed.
* **US-10 (Check Before You Eat):**  
  *As a* user planning my next meal,  
  *I want* to check a planned meal against my remaining daily target *before* eating or logging it,  
  *so that* I can see if it fits my goal or by how much it goes over and adjust accordingly.
* **US-11 (Meal History Grid):**  
  *As a* user reviewing past meals,  
  *I want* to browse my logged meals in a responsive `GridView` (2 columns on phones, more on tablets) and edit or delete entries,  
  *so that* my food log stays accurate and easy to scan on any screen size.

### Epic 5: Alternatives, Recipes & Wellness Tips

* **US-12 (Restriction-Aware Recipe Generator):**  
  *As a* user with dietary restrictions (e.g., lactose intolerant, vegetarian, cutting sugar),  
  *I want* to generate lighter recipe ideas tailored to my macro targets and restrictions,  
  *so that* every suggestion is safe and relevant to my diet.
* **US-13 (Healthier Snack Swaps):**  
  *As a* user craving a snack,  
  *I want* to enter my favorite snack and receive three healthier alternatives with a short one-line reason for each,  
  *so that* I can make better everyday choices without feeling deprived.

### Epic 6: Reports, Offline Sync & Reliability

* **US-14 (Weekly & Monthly Reports):**  
  *As a* user tracking long-term habits,  
  *I want* to view weekly and monthly charts of my average intake, days within target, and trend toward my goal,  
  *so that* I can see my progress over time.
* **US-15 (Offline Logging & Real-Time Sync):**  
  *As a* user with an unstable internet connection,  
  *I want* my meal logs to save locally offline and sync automatically via Firestore when I'm back online,  
  *so that* I never lose a logged meal and see identical data on my phone and tablet.

### Epic 7: BYOK Privacy, Localization & Accessibility

* **US-16 (Bring Your Own AI Key — BYOK):**  
  *As a* privacy- and cost-conscious user,  
  *I want* to paste my own Gemini (free tier) or AI provider key in Settings, test it, mask it, or delete it—stored encrypted on my device only—  
  *so that* the app stays free and my key is never sent to or stored on SmartPlate's servers.
* **US-17 (Graceful Non-AI Mode):**  
  *As a* user without an AI key (or offline),  
  *I want* all core non-AI features (BMI/BMR/TDEE, Egyptian food DB search, manual logging, daily totals, history, reports) to work normally with clear guidance on getting a free key,  
  *so that* the app remains immediately useful even without AI.
* **US-18 (Arabic RTL & English LTR Support):**  
  *As an* Arabic- or English-speaking user,  
  *I want* to switch the app language between Arabic (with proper right-to-left layout) and English,  
  *so that* every screen, chart, and food item feels natural in my preferred language.
