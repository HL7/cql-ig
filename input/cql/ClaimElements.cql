/*
@description: Claim element expressions that simplify access to the various aspects of a FHIR Claim
resource by flattening the repeating elements into a more table-like structure. This flattening is done
first for the `item` element, and then using that as a basis, the flattening is provided for the
`diagnosis` and `procedure` elements.
@comment: Each definition considers only active claims with a use of claim (see the ClaimCommon
library), and returns a flat element carrying the claim-level context alongside the item, diagnosis, or
procedure, so that logic filters rather than traverses.

In each item-based element, `serviced` is an `Interval<DateTime>`: `Claim.item.serviced[x]` is a date or
a period, and a date becomes a day-precision interval that starts and ends on that date (using the
FHIRCommon `toInterval()` function).

Similar element expressions could be defined for the ExplanationOfBenefit resource.

This library was promoted from the ClaimElements library in the CMS FHIR Quality Measure Development
implementation guide, generalized from US Quality Core claims to all FHIR claims
(see https://jira.hl7.org/browse/FHIR-58911).
*/
library ClaimElements version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'
include ClaimCommon version '3.0.0'

context Patient

/*
@description: Claim items unfolded per encounter
@comment: Each item is paired with each of the encounters it references, so an item with no encounter is
not included. Encounter references may not be available in claim information, particularly if it is
payer-sourced; see the isRelatedTo function for relating claim information to an encounter by date.
The encounters are unfolded in a query nested in the item query: the sources of a multi-source query are
independent, so a query `from C.item I, C.item.encounter E` would pair every item with every encounter
referenced by any of the claim's items.
*/
define "Claim Encounter Item":
  flatten (
    [Claim] C
      where C.isActive()
        and C.isClaim()
      return flatten (
        (C.item) I
          return
            I.encounter E
              return {
                claim: C,
                claimId: C.id,
                sequence: I.sequence,
                careTeamSequence: I.careTeamSequence,
                diagnosisSequence: I.diagnosisSequence,
                procedureSequence: I.procedureSequence,
                category: I.category,
                productOrService: I.productOrService,
                modifier: I.modifier,
                programCode: I.programCode,
                serviced: I.serviced.toInterval(),
                location: I.location,
                bodySite: I.bodySite,
                subSite: I.subSite,
                encounter: E
              }
      )
  )

/*
@description: Claim items unfolded
*/
define "Claim Item":
  flatten (
    [Claim] C
      where C.isActive()
        and C.isClaim()
      return
        C.item I
          return {
            claim: C,
            claimId: C.id,
            sequence: I.sequence,
            careTeamSequence: I.careTeamSequence,
            diagnosisSequence: I.diagnosisSequence,
            procedureSequence: I.procedureSequence,
            category: I.category,
            productOrService: I.productOrService,
            modifier: I.modifier,
            programCode: I.programCode,
            serviced: I.serviced.toInterval(),
            location: I.location,
            bodySite: I.bodySite,
            subSite: I.subSite,
            encounter: I.encounter
          }
  )

/*
@description: Claim diagnoses unfolded
*/
define "Claim Diagnosis":
  flatten (
    [Claim] C
      where C.isActive()
        and C.isClaim()
      return
        C.diagnosis D
          return {
            claim: C,
            claimId: C.id,
            sequence: D.sequence,
            diagnosis: D.diagnosis,
            type: D.type,
            onAdmission: D.onAdmission
          }
  )

/*
@description: Claim item diagnoses unfolded
@comment: Each item is joined to the claim diagnoses its `diagnosisSequence` selects.
*/
define "Claim Item Diagnosis":
  flatten (
    "Claim Item" I
      return
        I.diagnosisSequence DS
          let claimDiagnosis: ("Claim Diagnosis" D where D.claimId = I.claimId and D.sequence = DS).single()
          return {
            claim: I.claim,
            claimId: I.claimId,
            itemSequence: I.sequence,
            category: I.category,
            productOrService: I.productOrService,
            modifier: I.modifier,
            programCode: I.programCode,
            serviced: I.serviced,
            location: I.location,
            bodySite: I.bodySite,
            subSite: I.subSite,
            encounter: I.encounter,
            diagnosisSequence: DS,
            diagnosis: claimDiagnosis.diagnosis,
            diagnosisType: claimDiagnosis.type,
            onAdmission: claimDiagnosis.onAdmission
          }
  )

/*
@description: Returns true if the given claim item diagnosis is related to the given encounter
@comment: Returns true if the claim item diagnosis references the given encounter, has a serviced
period during the encounter period, or the claim's billable period is during the encounter period.
Returns false only if all three are false. If the relationship can't be established, the result is
null: the reference test is never null, but either date test is null when its interval is missing
(no serviced element, no billable period, or an encounter with no period) or can't be compared at the
precision given (e.g. a serviced date on the day the encounter starts). As with any CQL conditional,
the unknown is propagated rather than treated as false, so `not isRelatedTo(...)` is null in that case.
*/
define fluent function isRelatedTo(
  claimItemDiagnosis Tuple{
    claim FHIR.Claim,
    claimId FHIR.id,
    itemSequence FHIR.positiveInt,
    category FHIR.CodeableConcept,
    productOrService FHIR.CodeableConcept,
    modifier List<FHIR.CodeableConcept>,
    programCode List<FHIR.CodeableConcept>,
    serviced Interval<System.DateTime>,
    location Choice<FHIR.Address, FHIR.CodeableConcept, FHIR.Reference>,
    bodySite FHIR.CodeableConcept,
    subSite List<FHIR.CodeableConcept>,
    encounter List<FHIR.Reference>,
    diagnosisSequence FHIR.positiveInt,
    diagnosis Choice<FHIR.CodeableConcept, FHIR.Reference>,
    diagnosisType List<FHIR.CodeableConcept>,
    onAdmission FHIR.CodeableConcept
  },
  encounter FHIR.Encounter
):
  claimItemDiagnosis.encounter.references(encounter)
    or claimItemDiagnosis.serviced during encounter.period
    or claimItemDiagnosis.claim.billablePeriod during encounter.period

/*
@description: Claim procedures unfolded
*/
define "Claim Procedure":
  flatten (
    [Claim] C
      where C.isActive()
        and C.isClaim()
      return
        C.procedure P
          return {
            claim: C,
            claimId: C.id,
            sequence: P.sequence,
            type: P.type,
            date: P.date,
            procedure: P.procedure
          }
  )

/*
@description: Claim item procedures unfolded
@comment: Each item is joined to the claim procedures its `procedureSequence` selects.
*/
define "Claim Item Procedure":
  flatten (
    "Claim Item" I
      return
        I.procedureSequence PS
          let claimProcedure: ("Claim Procedure" P where P.claimId = I.claimId and P.sequence = PS).single()
          return {
            claim: I.claim,
            claimId: I.claimId,
            itemSequence: I.sequence,
            category: I.category,
            productOrService: I.productOrService,
            modifier: I.modifier,
            programCode: I.programCode,
            serviced: I.serviced,
            location: I.location,
            bodySite: I.bodySite,
            subSite: I.subSite,
            encounter: I.encounter,
            procedureSequence: PS,
            procedureType: claimProcedure.type,
            procedureDate: claimProcedure.date,
            procedure: claimProcedure.procedure
          }
  )
