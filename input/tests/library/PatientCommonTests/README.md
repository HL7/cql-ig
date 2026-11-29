# PatientCommonTests test cases

Test data for the `PatientCommonTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). Each subfolder is one patient context (**`Patient.id` must equal the folder
name**), and the folder name is the label of the test case. The resources are synthetic base FHIR R4
Patient resources.

## Cases

| # | Case (folder and patient id) | Data | Point being tested |
|---|------------------------------|------|--------------------|
| 01 | `01-Birth-Date` | Birth date 2000-03-15, no birth time; an official name that ended in 2010 (Jones), a current official name (Smith), a usual name (Bob), and a nickname; no deceased element | Age functions using the birth date; `isDeceased` is false; `officialName`, `usualName`, and `name` selecting the current official name |
| 02 | `02-Birth-Time` | Birth date 2000-03-15 with a birthTime of 2000-03-15T22:30:00Z; a usual name (Alex) and a nickname; deceasedBoolean `true` | `ageInDaysAt` uses the birth time, `ageInYearsAt` does not; `name` falls back to the usual name; `isDeceased` with a boolean |
| 03 | `03-Sex-Parameter` | Two sexParameterForClinicalUse extensions: `female-typical` from 2010 to 2020, and `specified` from 2020; only an expired name; deceasedDateTime 2024-06-01 | `sexParameterForClinicalUse`, with and without an as-of date; `name` is null when no name is current; `isDeceased` with a dateTime (where `deceased is true` is false) |
