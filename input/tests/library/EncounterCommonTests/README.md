# EncounterCommonTests test cases

Test data for the `EncounterCommonTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). Each subfolder is one patient context (**`Patient.id` must equal the folder
name**), and the folder name is the label of the test case. The resources are synthetic base FHIR R4
resources.

## Cases

| # | Case (folder and patient id) | Data | Point being tested |
|---|------------------------------|------|--------------------|
| 01 | `01-Hospitalization` | An emergency department visit (`ed-1`, 2024-01-10 20:00–23:00, at an `ER` location), an observation encounter starting 30 minutes later (`obs-1`), and an inpatient encounter starting 30 minutes after that (`inp-1`, 2024-01-11 10:30 to 2024-01-15 09:00) with a reason reference, admission, billing (rank 1 and 2), and procedure diagnoses, and ward and `ICU` locations; an outpatient visit (`amb-1`); and an emergency department visit (`ed-2`) followed 90 minutes later by an outpatient visit (`amb-2`); Conditions (one referencing `inp-1` through `Condition.encounter`), Procedures, and Locations | `relevantPeriod`, `lengthOfStay`, and `lengthInDays`; `isReasonForVisit`, `isDiagnosisFor`, `diagnoses`, `principalDiagnosis`, and `principalProcedure`; `locationsOfType`; `hospitalizationPeriods`, `hospitalization`, `hospitalizationEncounters`, and `hospitalizationLengthOfStay`, grouping encounters no more than 1 hour apart; `hospitalDays`, `hospitalDay`, and `hospitalDayNumber` of the hospitalization |
| 02 | `02-In-Progress` | An in-progress inpatient encounter (`inp-2`) with no period end | A period with no end is ongoing (it ends at the maximum DateTime), so the length of stay is very large |

The other hospital day tests (`hospitalDays`, `hospitalDay`, and `hospitalDayNumber`, including day numbers before
the start of a hospitalization, timezone offsets, and precision) use interval literals, so they don't depend on the
case.
