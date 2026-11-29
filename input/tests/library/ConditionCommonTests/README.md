# ConditionCommonTests test cases

Test data for the `ConditionCommonTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). The `example` folder is a single patient context (`Patient/example`), and contains a
copy of the Condition, AllergyIntolerance, and Patient resources from the FHIRCommonTests `example`
test case, where these tests were defined before the Condition and AllergyIntolerance functions moved
from FHIRCommon to ConditionCommon. The tests keep their FHIRCommonTests numbers.

| Resource | Used for |
|----------|----------|
| `Condition/example` | Category, clinical status, verification status, onset, abatement, and recorded date tests |
| `Condition/appendicitis-example`, `Condition/hc1` | An encounter diagnosis and a health concern, with onsets used by the relevant period tests |
| `Condition/asserted-example` | The assertedDate extension and `relevantDate()` falling back to it |
| `Condition/absent-onset-example` | Not tested directly (it is used by the FHIRCommonTests absentReason tests), but kept so that the list-level tests see the same Conditions as they did in FHIRCommonTests |
| `AllergyIntolerance/example` | Clinical status, verification status, onset, and recorded date tests |
| `AllergyIntolerance/example-refuted` | A verification status of refuted |
| `AllergyIntolerance/asserted-example` | The assertedDate extension and `relevantDate()` falling back to it |
