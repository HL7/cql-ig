# ClaimCommonTests test cases

Test data for the `ClaimCommonTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). Each subfolder is one patient context (**`Patient.id` must equal the folder
name**), and the folder name is the label of the test case.

The resources are synthetic base FHIR R4 Claim and ExplanationOfBenefit resources, and the tests find
resources, and compare the results of the list functions, by resource id. Unless the case varies it, a
Claim has status `active`, use `claim` and type `professional`. Diagnosis and procedure codes are from
the synthetic `http://example.org/fhir/CodeSystem/claim-test-codes` code system.

## Cases

| # | Case (folder and patient id) | Data | Point being tested |
|---|------------------------------|------|--------------------|
| 01 | `01-Claim-Status` | `cl-01-<status>` for each Claim status | Claim status predicates and `active`; each predicate holds for exactly one status |
| 02 | `02-Claim-Use` | `cl-02-<use>` for each use | Claim use predicates and `claims` |
| 03 | `03-Claim-Type` | `cl-03-<type>` for institutional, professional, pharmacy, oral and vision; near-miss `cl-03-wrong-system` (`institutional` from the test code system) | Claim type predicates, `institutional` and `professional`, and the composition `isActive() and isClaim() and (isInstitutional() or isProfessional())` |
| 04 | `04-EOB-Status` | `eob-04-<status>` for each ExplanationOfBenefit status | ExplanationOfBenefit status predicates and `active` |
| 05 | `05-EOB-Use` | `eob-05-<use>` for each use | ExplanationOfBenefit use predicates and `claims` |
| 06 | `06-EOB-Type` | `eob-06-<type>` for each type | ExplanationOfBenefit type predicates, `institutional` and `professional` |
| 07 | `07-Diagnosis-Procedure-Type` | `cl-07` with diagnoses typed principal (1), admitting (2), discharge (3), principal and discharge (4) and untyped (5), and procedures typed primary (1), secondary (2) and untyped (3) | Diagnosis and procedure type predicates |
| 08 | `08-No-Claims` | None | The list functions return empty lists on empty retrieves |
| 09 | `09-Coverage-Status` | `cov-09-<status>` for each Coverage status | Coverage status predicates and `active` |
