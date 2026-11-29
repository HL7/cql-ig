# MedicationCommonTests test cases

Test data for the `MedicationCommonTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). Each subfolder is one patient context (**`Patient.id` must equal the folder
name**), and the folder name is the label of the test case. Results are written to
[../../results/MedicationCommonTests.txt](../../results/MedicationCommonTests.txt).

The resources are base FHIR R4, and the tests find resources, and compare the results of the list
functions, by resource id. All medications are inline RxNorm `243670` (aspirin 81 MG Oral Tablet), and all immunizations are CVX `140`.

A missing status or intent (both required) is not tested.

## Cases

| # | Case (folder and patient id) | Data | Point being tested |
|---|------------------------------|------|--------------------|
| 01 | `01-Request-Status` | `mr-01-<status>` for each MedicationRequest status (intent order) | MedicationRequest status predicates and list functions; each predicate holds for exactly one status |
| 02 | `02-Request-Intent` | `mr-02-<intent>` for each intent (status active) | Intent predicates; `isOrderIntent` / `orderIntent` cover the five order intents only |
| 03 | `03-Request-Category` | `mr-03-inpatient`, `-outpatient`, `-community`, `-discharge`, `-community-discharge` (two categories), `-discharge-among-codings` (example code + discharge in one concept), `-uncategorized`; near-misses `-wrong-system` (`community` in `http://example.org/codes`), `-administration-category` (`community` from the admin category system) | `hasCategory` and the category predicates and list functions |
| 04 | `04-Request-Most-Recent` | `mr-04-march-1`, `mr-04-march-5` (12:00Z), `mr-04-march-5-later` (13:00Z), `mr-04-not-authored` | `mostRecent`: time of day counts, input order doesn't, a request with no authoredOn is only chosen alone |
| 05 | `05-Administration-Status` | `ma-05-<status>` for each MedicationAdministration status | Administration status predicates and `completed` |
| 06 | `06-Administration-Category` | `ma-06-inpatient`, `-outpatient`, `-community`, `-community-among-codings`, `-uncategorized`; near-misses `-wrong-system`, `-request-category` (`inpatient` from the request category system) | Administration `hasCategory` and the category predicates and list functions |
| 07 | `07-Dispense-Status` | `md-07-<status>` for each MedicationDispense status | Dispense status predicates, `completed`, and the positive-event composition |
| 08 | `08-Negation` | `mr-08-not-requested` (doNotPerform, completed), `ma-08-not-done` (status not-done), `md-08-declined` (status declined) | The functions run on resources that record a medication that was not requested, administered, or dispensed |
| 09 | `09-No-Medications` | None | The list functions return empty lists and `mostRecent` null on empty retrieves |
| 10 | `10-Immunization` | `im-10-completed` (occurrence and recorded), `im-10-subpotent` (completed, `isSubpotent` true, no recorded), `im-10-not-done`, `im-10-entered-in-error` | Immunization status predicates and `completed` (a subpotent immunization is still completed), and the Immunization `relevantPeriod` and `authorDateTime` accessors |
