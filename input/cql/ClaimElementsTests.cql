/*
@description: Tests for the ClaimElements library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The test data is in `input/tests/library/ClaimElementsTests/<patient id>/`, one folder per patient,
and each patient id is the label of the test case it represents (e.g. `01-Items`). See the README there
for what each case contains. Every expression is evaluated once per case, so case tests list the
expected result for each case they cover, and are `true` for any other case. So every test must be
`true` on every case: `false` or `null` is a failure.

Elements are identified by the code of their product or service, diagnosis, or procedure, which the
case data sets uniquely in the http://example.org/fhir/CodeSystem/claim-test-codes code system.
*/
library ClaimElementsTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'
include ClaimCommon version '3.0.0'
include ClaimElements version '3.0.0'

context Patient

/*
 * Helpers
 */

// The case is the test case label, which is the patient id (and the name of the test case folder)
define "Case": Patient.id.value

define function "Code"(concept FHIR.CodeableConcept):
  singleton from (concept.coding C return C.code.value)

define "Claim Item Codes":
  ClaimElements."Claim Item" I return all "Code"(I.productOrService)

define "Claim Encounter Item Codes":
  ClaimElements."Claim Encounter Item" I return all "Code"(I.productOrService)

// True if the values are exactly the expected values, in any order
define function "Same"(values List<String>, expected List<String>):
  Count(values) = Count(expected)
    and values includes expected

define "The Encounter": singleton from ([Encounter])

define "Item Diagnosis Codes":
  ClaimElements."Claim Item Diagnosis" D
    return all "Code"(D.diagnosis as FHIR.CodeableConcept)

// The Claim Item Diagnosis element for the given diagnosis code (the 02 case has one per claim)
define function "Item Diagnosis"(code String):
  singleton from (ClaimElements."Claim Item Diagnosis" D where "Code"(D.diagnosis as FHIR.CodeableConcept) = code)

/*
 * Claim Item and Claim Encounter Item
 */

// Only the active claim with a use of claim contributes; the draft and preauthorization claims don't
define TestClaimItem:
  case "Case"
    when '01-Items' then "Same"("Claim Item Codes", { 'service-1', 'service-2' })
    when '03-No-Claims' then not exists ClaimElements."Claim Item"
    else true
  end

define TestClaimItemCarriesClaim:
  case "Case"
    when '01-Items' then
      Count(ClaimElements."Claim Item") = 2
        and AllTrue(ClaimElements."Claim Item" I return I.claim.id.value = 'cl-01-main' and I.claimId.value = 'cl-01-main')
    else true
  end

// A serviced date becomes a day-precision interval that starts and ends on that date; a serviced
// period becomes the same interval
define TestClaimItemServiced:
  case "Case"
    when '01-Items' then
      (singleton from (ClaimElements."Claim Item" I where I.sequence = 1)).serviced
          = Interval[@2026-03-01, @2026-03-01]
        and (singleton from (ClaimElements."Claim Item" I where I.sequence = 2)).serviced
          = Interval[@2026-03-02, @2026-03-04]
    else true
  end

// An item is paired with each encounter it references; an item with no encounter is not included
define TestClaimEncounterItem:
  case "Case"
    when '01-Items' then
      "Same"("Claim Encounter Item Codes", { 'service-1' })
        and (singleton from ClaimElements."Claim Encounter Item").encounter.references("The Encounter")
    when '03-No-Claims' then not exists ClaimElements."Claim Encounter Item"
    else true
  end

/*
 * Diagnoses
 */

define TestClaimDiagnosis:
  case "Case"
    when '01-Items' then
      Count(ClaimElements."Claim Diagnosis") = 2
        and AllTrue(ClaimElements."Claim Diagnosis" D return D.claimId.value = 'cl-01-main' and D.claim.id.value = 'cl-01-main')
    when '03-No-Claims' then not exists ClaimElements."Claim Diagnosis"
    else true
  end

// Item 1 selects diagnoses 1 and 2, item 2 selects diagnosis 2
define TestClaimItemDiagnosis:
  case "Case"
    when '01-Items' then
      Count(ClaimElements."Claim Item Diagnosis") = 3
        and "Same"("Item Diagnosis Codes", { 'dx-1', 'dx-2', 'dx-2' })
        and "Same"(
          ClaimElements."Claim Item Diagnosis" D where D.itemSequence = 1 return all "Code"(D.diagnosis as FHIR.CodeableConcept),
          { 'dx-1', 'dx-2' }
        )
    when '03-No-Claims' then not exists ClaimElements."Claim Item Diagnosis"
    else true
  end

define TestClaimItemDiagnosisTypeAndOnAdmission:
  case "Case"
    when '01-Items' then
      AllTrue(
        ClaimElements."Claim Item Diagnosis" D
          where "Code"(D.diagnosis as FHIR.CodeableConcept) = 'dx-1'
          return D.diagnosisType.isPrincipalDiagnosis() and "Code"(D.onAdmission) = 'Y'
      )
        and AllTrue(
          ClaimElements."Claim Item Diagnosis" D
            where "Code"(D.diagnosis as FHIR.CodeableConcept) = 'dx-2'
            return not D.diagnosisType.isPrincipalDiagnosis() and "Code"(D.onAdmission) = 'N'
        )
    else true
  end

/*
 * Procedures
 */

define TestClaimProcedure:
  case "Case"
    when '01-Items' then
      Count(ClaimElements."Claim Procedure") = 1
        and (singleton from ClaimElements."Claim Procedure").type.isPrimaryProcedure()
        and (singleton from ClaimElements."Claim Procedure").claim.id.value = 'cl-01-main'
    when '03-No-Claims' then not exists ClaimElements."Claim Procedure"
    else true
  end

define TestClaimItemProcedure:
  case "Case"
    when '01-Items' then
      Count(ClaimElements."Claim Item Procedure") = 1
        and (singleton from ClaimElements."Claim Item Procedure").itemSequence = 1
        and "Code"((singleton from ClaimElements."Claim Item Procedure").procedure as FHIR.CodeableConcept) = 'px-1'
        and (singleton from ClaimElements."Claim Item Procedure").procedureType.isPrimaryProcedure()
    when '03-No-Claims' then not exists ClaimElements."Claim Item Procedure"
    else true
  end

/*
 * isRelatedTo
 */

define TestIsRelatedToItems:
  case "Case"
    when '01-Items' then
      AllTrue(ClaimElements."Claim Item Diagnosis" D return D.isRelatedTo("The Encounter"))
    else true
  end

define TestIsRelatedToByReference:
  case "Case"
    when '02-Related-To' then "Item Diagnosis"('dx-by-reference').isRelatedTo("The Encounter")
    else true
  end

define TestIsRelatedToByServiced:
  case "Case"
    when '02-Related-To' then "Item Diagnosis"('dx-by-serviced').isRelatedTo("The Encounter")
    else true
  end

define TestIsRelatedToByBillablePeriod:
  case "Case"
    when '02-Related-To' then "Item Diagnosis"('dx-by-billable-period').isRelatedTo("The Encounter")
    else true
  end

define TestIsRelatedToUnrelated:
  case "Case"
    when '02-Related-To' then "Item Diagnosis"('dx-unrelated').isRelatedTo("The Encounter") = false
    else true
  end

// Serviced on the day the encounter starts (a date against a time), with no reference and no billable
// period: the relationship can't be established, so the result is null
define TestIsRelatedToUndetermined:
  case "Case"
    when '02-Related-To' then
      "Item Diagnosis"('dx-undetermined') is not null
        and "Item Diagnosis"('dx-undetermined').isRelatedTo("The Encounter") is null
    else true
  end
