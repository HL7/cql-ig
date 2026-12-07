# TerminologyResourcesExample test cases

Test data for the `TerminologyResourcesExample` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). The `example` folder is a single patient context (`Patient/example`).

The library retrieves the terminology resources it uses (`[ConceptMap]` and `[CodeSystem]`) as data.
When the library is evaluated in the CQL VS Code extension (cql-language-server 5.0.0):

* `[CodeSystem]` is read from the implementation guide's `input/vocabulary/codesystem` folder, not
  from the test case folder, which is why the code system supplement examples are in that folder
  rather than in `input/examples`.
* `[ConceptMap]` is not read from the test case folder or from any folder of the implementation
  guide, so it returns no resources. The test case folder contains a copy of the
  `ConceptMap/encounter-type-to-class-example` example for evaluation environments whose data
  provider returns it.

| Resource | Used for |
|----------|----------|
| `Encounter/inpatient` | An inpatient encounter with a class of `IMP`, the class the concept map gives for the Encounter Inpatient value set |
| `Encounter/emergency` | An emergency department visit with a class of `AMB`, which is not the class the concept map gives for the Emergency Department Visit value set (`EMER`) |
| `MedicationRequest/oxycodone` | oxycodone hydrochloride 5 MG Oral Tablet, 1 tablet 4 times a day: a daily dose of 20 mg, with an ingredient conversion factor of 1.5 |
| `MedicationRequest/methadone` | methadone hydrochloride 10 MG Oral Tablet, 1 tablet 3 times a day: a daily dose of 30 mg, with a dose range conversion factor of 8 (21-40 mg/d) |
| `ConceptMap/encounter-type-to-class-example` | The encounter type to class concept map (see above) |

## Expected results

| Expression | Expected | In the CQL VS Code extension |
|------------|----------|------------------------------|
| `Encounter Type to Class Map` | `ConceptMap/encounter-type-to-class-example` | null (see above) |
| `Expected Class of Inpatient Encounters` | `IMP` (inpatient encounter) | null |
| `Expected Class of Emergency Department Visits` | `EMER` (emergency) | null |
| `Inpatient Encounter Has Expected Class` | true | false |
| `Emergency Department Visit Has Expected Class` | false | false |
| `RxNorm Ingredient Strengths`, `MME Conversion Factor Supplement`, `Organism Taxonomy` | The code system supplement examples | As expected |
| `Oxycodone Daily MME` | 30 (20 mg/d &times; 1.5) | As expected |
| `Methadone Daily MME` | 240 (30 mg/d &times; 8) | As expected |
| `Genus of Abiotrophia defectiva` | `115161005` (Abiotrophia) | As expected |
| `Species of Abiotrophia defectiva` | `113714003` (Abiotrophia defectiva) | As expected |
| `Species of Legionnaire's disease` | null (identified at the genus level) | As expected |
| `Abiotrophia species Is Same Organism as Abiotrophia` | true (neither has a species, and both roll up to the Abiotrophia genus) | As expected |
| `Abiotrophia defectiva Is Same Organism as Cholera` | false | As expected |
