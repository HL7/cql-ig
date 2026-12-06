/*
@description: Tests for the ConditionCommon library
@comment: Each test expression is named with the number of the test (carried over from FHIRCommonTests, where these
tests were defined before the functions moved to ConditionCommon) and evaluates to `true` when the test passes. The
test data is in `input/tests/library/ConditionCommonTests/example/`, and is a copy of the Condition,
AllergyIntolerance, and Patient resources of the FHIRCommonTests example.
*/
library ConditionCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'
include ConditionCommon version '3.0.0'

context Patient

//* _22_ define fluent function hasCategory(condition FHIR.Condition, category Code):
define _22_TestHasCategory:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.hasCategory(ConditionCommon."problem-list-item")
  )

//* _23_ define fluent function isProblemListItem(condition FHIR.Condition):
define _23_TestIsProblemListItem:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isProblemListItem()
  )

//* _24_ define fluent function isEncounterDiagnosis(condition FHIR.Condition):
define _24_TestIsEncounterDiagnosis:
  exists (
    [Condition] C
      where C.id = 'appendicitis-example'
        and C.isEncounterDiagnosis()
  )

//* _24A_ define fluent function assertedDate(condition FHIR.Condition):
define _24A_TestAssertedDate1:
  exists (
    [Condition] C
      where C.id = 'asserted-example'
        and C.assertedDate() = @2010-03-01T09:00:00+00:00
  )

define _24A_TestAssertedDate2:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.assertedDate() is null
  )

//* _25_ define fluent function abatementInterval(condition Condition):
define _25_TestAbatementInterval:
  exists (
    [Condition] C
      where C.id = 'example'
        and end of C.abatementInterval() is null
  )

//* _26_ define fluent function prevalenceInterval(condition Condition):
define _26_TestPrevalenceInterval:
  exists (
    [Condition] C
      where C.id = 'example'
       and C.prevalenceInterval() = Interval[@2012-05-24T00:00:00+00:00, null]
  )

//* _26A_ define fluent function prevalencePeriod(condition Condition):
// Condition/example is active with no abatement, so the period is ongoing (closed, null end)
define _26A_TestPrevalencePeriod:
  exists (
    [Condition] C
      where C.id = 'example'
       and C.prevalencePeriod() = Interval[@2012-05-24T00:00:00+00:00, null]
  )

//* _26C_ define fluent function relevantDate(condition FHIR.Condition):
define _26C_TestRelevantDate1:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.relevantDate() = @2012-05-24T00:00:00+00:00
  )

define _26C_TestRelevantDate2:
  exists (
    [Condition] C
      where C.id = 'hc1'
        and C.relevantDate() = @2007-12-14T
  )

// Condition/asserted-example has no onset, so the relevant date is the asserted date (which takes precedence over the later recorded date)
define _26C_TestRelevantDate3:
  exists (
    [Condition] C
      where C.id = 'asserted-example'
        and C.relevantDate() = @2010-03-01T09:00:00+00:00
  )

//* _26D_ define fluent function relevantPeriod(condition FHIR.Condition):
define _26D_TestRelevantPeriod1:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.relevantPeriod() = Interval[@2012-05-24T00:00:00+00:00, null]
  )

define _26D_TestRelevantPeriod2:
  exists (
    [Condition] C
      where C.id = 'hc1'
        and start of C.relevantPeriod() = @2007-12-14T
        and end of C.relevantPeriod() = maximum DateTime
  )

define _26D_TestRelevantPeriod3:
  exists (
    [Condition] C
      where C.id = 'asserted-example'
        and C.relevantPeriod() = Interval[@2010-03-01T09:00:00+00:00, null]
  )

//* _27_ define fluent function isActive(condition FHIR.Condition):
define _27_TestIsActive:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isActive()
  )
    
//* _28_ define fluent function active(conditions List<FHIR.Condition>):
define _28_TestActive:
  exists (
    [Condition] C
      where C.id = 'example'
  ).active()

define function ConditionWithClinicalStatus(status String):
  FHIR.Condition {
    clinicalStatus: FHIR.CodeableConcept {
      coding: { FHIR.Coding { system: FHIR.uri { value: 'http://terminology.hl7.org/CodeSystem/condition-clinical' }, code: FHIR.code { value: status } } }
    }
  }

define "Recurrent Condition": ConditionWithClinicalStatus('recurrence')
define "Relapsed Condition": ConditionWithClinicalStatus('relapse')
define "Inactive Condition": ConditionWithClinicalStatus('inactive')
define "Condition In Remission": ConditionWithClinicalStatus('remission')
define "Resolved Condition": ConditionWithClinicalStatus('resolved')
define "Status Conditions": { "Recurrent Condition", "Relapsed Condition", "Inactive Condition", "Condition In Remission", "Resolved Condition" }

//* _28C_ define fluent function isRecurrence(condition FHIR.Condition):
define _28C_TestIsRecurrence:
  "Recurrent Condition".isRecurrence() and "Recurrent Condition".isActive() and not "Relapsed Condition".isRecurrence()

//* _28D_ define fluent function recurrence(conditions List<FHIR.Condition>):
define _28D_TestRecurrence:
  Count("Status Conditions".recurrence()) = 1

//* _28E_ define fluent function isRelapse(condition FHIR.Condition):
define _28E_TestIsRelapse:
  "Relapsed Condition".isRelapse() and "Relapsed Condition".isActive() and not "Recurrent Condition".isRelapse()

//* _28F_ define fluent function relapse(conditions List<FHIR.Condition>):
define _28F_TestRelapse:
  Count("Status Conditions".relapse()) = 1

//* _28G_ define fluent function isInactive(condition FHIR.Condition):
define _28G_TestIsInactive:
  "Inactive Condition".isInactive()
    and "Condition In Remission".isInactive()
    and "Resolved Condition".isInactive()
    and not "Recurrent Condition".isInactive()
    and not "Inactive Condition".isActive()

//* _28H_ define fluent function inactive(conditions List<FHIR.Condition>):
define _28H_TestInactive:
  Count("Status Conditions".inactive()) = 3

//* _28I_ define fluent function isRemission(condition FHIR.Condition):
define _28I_TestIsRemission:
  "Condition In Remission".isRemission() and not "Resolved Condition".isRemission()

//* _28J_ define fluent function remission(conditions List<FHIR.Condition>):
define _28J_TestRemission:
  Count("Status Conditions".remission()) = 1

//* _28K_ define fluent function isResolved(condition FHIR.Condition):
define _28K_TestIsResolved:
  "Resolved Condition".isResolved() and not "Inactive Condition".isResolved()

//* _28L_ define fluent function resolved(conditions List<FHIR.Condition>):
define _28L_TestResolved:
  Count("Status Conditions".resolved()) = 1

//* _28A_ define fluent function isVerified(condition FHIR.Condition):
define _28A_TestIsVerified:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isVerified()
  )

//* _28B_ define fluent function verified(conditions List<FHIR.Condition>):
define _28B_TestVerified:
  exists (
    [Condition] C
      where C.id = 'example'
  ).verified()

//* _29_ define fluent function isUnconfirmed(condition FHIR.Condition):
define _29_TestIsUnconfirmed:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isUnconfirmed()
  ) 

//* _30_ define fluent function unconfirmed(conditions List<FHIR.Condition>):
define _30_TestUncomfirmed:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).unconfirmed()

//* _31_ define fluent function isProvisional(condition FHIR.Condition):
define _31_TestIsProvisional:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isProvisional()
  ) 

//* _32_ define fluent function provisional(conditions List<FHIR.Condition>):
define _32_TestProvisional:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).provisional()

//* _33_ define fluent function isDifferential(condition FHIR.Condition):
define _33_TestIsDifferential:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isDifferential()
  ) 

//* _34_ define fluent function differential(conditions List<FHIR.Condition>):
define _34_TestDifferential:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).differential() 

//* _35_ define fluent function isConfirmed(condition FHIR.Condition):
define _35_TestIsConfirmed:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isConfirmed()
  ) 

//* _36_ define fluent function confirmed(conditions List<FHIR.Condition>):
define _36_TestConfirmed:
  exists (
    [Condition] C
      where C.id = 'example'
  ).confirmed() 

//* _37_ define fluent function isRefuted(condition FHIR.Condition):
define _37_TestIsRefuted:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isRefuted()
  ) 

//* _38_ define fluent function refuted(conditions List<FHIR.Condition>):
define _38_TestRefuted:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).refuted() 

//* _38A_ define fluent function abatement(allergyIntolerance FHIR.AllergyIntolerance):
define _38A_TestAbatement:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.abatement() is not null
  )

//* _38B_ define fluent function resolutionAge(allergyIntolerance FHIR.AllergyIntolerance):
define _38B_TestResolutionAge:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.resolutionAge() is not null
  )

//* _38BA_ define fluent function assertedDate(allergyIntolerance FHIR.AllergyIntolerance):
define _38BA_TestAssertedDate1:
  exists (
    [AllergyIntolerance] A
      where A.id = 'asserted-example'
        and A.assertedDate() = @2013-06-01T08:00:00+00:00
  )

define _38BA_TestAssertedDate2:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.assertedDate() is null
  )

//* _38C_ define fluent function abatementInterval(allergyIntolerance AllergyIntolerance):
define _38C_TestAbatementInterval:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.abatementInterval() is null
  )

//* _38D_ define fluent function prevalenceInterval(allergyIntolerance AllergyIntolerance):
define _38D_TestPrevalenceInterval:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.prevalenceInterval() starts before @2015
  )

//* _38E_ define fluent function prevalencePeriod(allergyIntolerance AllergyIntolerance):
// AllergyIntolerance/example is active with onset 2004 and no abatement, so the period is ongoing
define _38E_TestPrevalencePeriod:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.prevalencePeriod() starts before @2015
        and end of A.prevalencePeriod() = maximum DateTime
  )

//* _38F_ define fluent function relevantDate(allergyIntolerance FHIR.AllergyIntolerance):
// AllergyIntolerance/example has an onset, so the relevant date is the onset
define _38F_TestRelevantDate1:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.relevantDate() = @2004T
  )

// AllergyIntolerance/example-refuted has no onset or asserted date, so the relevant date is the recorded date
define _38F_TestRelevantDate2:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and A.relevantDate() = @2014-10-09T14:58:00+11:00
  )

// AllergyIntolerance/asserted-example has no onset, so the relevant date is the asserted date (which takes precedence over the later recorded date)
define _38F_TestRelevantDate3:
  exists (
    [AllergyIntolerance] A
      where A.id = 'asserted-example'
        and A.relevantDate() = @2013-06-01T08:00:00+00:00
  )

//* _38G_ define fluent function relevantPeriod(allergyIntolerance FHIR.AllergyIntolerance):
define _38G_TestRelevantPeriod1:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and start of A.relevantPeriod() = @2004T
        and end of A.relevantPeriod() = maximum DateTime
  )

// AllergyIntolerance/example-refuted is inactive with no abatement, so the ending boundary is unknown (open, null end)
define _38G_TestRelevantPeriod2:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and start of A.relevantPeriod() = @2014-10-09T14:58:00+11:00
        and A.relevantPeriod().highClosed is false
        and end of A.relevantPeriod() is null
  )

// AllergyIntolerance/asserted-example is inactive with no abatement, so the period starts at the asserted date with an unknown ending boundary
define _38G_TestRelevantPeriod3:
  exists (
    [AllergyIntolerance] A
      where A.id = 'asserted-example'
        and start of A.relevantPeriod() = @2013-06-01T08:00:00+00:00
        and A.relevantPeriod().highClosed is false
        and end of A.relevantPeriod() is null
  )

//* _39_ define fluent function isActive(allergyIntolerance FHIR.AllergyIntolerance):
define _39_TestIsActive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isActive()
  )

//* _40_ define fluent function active(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _40_TestActive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).active()

//* _41_ define fluent function isInactive(allergyIntolerance FHIR.AllergyIntolerance):
define _41_TestIsInactive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and A.isInactive()
  )

// resolved is a specialization of inactive in the allergyintolerance-clinical code system
define "Resolved Allergy":
  FHIR.AllergyIntolerance {
    clinicalStatus: FHIR.CodeableConcept {
      coding: {
        FHIR.Coding {
          system: FHIR.uri { value: 'http://terminology.hl7.org/CodeSystem/allergyintolerance-clinical' },
          code: FHIR.code { value: 'resolved' }
        }
      }
    }
  }

define _41A_TestIsInactiveResolved:
  "Resolved Allergy".isInactive()
    and "Resolved Allergy".isResolved()
    and exists ({ "Resolved Allergy" }).inactive()

//* _42_ define fluent function inactive(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _42_TestInactive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
  ).inactive()
  
//* _43_ define fluent function isResolved(allergyIntolerance FHIR.AllergyIntolerance):
define _43_TestIsResolved:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isResolved()
  )

//* _44_ define fluent function resolved(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _44_TestResolved:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).resolved()

//* _44A_ define fluent function isVerified(allergyIntolerance FHIR.AllergyIntolerance):
define _44A_TestIsVerified:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isVerified()
  )

//* _44B_ define fluent function verified(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _44B_TestVerified:
  exists (
    [AllergyIntolerance] C
      where C.id = 'example'
  ).verified()

//* _45_ define fluent function isConfirmed(allergyIntolerance FHIR.AllergyIntolerance):
define _45_TestIsConfirmed:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isConfirmed()
  )

//* _46_ define fluent function confirmed(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _46_TestConfirmed:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).confirmed()

//* _47_ define fluent function isUnconfirmed(allergyIntolerance FHIR.AllergyIntolerance):
define _47_TestIsUnconfirmed:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isUnconfirmed()
  )

//* _48_ define fluent function unconfirmed(allergyIntolerance FHIR.AllergyIntolerance):
define _48_TestUnconfirmed:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).unconfirmed()

//* _49_ define fluent function isRefuted(allergyIntolerance FHIR.AllergyIntolerance):
// Corrected when moved from FHIRCommonTests: the example-refuted allergy has a verification status of refuted
define _49_TestIsRefuted:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and A.isRefuted()
  )

//* _50_ define fluent function refuted(allergyIntolerances FHIR.AllergyIntolerance):
define _50_TestRefuted:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).refuted()

//* _72_ define fluent function mostRecent(conditions List<Condition>):
define _72_TestMostRecent:
  ([Condition]).mostRecent().id = 'example'

//* _78H_ define fluent function authorDateTime(...)
define _78H_TestAuthorDateTime:
  (singleton from ([AllergyIntolerance] A where A.id = 'example')).authorDateTime() = @2014-10-09T14:58:00+11:00
    and (singleton from ([Condition] C where C.id = 'example')).authorDateTime() = @2012-05-24T00:00:00+00:00
