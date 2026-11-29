# ObservationCommonTests test cases

Test data for the `ObservationCommonTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). The `example` folder is a single patient context (`Patient/example`).

Most of the resources are a copy of the Observation, DiagnosticReport, and Patient resources from the
FHIRCommonTests `example` test case, where the tests numbered `_51_` through `_78_` were defined before
the Observation functions moved from FHIRCommon to ObservationCommon. The following synthetic resources
were added for the functions added in ObservationCommon:

| Resource | Data | Used for |
|----------|------|----------|
| `Observation/interpretation-positive` | A final laboratory observation with an interpretation of `POS` | `hasInterpretation`, `isPositive`, `positive` |
| `Observation/interpretation-negative` | A final laboratory observation with an interpretation of `NEG` | `hasInterpretation`, `isNegative`, `negative` |
| `DiagnosticReport/preliminary-report` | A diagnostic report with a status of `preliminary` | DiagnosticReport `isResulted` and `resulted` |

The copied `Observation/blood-pressure` (systolic 109 mm[Hg], diastolic 44 mm[Hg]) is used for the
`component`, `systolic`, and `diastolic` tests, and the copied `DiagnosticReport/cbc` (with four results)
for the DiagnosticReport `results` test. Note that the copied `Observation/example` (a hemoglobin
observation) also has systolic and diastolic components.
