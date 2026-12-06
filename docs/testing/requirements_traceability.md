# Requirements traceability

The IDs come from the [SmartPlate requirements specification, version 1.0](../SmartPlate_Requirements.pdf). Each mapping points to evidence and source or test paths in the case catalog.

| Requirement | Baseline capability | Cases |
| --- | --- | --- |
| FR-01 | Account creation and sign-in | [TC-001](test_cases.md#tc-001), [TC-002](test_cases.md#tc-002), [TC-003](test_cases.md#tc-003) |
| FR-02 | Profile details and target weight | [TC-004](test_cases.md#tc-004), [TC-005](test_cases.md#tc-005), [TC-006](test_cases.md#tc-006), [TC-010](test_cases.md#tc-010), [TC-011](test_cases.md#tc-011) |
| FR-03 | Dietary restrictions and preferences | [TC-005](test_cases.md#tc-005) |
| FR-04 | BMI with healthy range | [TC-007](test_cases.md#tc-007), [TC-008](test_cases.md#tc-008) |
| FR-05 | BMR calculation | [TC-009](test_cases.md#tc-009), [TC-010](test_cases.md#tc-010) |
| FR-06 | Activity-based energy expenditure | [TC-009](test_cases.md#tc-009) |
| FR-07 | Goal-based calorie target | [TC-004](test_cases.md#tc-004), [TC-009](test_cases.md#tc-009) |
| FR-08 | Searchable nutrition catalog | [TC-012](test_cases.md#tc-012) |
| FR-09 | Food selection and quantities | [TC-013](test_cases.md#tc-013), [TC-014](test_cases.md#tc-014) |
| FR-10 | Custom foods and saved recipes | [TC-015](test_cases.md#tc-015) |
| FR-11 | Natural-language entry | [TC-016](test_cases.md#tc-016), [TC-055](test_cases.md#tc-055), [TC-056](test_cases.md#tc-056), [TC-059](test_cases.md#tc-059) |
| FR-12 | Configured AI parsing | [TC-016](test_cases.md#tc-016), [TC-017](test_cases.md#tc-017), [TC-058](test_cases.md#tc-058) |
| FR-13 | Local-first lookup and API fallback | [TC-014](test_cases.md#tc-014), [TC-018](test_cases.md#tc-018), [TC-019](test_cases.md#tc-019), [TC-057](test_cases.md#tc-057) |
| FR-14 | Review and edit a meal before saving | [TC-020](test_cases.md#tc-020), [TC-055](test_cases.md#tc-055) |
| FR-15 | Calories and macronutrient calculation | [TC-013](test_cases.md#tc-013), [TC-020](test_cases.md#tc-020), [TC-021](test_cases.md#tc-021) |
| FR-16 | Current-day totals | [TC-023](test_cases.md#tc-023), [TC-048](test_cases.md#tc-048), [TC-049](test_cases.md#tc-049), [TC-050](test_cases.md#tc-050) |
| FR-17 | Calories remaining | [TC-023](test_cases.md#tc-023) |
| FR-18 | Planned meal check | [TC-024](test_cases.md#tc-024) |
| FR-19 | Target fit and overage | [TC-024](test_cases.md#tc-024), [TC-025](test_cases.md#tc-025), [TC-026](test_cases.md#tc-026) |
| FR-20 | Meal history persistence | [TC-021](test_cases.md#tc-021), [TC-022](test_cases.md#tc-022), [TC-024](test_cases.md#tc-024), [TC-027](test_cases.md#tc-027), [TC-048](test_cases.md#tc-048) |
| FR-21 | General wellness tips | [TC-031](test_cases.md#tc-031), [TC-033](test_cases.md#tc-033), [TC-058](test_cases.md#tc-058) |
| FR-22 | Restriction-aware recipes | [TC-031](test_cases.md#tc-031) |
| FR-23 | Three snack alternatives with reasons | [TC-032](test_cases.md#tc-032) |
| FR-24 | Weekly report | [TC-028](test_cases.md#tc-028), [TC-030](test_cases.md#tc-030), [TC-049](test_cases.md#tc-049), [TC-050](test_cases.md#tc-050) |
| FR-25 | Monthly report | [TC-029](test_cases.md#tc-029), [TC-030](test_cases.md#tc-030), [TC-049](test_cases.md#tc-049), [TC-050](test_cases.md#tc-050) |
| FR-26 | Cross-device sync | [TC-034](test_cases.md#tc-034) |
| FR-27 | Configure a personal AI key | [TC-033](test_cases.md#tc-033), [TC-035](test_cases.md#tc-035), [TC-036](test_cases.md#tc-036), [TC-058](test_cases.md#tc-058) |
| FR-28 | Use the configured key | [TC-032](test_cases.md#tc-032), [TC-037](test_cases.md#tc-037) |
| FR-29 | Arabic and English selection | [TC-042](test_cases.md#tc-042), [TC-059](test_cases.md#tc-059) |
| NFR-01 | Meal analysis within five seconds | [TC-051](test_cases.md#tc-051), [TC-056](test_cases.md#tc-056) |
| NFR-02 | Android and iOS support | [TC-001](test_cases.md#tc-001), [TC-052](test_cases.md#tc-052) |
| NFR-03 | Phone and tablet response | [TC-030](test_cases.md#tc-030), [TC-043](test_cases.md#tc-043), [TC-044](test_cases.md#tc-044), [TC-048](test_cases.md#tc-048) |
| NFR-04 | Arabic RTL and English LTR | [TC-042](test_cases.md#tc-042), [TC-043](test_cases.md#tc-043), [TC-059](test_cases.md#tc-059) |
| NFR-05 | Clear UI states | [TC-011](test_cases.md#tc-011), [TC-026](test_cases.md#tc-026), [TC-033](test_cases.md#tc-033), [TC-036](test_cases.md#tc-036), [TC-045](test_cases.md#tc-045), [TC-047](test_cases.md#tc-047), [TC-055](test_cases.md#tc-055), [TC-058](test_cases.md#tc-058) |
| NFR-06 | Device secure key storage | [TC-035](test_cases.md#tc-035) |
| NFR-07 | No key in database or logs | [TC-037](test_cases.md#tc-037) |
| NFR-08 | Per-user access | [TC-003](test_cases.md#tc-003), [TC-022](test_cases.md#tc-022), [TC-034](test_cases.md#tc-034), [TC-040](test_cases.md#tc-040), [TC-041](test_cases.md#tc-041) |
| NFR-09 | Offline saving and synchronization | [TC-046](test_cases.md#tc-046), [TC-057](test_cases.md#tc-057) |
| NFR-10 | Backoff and retries | [TC-039](test_cases.md#tc-039), [TC-057](test_cases.md#tc-057) |
| NFR-11 | Schema validation | [TC-017](test_cases.md#tc-017), [TC-055](test_cases.md#tc-055), [TC-056](test_cases.md#tc-056) |
| NFR-12 | Friendly transport and credential errors | [TC-038](test_cases.md#tc-038), [TC-057](test_cases.md#tc-057) |
| NFR-13 | Safe general wellness guidance | [TC-031](test_cases.md#tc-031) |
| NFR-14 | Above 99 percent crash-free | [TC-053](test_cases.md#tc-053) |
| NFR-15 | 100 percent nutrition logic unit coverage | [TC-054](test_cases.md#tc-054) |

## Draft items requiring acceptance review

- FR-02 target weight is optional and was saved in the development repository. Production reload awaits authorized Firestore testing.
- FR-04 calculator tests exercise BMI and its categories. The onboarding preview now displays the BMI and category.
- FR-10 the lookup service caches external foods. The baseline UI has no create-and-save flow for user-authored custom recipes.
- FR-14 the description can be revised and calculated again. Confirm whether the approved requirement requires direct per-item editing.
- FR-23 exact output count and explanation quality need live testing with approved fixtures.
- FR-26 and NFR-08–09 require authorized Firebase conditions. NFR-01, NFR-14 and NFR-15 require actual measurement.
