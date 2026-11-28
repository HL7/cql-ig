# ClaimElementsTests test cases

Test data for the `ClaimElementsTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). Each subfolder is one patient context (**`Patient.id` must equal the folder
name**), and the folder name is the label of the test case.

The resources are synthetic base FHIR R4 resources. Product or service, diagnosis, procedure and
present-on-admission codes are from synthetic `http://example.org` code systems, and the tests
identify elements by those codes.

## Cases

| # | Case (folder and patient id) | Data | Point being tested |
|---|------------------------------|------|--------------------|
| 01 | `01-Items` | Encounter `enc-01` (2026-03-01T08:00Z to 2026-03-05T17:00Z). Claim `cl-01-main` (active, use claim, institutional, billable period 2026-03-01 to 2026-03-05) with diagnoses `dx-1` (principal, on admission `Y`) and `dx-2` (on admission `N`), procedure `px-1` (primary), item 1 (`service-1`, serviced date 2026-03-01, references `enc-01`, diagnoses 1 and 2, procedure 1) and item 2 (`service-2`, serviced period 2026-03-02 to 2026-03-04, no encounter, diagnosis 2). Claims `cl-01-draft` (status draft) and `cl-01-preauthorization` (use preauthorization), each with an item and a diagnosis | Only active claims with a use of claim contribute; `serviced` becomes a day-precision interval for a date and the same interval for a period; `Claim Encounter Item` leaves out an item with no encounter; items join to the diagnoses and procedures their sequences select, with type and on-admission indicator; `isRelatedTo` holds for every item diagnosis |
| 02 | `02-Related-To` | Encounter `enc-02` (2026-04-10T08:00Z to 2026-04-15T17:00Z), and one claim per way of relating a diagnosis to it: `cl-02-by-reference` (item references `enc-02`), `cl-02-by-serviced` (serviced 2026-04-12), `cl-02-by-billable-period` (billable period 2026-04-11 to 2026-04-13, no serviced date), `cl-02-unrelated` (dates in May, references another encounter) and `cl-02-undetermined` (serviced 2026-04-10, the day the encounter starts, with no reference and no billable period) | `isRelatedTo` is true by each method, false when all three are false, and null when the relationship can't be established |
| 03 | `03-No-Claims` | None | Every element is empty |
