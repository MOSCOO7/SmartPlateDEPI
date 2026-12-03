# SmartPlate

SmartPlate is a bilingual (EN/AR) calorie-tracking and pre-meal check app built for the DEPI Cross Mobile App Development (Flutter) track, group `CLS CAI5_SWD8_S2`.

The standalone UI prototype lives in [`ui-prototype`](../../ui-prototype).

## Current status

This prototype uses local mock data and provides seven screens, a responsive shell, EN/AR + RTL layouts, Light/Dark/OLED/System appearance modes, charts, and six widget tests. It is kept separate from the Firebase-backed app at the repository root; the prototype itself does not connect to Firebase, food APIs, AI parsing, BYOK key storage, or sync.

## Run from the workspace root

In the VS Code terminal:

```powershell
Set-Location .\ui-prototype
flutter pub get
flutter run
```

Run checks from `ui-prototype`:

```powershell
flutter analyze
flutter test
```

## Deliverables

- Project infographic: [`infographic_slide.pdf`](../deliverables/infographic_slide.pdf) (one 16:9 slide)
- UI/UX guidelines: [`uiux-guidelines.pdf`](../design/uiux-guidelines.pdf)
- Design handoff + screen captures: [`README.md`](../design/figma-handoff/README.md)
- Figma design file (10 frames): [figma.com/design/CTmKWwsvcCDpnUnYRENTwR](https://www.figma.com/design/CTmKWwsvcCDpnUnYRENTwR)
- Personas & research: [`y02-personas-and-user-research.md`](./y02-personas-and-user-research.md)
- Stakeholders & user stories: [`y03-stakeholders-and-user-stories.md`](./y03-stakeholders-and-user-stories.md)
- Design system & color spec: [`y04-design-system-and-color-spec.md`](./y04-design-system-and-color-spec.md)
- Presentation Q&A + demo runbook: [`Presentation Runbook & Visual Q&A.pdf`](../deliverables/SmartPlate%20Presentation%20Runbook%20%26%20Visual%20Q%26A.pdf)
- Requirements reference: [`SmartPlate — AI-Driven Dietary Health Assistant.pdf`](../../SmartPlate%20%E2%80%94%20AI-Driven%20Dietary%20Health%20Assistant.pdf)
