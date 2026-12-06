/*
@description: Common terminologies and functions used in FHIR-based CQL artifacts to access information about conditions
and allergies and intolerances
@comment: Functions for accessing information about the Condition and AllergyIntolerance resources, aligned with the
[Condition and Allergy Patterns](https://hl7.org/fhir/uv/cql/patterns-condition.html) topic of this implementation
guide. These functions and code declarations were defined in FHIRCommon in previous versions of this implementation
guide (see https://jira.hl7.org/browse/FHIR-60026).
*/
library ConditionCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'

codesystem "ConditionClinicalStatusCodes": 'http://terminology.hl7.org/CodeSystem/condition-clinical'
codesystem "ConditionVerificationStatusCodes": 'http://terminology.hl7.org/CodeSystem/condition-ver-status'
codesystem "AllergyIntoleranceClinicalStatusCodes": 'http://terminology.hl7.org/CodeSystem/allergyintolerance-clinical'
codesystem "AllergyIntoleranceVerificationStatusCodes": 'http://terminology.hl7.org/CodeSystem/allergyintolerance-verification'
codesystem "ConditionCategoryCodes": 'http://terminology.hl7.org/CodeSystem/condition-category'

// Condition Clinical Status Codes - Consider value sets for these
code "condition-active": 'active' from "ConditionClinicalStatusCodes"
code "condition-recurrence": 'recurrence' from "ConditionClinicalStatusCodes"
code "condition-relapse": 'relapse' from "ConditionClinicalStatusCodes"
code "condition-inactive": 'inactive' from "ConditionClinicalStatusCodes"
code "condition-remission": 'remission' from "ConditionClinicalStatusCodes"
code "condition-resolved": 'resolved' from "ConditionClinicalStatusCodes"

// Condition Verification Status Codes - Consider value sets for these
code "condition-unconfirmed": 'unconfirmed' from "ConditionVerificationStatusCodes"
code "condition-provisional": 'provisional' from "ConditionVerificationStatusCodes"
code "condition-differential": 'differential' from "ConditionVerificationStatusCodes"
code "condition-confirmed": 'confirmed' from "ConditionVerificationStatusCodes"
code "condition-refuted": 'refuted' from "ConditionVerificationStatusCodes"
code "condition-entered-in-error": 'entered-in-error' from "ConditionVerificationStatusCodes"

// Allergy/Intolerance Clinical Status Codes - Consider value sets for these
code "allergy-active": 'active' from "AllergyIntoleranceClinicalStatusCodes"
code "allergy-inactive": 'inactive' from "AllergyIntoleranceClinicalStatusCodes"
code "allergy-resolved": 'resolved' from "AllergyIntoleranceClinicalStatusCodes"

// Allergy/Intolerance Verification Status Codes - Consider value sets for these
code "allergy-unconfirmed": 'unconfirmed' from "AllergyIntoleranceVerificationStatusCodes"
code "allergy-confirmed": 'confirmed' from "AllergyIntoleranceVerificationStatusCodes"
code "allergy-refuted": 'refuted' from "AllergyIntoleranceVerificationStatusCodes"

// Condition Category Codes
code "problem-list-item": 'problem-list-item' from "ConditionCategoryCodes" display 'Problem List Item'
code "encounter-diagnosis": 'encounter-diagnosis' from "ConditionCategoryCodes" display 'Encounter Diagnosis'

context Patient

/*
 * Condition
 */

/*
@description: Returns true if the given condition has the given category
*/
define fluent function hasCategory(condition FHIR.Condition, category Code):
  exists (condition.category C
    where C ~ category
  )

/*
@description: Returns true if the given condition is a problem list item
*/
define fluent function isProblemListItem(condition FHIR.Condition):
  exists (condition.category C
    where C ~ "problem-list-item"
  )

/*
@description: Returns true if the given condition is an encounter diagnosis
*/
define fluent function isEncounterDiagnosis(condition FHIR.Condition):
  exists (condition.category C
    where C ~ "encounter-diagnosis"
  )

/*
@description: Returns the assertedDate for a given condition, i.e. the date on which the existence of the condition was first asserted or acknowledged 
*/
define fluent function assertedDate(condition FHIR.Condition):
  condition.ext('http://hl7.org/fhir/StructureDefinition/condition-assertedDate').value as FHIR.dateTime

/*
@description: Returns an interval representing the normalized Abatement of a given Condition resource.
@comment: If the abatement element of the Condition is a dateTime, the result is an interval beginning and ending on that DateTime.
If the abatement is a Period, the result is the Period converted to an Interval of DateTime.
If the abatement is an Age, the age is expected to be a calendar duration and is interpreted as the age of the patient. The
result is the interval during which the patient was that age.
If the abatement is a Range, the quantities are expected to be calendar durations and are interpreted as an age range during
which the abatement occurred. The result is the interval during which the patient was the ages in the range.

NOTE: Due to the complexity of determining an interval from a String, this function will throw
a run-time exception if used with a Condition instance that has a String as the abatement value.
*/
define fluent function abatementInterval(condition Condition):
  if condition.abatement is FHIR.dateTime then
    Interval[FHIRHelpers.ToDateTime(condition.abatement as FHIR.dateTime), FHIRHelpers.ToDateTime(condition.abatement as FHIR.dateTime)]
  else if condition.abatement is FHIR.Period then
    FHIRHelpers.ToInterval(condition.abatement as FHIR.Period)
  else if condition.abatement is FHIR.string then
    Message(null as Interval<DateTime>, true, 'NOT_IMPLEMENTED', 'Error', 'Calculation of an interval from a String value is not supported')
  else if condition.abatement is FHIR.Age then
    Patient.whenAged(FHIRHelpers.ToQuantity(condition.abatement as FHIR.Age))
  else if condition.abatement is FHIR.Range then
    Patient.whenAged(FHIRHelpers.ToInterval(condition.abatement as FHIR.Range))
  else
    null

/*
@description: Returns an interval representing the normalized prevalence period of a given Condition resource.
@comment: Uses the toInterval and abatementInterval functions to determine the widest potential interval from
onset to abatement as specified in the given Condition.
@deprecated: Use the prevalencePeriod function instead
*/
define fluent function prevalenceInterval(condition FHIR.Condition):
  FHIRCommon.Period(
    start of condition.onset.toInterval(),
    end of condition.abatementInterval(),
    condition.isActive()
  )

/*
@description: Returns the normalized prevalence period of a given Condition resource.
@comment: Uses the toInterval and abatementInterval functions to determine the widest potential interval from
onset to abatement as specified in the given Condition, and taking into account the status of the condition
to determine whether the period is "active" (i.e. ongoing).
*/
define fluent function prevalencePeriod(condition FHIR.Condition):
  FHIRCommon.Period(
    start of condition.onset.toInterval(),
    end of condition.abatementInterval(),
    condition.isActive()
  )

/*
@description: Returns the relevant date for a condition, either the onset, asserted date, or recorded date, whichever is available
@comment: This function returns the _diagnosis date_ for a given condition, which is determined by the first available date of:

* earliest onset date
* asserted date
* recorded date
*/
define fluent function relevantDate(condition FHIR.Condition):
  Coalesce(
    start of condition.onset.toInterval(),
    condition.assertedDate(),
    condition.recordedDate
  )

/*
@description: Returns the relevant period for a condition, from diagnosis date through abatement
@comment: This function returns a date time interval from the condition diagnosis date (as determined
using the `relevantDate()` function) through the end of the condition abatement interval (as 
determined using the `abatementInterval()` function). The resulting interval will have an open
ending boundary only if the condition is not active (as determined by the `isActive()` function)
and the abatement end date is null.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(condition FHIR.Condition):
  FHIRCommon.Period(
    condition.relevantDate(),
    end of condition.abatementInterval(),
    condition.isActive()
  )

/*
@description: Returns when the given condition was authored, i.e. the `recordedDate` element
@comment: Returns the `recordedDate` element of the condition as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(condition FHIR.Condition):
  condition.recordedDate.value

/*
@description: Returns true if the given condition has a clinical status of active, recurrence, or relapse
*/
define fluent function isActive(condition FHIR.Condition):
  condition.clinicalStatus ~ "condition-active"
    or condition.clinicalStatus ~ "condition-recurrence"
    or condition.clinicalStatus ~ "condition-relapse"

/*
@description: Returns conditions in the given list that have a clinical status of active, recurrence, or relapse
*/
define fluent function active(conditions List<FHIR.Condition>):
  conditions C
    where C.isActive()

/*
@description: Returns true if the given condition has a clinical status of recurrence
*/
define fluent function isRecurrence(condition FHIR.Condition):
  condition.clinicalStatus ~ "condition-recurrence"

/*
@description: Returns conditions in the given list that have a clinical status of recurrence
*/
define fluent function recurrence(conditions List<FHIR.Condition>):
  conditions C
    where C.isRecurrence()

/*
@description: Returns true if the given condition has a clinical status of relapse
*/
define fluent function isRelapse(condition FHIR.Condition):
  condition.clinicalStatus ~ "condition-relapse"

/*
@description: Returns conditions in the given list that have a clinical status of relapse
*/
define fluent function relapse(conditions List<FHIR.Condition>):
  conditions C
    where C.isRelapse()

/*
@description: Returns true if the given condition has a clinical status of inactive, remission, or resolved
@comment: The remission and resolved clinical statuses are specializations of inactive in the condition-clinical
code system, so a condition in remission or resolved is also inactive.
*/
define fluent function isInactive(condition FHIR.Condition):
  condition.clinicalStatus ~ "condition-inactive"
    or condition.clinicalStatus ~ "condition-remission"
    or condition.clinicalStatus ~ "condition-resolved"

/*
@description: Returns conditions in the given list that have a clinical status of inactive, remission, or resolved
*/
define fluent function inactive(conditions List<FHIR.Condition>):
  conditions C
    where C.isInactive()

/*
@description: Returns true if the given condition has a clinical status of remission
*/
define fluent function isRemission(condition FHIR.Condition):
  condition.clinicalStatus ~ "condition-remission"

/*
@description: Returns conditions in the given list that have a clinical status of remission
*/
define fluent function remission(conditions List<FHIR.Condition>):
  conditions C
    where C.isRemission()

/*
@description: Returns true if the given condition has a clinical status of resolved
*/
define fluent function isResolved(condition FHIR.Condition):
  condition.clinicalStatus ~ "condition-resolved"

/*
@description: Returns conditions in the given list that have a clinical status of resolved
*/
define fluent function resolved(conditions List<FHIR.Condition>):
  conditions C
    where C.isResolved()

/*
@description: Returns true if the given condition either has no verification status or has a verification status of confirmed, unconfirmed, provisional, or differential
*/
define fluent function isVerified(condition FHIR.Condition):
  condition.verificationStatus is not null implies
    (condition.verificationStatus ~ "condition-confirmed"
      or condition.verificationStatus ~ "condition-unconfirmed"
      or condition.verificationStatus ~ "condition-provisional"
      or condition.verificationStatus ~ "condition-differential"
    )

/*
@description: Returns conditions in the given list that either have no verification status or have a verification status of confirmed, unconfirmed, provisional, or differential
*/
define fluent function verified(conditions List<FHIR.Condition>):
  conditions C
    where C.isVerified()

/*
@description: Returns true if the given condition has a verification status of unconfirmed
*/
define fluent function isUnconfirmed(condition FHIR.Condition):
  condition.verificationStatus ~ "condition-unconfirmed"

/*
@description: Returns conditions in the given list that have a verification status of unconfirmed
*/
define fluent function unconfirmed(conditions List<FHIR.Condition>):
  conditions C
    where C.isUnconfirmed()

/*
@description: Returns true if the given condition has a verification status of provisional
*/
define fluent function isProvisional(condition FHIR.Condition):
  condition.verificationStatus ~ "condition-provisional"

/*
@description: Returns conditions in the given list that have a verification status of provisional
*/
define fluent function provisional(conditions List<FHIR.Condition>):
  conditions C
    where C.isProvisional()

/*
@description: Returns true if the given condition has a verification status of differential
*/
define fluent function isDifferential(condition FHIR.Condition):
  condition.verificationStatus ~ "condition-differential"

/*
@description: Returns conditions in the given list that have a verification status of differential
*/
define fluent function differential(conditions List<FHIR.Condition>):
  conditions C
    where C.isDifferential()

/*
@description: Returns true if the given condition has a verification status of confirmed
*/
define fluent function isConfirmed(condition FHIR.Condition):
  condition.verificationStatus ~ "condition-confirmed"

/*
@description: Returns conditions in the given list that have a verification status of confirmed
*/
define fluent function confirmed(conditions List<FHIR.Condition>):
  conditions C
    where C.isConfirmed()

/*
@description: Returns true if the given condition has a verification status of refuted
*/
define fluent function isRefuted(condition FHIR.Condition):
  condition.verificationStatus ~ "condition-refuted"

/*
@description: Returns conditions in the given list that have a verification status of refuted
*/
define fluent function refuted(conditions List<FHIR.Condition>):
  conditions C
    where C.isRefuted()

/*
@description: Returns the most recent Condition by recordedDate
*/
define fluent function mostRecent(conditions List<Condition>):
  Last(
    conditions C
      sort by recordedDate.value
  )

/*
 * AllergyIntolerance
 */

/*
@description: Returns the abatement of the given AllergyIntolerance, if present
*/
define fluent function abatement(allergyIntolerance AllergyIntolerance):
  allergyIntolerance.ext('http://hl7.org/fhir/StructureDefinition/allergyintolerance-abatement').value
    as Choice<dateTime, Age, Period, Range, string>

/*
@description: Returns the resolutionAge of the given AllergyIntolerance, if present
*/
define fluent function resolutionAge(allergyIntolerance AllergyIntolerance):
  allergyIntolerance.ext('http://hl7.org/fhir/StructureDefinition/allergyintolerance-resolutionAge').value
    as Age

/*
@description: Returns the assertedDate for a given allergy/intolerance, i.e. the date on which the existence of the allergy/intolerance was first asserted or acknowledged 
*/
define fluent function assertedDate(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.ext('http://hl7.org/fhir/StructureDefinition/condition-assertedDate').value as FHIR.dateTime

/*
@description: Returns an interval representing the normalized abatement of a given AllergyIntolerance resource.
@comment: This function uses the abatement extension, if present, otherwise the resolutionAge.
If the abatement of the AllergyIntolerance is a DateTime, the result is an interval beginning and ending on that DateTime.
If the abatement is a Period, the result is the Period converted to an Interval of DateTime.
If the abatement is an Age, the result is the interval during which the patient was the abatement age.
If the abatement is a Range, the quantities are expected to be calendar-durations and are interpreted as an age range during
which the abatement occurred. The result is the interval during which the patient was the ages in the abatement range.
If the resolutionAge is present, the result is the interval during which the patient was the resolution age.

NOTE: Due to the complexity of determining an interval from a String, this function will throw
a run-time exception if used with an AllergyIntolerance instance that has a String as the abatement value.
*/
define fluent function abatementInterval(allergyIntolerance AllergyIntolerance):
  allergyIntolerance A
    let 
      AbatementValue: A.abatement(),
      ResolutionAgeValue: A.resolutionAge()
    return
      if AbatementValue is FHIR.dateTime then
        Interval[FHIRHelpers.ToDateTime(AbatementValue as FHIR.dateTime), FHIRHelpers.ToDateTime(AbatementValue as FHIR.dateTime)]
      else if AbatementValue is FHIR.Period then
        FHIRHelpers.ToInterval(AbatementValue as FHIR.Period)
      else if AbatementValue is FHIR.string then
        Message(null as Interval<DateTime>, true, 'NOT_IMPLEMENTED', 'Error', 'Calculation of an interval from a String value is not supported')
      else if AbatementValue is FHIR.Age then
        Patient.whenAged(FHIRHelpers.ToQuantity(AbatementValue as FHIR.Age))
      else if AbatementValue is FHIR.Range then
        Patient.whenAged(FHIRHelpers.ToInterval(AbatementValue as FHIR.Range))
      else if ResolutionAgeValue is not null then
        Patient.whenAged(FHIRHelpers.ToQuantity(ResolutionAgeValue))
      else 
        null

/*
@description: Returns an interval representing the normalized prevalence period of a given AllergyIntolerance resource.
@comment: Uses the toInterval and abatementInterval functions to determine the widest potential interval from
onset to abatement as specified in the given AllergyIntolerance.
@deprecated: Use the prevalencePeriod function instead
*/
define fluent function prevalenceInterval(allergyIntolerance FHIR.AllergyIntolerance):
  FHIRCommon.Period(
    start of allergyIntolerance.onset.toInterval(),
    end of allergyIntolerance.abatementInterval(),
    allergyIntolerance.isActive()
  )

/*
@description: Returns the normalized prevalence period of a given AllergyIntolerance resource.
@comment: Uses the toInterval and abatementInterval functions to determine the widest potential interval from
onset to abatement as specified in the given AllergyIntolerance, and taking into account the status of the allergy/
intolerance to determine whether the period is "active" (i.e. ongoing).
*/
define fluent function prevalencePeriod(allergyIntolerance FHIR.AllergyIntolerance):
  FHIRCommon.Period(
    start of allergyIntolerance.onset.toInterval(),
    end of allergyIntolerance.abatementInterval(),
    allergyIntolerance.isActive()
  )

/*
@description: Returns the relevant date for an allergy/intolerance, either the onset, asserted date, or recorded date, whichever is available
@comment: This function returns the _relevant date_ for a given allergy/intolerance, which is determined by the first available date of:

* earliest onset date
* asserted date
* recorded date
*/
define fluent function relevantDate(allergyIntolerance FHIR.AllergyIntolerance):
  Coalesce(
    start of allergyIntolerance.onset.toInterval(),
    allergyIntolerance.assertedDate(),
    allergyIntolerance.recordedDate
  )

/*
@description: Returns the relevant period for an allergy/intolerance, from relevant date through abatement
@comment: This function returns a date time interval from the allergy/intolerance relevant date (as determined
using the `relevantDate()` function) through the end of the allergy/intolerance abatement interval (as 
determined using the `abatementInterval()` function). The resulting interval will have an open
ending boundary only if the allergy/intolerance is not active (as determined by the `isActive()` function)
and the abatement end date is null.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(allergyIntolerance FHIR.AllergyIntolerance):
  FHIRCommon.Period(
    allergyIntolerance.relevantDate(),
    end of allergyIntolerance.abatementInterval(),
    allergyIntolerance.isActive()
  )

/*
@description: Returns when the given allergy/intolerance was authored, i.e. the `recordedDate` element
@comment: Returns the `recordedDate` element of the allergy/intolerance as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.recordedDate.value

/*
@description: Returns true if the given allergy has a clinical status of active
*/
define fluent function isActive(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.clinicalStatus ~ "allergy-active"

/*
@description: Returns allergies in the given list that have a clinical status of active
*/
define fluent function active(allergyIntolerances List<FHIR.AllergyIntolerance>):
  allergyIntolerances A
    where A.isActive()

/*
@description: Returns true if the given allergy/intolerance has a clinical status of inactive or resolved
@comment: The resolved clinical status is a specialization of inactive in the allergyintolerance-clinical code system,
so a resolved allergy/intolerance is also inactive.
*/
define fluent function isInactive(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.clinicalStatus ~ "allergy-inactive"
    or allergyIntolerance.clinicalStatus ~ "allergy-resolved"

/*
@description: Returns allergies in the given list that have a clinical status of inactive or resolved
*/
define fluent function inactive(allergyIntolerances List<FHIR.AllergyIntolerance>):
  allergyIntolerances A
    where A.isInactive()

/*
@description: Returns true if the given allergy/intolerance has a clinical status of resolved
*/
define fluent function isResolved(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.clinicalStatus ~ "allergy-resolved"

/*
@description: Returns allergies in the given list that have a clinical status of resolved
*/
define fluent function resolved(allergyIntolerances List<FHIR.AllergyIntolerance>):
  allergyIntolerances A
    where A.isResolved()

/*
@description: Returns true if the given allergy/intolerance either has no verification status or has a verification status of confirmed or unconfirmed
*/
define fluent function isVerified(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.verificationStatus is not null implies
    (allergyIntolerance.verificationStatus ~ "allergy-confirmed"
      or allergyIntolerance.verificationStatus ~ "allergy-unconfirmed"
    )

/*
@description: Returns allergies/intolerances in the given list that either have no verification status or have a verification status of confirmed or unconfirmed
*/
define fluent function verified(allergyIntolerances List<FHIR.AllergyIntolerance>):
  allergyIntolerances A
    where A.isVerified()

/*
@description: Returns true if the given allergy/intolerance has a verification status of confirmed
*/
define fluent function isConfirmed(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.verificationStatus ~ "allergy-confirmed"

/*
@description: Returns allergies/intolerances in the given list that have a verification status of confirmed
*/
define fluent function confirmed(allergyIntolerances List<FHIR.AllergyIntolerance>):
  allergyIntolerances A
    where A.isConfirmed()

/*
@description: Returns true if the given allergy/intolerance has a verification status of unconfirmed
*/
define fluent function isUnconfirmed(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.verificationStatus ~ "allergy-unconfirmed"

/*
@description: Returns allergies/intolerances in the given list that have a verification status of unconfirmed
*/
define fluent function unconfirmed(allergyIntolerances List<FHIR.AllergyIntolerance>):
  allergyIntolerances A
    where A.isUnconfirmed()

/*
@description: Returns true if the given allergy/intolerance has a verification status of refuted
*/
define fluent function isRefuted(allergyIntolerance FHIR.AllergyIntolerance):
  allergyIntolerance.verificationStatus ~ "allergy-refuted"

/*
@description: Returns allergies/intolerances in the given list that have a verification status of refuted
*/
define fluent function refuted(allergyIntolerances List<FHIR.AllergyIntolerance>):
  allergyIntolerances A
    where A.isRefuted()
