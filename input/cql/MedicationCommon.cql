/*
@description: Status, intent, category, selection, and temporal accessor functions for the FHIR medication
and immunization resources.

@comment: This library is the home for medication-specific functions, alongside FHIRCommon and the other
area libraries (such as ObservationCommon and ConditionCommon, which define the equivalent functions for
observations and conditions). It defines status functions for MedicationRequest, MedicationAdministration,
MedicationDispense, and Immunization, so that medication logic does not need to repeat inline status tests
such as `status in { 'active', 'completed' }`, which are both verbose and easy to get wrong.

The functions follow the item-level and list-level conventions of this implementation guide (see
https://hl7.org/fhir/uv/cql/conventions.html#item-level-and-list-level-functions): an `is` prefixed predicate
that operates on a single resource and, for the commonly filtered values, an unprefixed function of the same
meaning that filters a list.

The MedicationRequest category functions (hasCategory, isCommunity, and isDischarge), their code
declarations, and the MedicationRequest overload of mostRecent were previously defined in FHIRCommon, and
are now defined only in this library, with the same signatures and meaning
(see https://jira.hl7.org/browse/FHIR-58912).
The MedicationRequest authorDateTime function and the Immunization relevantPeriod and authorDateTime
functions were also previously defined in FHIRCommon (see https://jira.hl7.org/browse/FHIR-60026).

Aggregate helpers are deliberately not defined here. Two combinations recur in quality measure
logic - `{ 'active', 'completed' }` for a MedicationRequest that is in force or was filled, and
`{ 'in-progress', 'completed', 'on-hold' }` for any positive dispensing event - but naming them
requires agreement on what they mean, so callers compose the individual predicates, as in
`MR.isActive() or MR.isCompleted()`.
*/
library MedicationCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'

// Note that the medication status code systems do not share a base: MedicationRequest status and
// intent are defined in the FHIR code system space, while the MedicationAdministration and
// MedicationDispense status code systems are defined in the terminology space.
codesystem "MedicationRequestStatusCodes": 'http://hl7.org/fhir/CodeSystem/medicationrequest-status'
codesystem "MedicationRequestIntentCodes": 'http://hl7.org/fhir/CodeSystem/medicationrequest-intent'
codesystem "MedicationRequestCategoryCodes": 'http://terminology.hl7.org/CodeSystem/medicationrequest-category'
codesystem "MedicationAdministrationStatusCodes": 'http://terminology.hl7.org/CodeSystem/medication-admin-status'
codesystem "MedicationAdministrationCategoryCodes": 'http://terminology.hl7.org/CodeSystem/medication-admin-category'
codesystem "MedicationDispenseStatusCodes": 'http://terminology.hl7.org/CodeSystem/medicationdispense-status'
// The Immunization status value set draws its codes from the event status code system
codesystem "ImmunizationStatusCodes": 'http://hl7.org/fhir/event-status'

// MedicationRequest status codes
code "medicationrequest-active": 'active' from "MedicationRequestStatusCodes" display 'Active'
code "medicationrequest-on-hold": 'on-hold' from "MedicationRequestStatusCodes" display 'On Hold'
code "medicationrequest-cancelled": 'cancelled' from "MedicationRequestStatusCodes" display 'Cancelled'
code "medicationrequest-completed": 'completed' from "MedicationRequestStatusCodes" display 'Completed'
code "medicationrequest-entered-in-error": 'entered-in-error' from "MedicationRequestStatusCodes" display 'Entered in Error'
code "medicationrequest-stopped": 'stopped' from "MedicationRequestStatusCodes" display 'Stopped'
code "medicationrequest-draft": 'draft' from "MedicationRequestStatusCodes" display 'Draft'
code "medicationrequest-unknown": 'unknown' from "MedicationRequestStatusCodes" display 'Unknown'

// MedicationRequest intent codes
code "medicationrequest-proposal": 'proposal' from "MedicationRequestIntentCodes" display 'Proposal'
code "medicationrequest-plan": 'plan' from "MedicationRequestIntentCodes" display 'Plan'
code "medicationrequest-order": 'order' from "MedicationRequestIntentCodes" display 'Order'
code "medicationrequest-original-order": 'original-order' from "MedicationRequestIntentCodes" display 'Original Order'
code "medicationrequest-reflex-order": 'reflex-order' from "MedicationRequestIntentCodes" display 'Reflex Order'
code "medicationrequest-filler-order": 'filler-order' from "MedicationRequestIntentCodes" display 'Filler Order'
code "medicationrequest-instance-order": 'instance-order' from "MedicationRequestIntentCodes" display 'Instance Order'
code "medicationrequest-option": 'option' from "MedicationRequestIntentCodes" display 'Option'

// MedicationRequest Category Codes
code "medicationrequest-inpatient": 'inpatient' from "MedicationRequestCategoryCodes" display 'Inpatient'
code "medicationrequest-outpatient": 'outpatient' from "MedicationRequestCategoryCodes" display 'Outpatient'
code "medicationrequest-community": 'community' from "MedicationRequestCategoryCodes" display 'Community'
code "medicationrequest-discharge": 'discharge' from "MedicationRequestCategoryCodes" display 'Discharge'

// MedicationAdministration status codes
code "medicationadministration-in-progress": 'in-progress' from "MedicationAdministrationStatusCodes" display 'In Progress'
code "medicationadministration-not-done": 'not-done' from "MedicationAdministrationStatusCodes" display 'Not Done'
code "medicationadministration-on-hold": 'on-hold' from "MedicationAdministrationStatusCodes" display 'On Hold'
code "medicationadministration-completed": 'completed' from "MedicationAdministrationStatusCodes" display 'Completed'
code "medicationadministration-entered-in-error": 'entered-in-error' from "MedicationAdministrationStatusCodes" display 'Entered in Error'
code "medicationadministration-stopped": 'stopped' from "MedicationAdministrationStatusCodes" display 'Stopped'
code "medicationadministration-unknown": 'unknown' from "MedicationAdministrationStatusCodes" display 'Unknown'

// MedicationAdministration Category Codes
code "medicationadministration-inpatient": 'inpatient' from "MedicationAdministrationCategoryCodes" display 'Inpatient'
code "medicationadministration-outpatient": 'outpatient' from "MedicationAdministrationCategoryCodes" display 'Outpatient'
code "medicationadministration-community": 'community' from "MedicationAdministrationCategoryCodes" display 'Community'

// MedicationDispense status codes
code "medicationdispense-preparation": 'preparation' from "MedicationDispenseStatusCodes" display 'Preparation'
code "medicationdispense-in-progress": 'in-progress' from "MedicationDispenseStatusCodes" display 'In Progress'
code "medicationdispense-cancelled": 'cancelled' from "MedicationDispenseStatusCodes" display 'Cancelled'
code "medicationdispense-on-hold": 'on-hold' from "MedicationDispenseStatusCodes" display 'On Hold'
code "medicationdispense-completed": 'completed' from "MedicationDispenseStatusCodes" display 'Completed'
code "medicationdispense-entered-in-error": 'entered-in-error' from "MedicationDispenseStatusCodes" display 'Entered in Error'
code "medicationdispense-stopped": 'stopped' from "MedicationDispenseStatusCodes" display 'Stopped'
code "medicationdispense-declined": 'declined' from "MedicationDispenseStatusCodes" display 'Declined'
code "medicationdispense-unknown": 'unknown' from "MedicationDispenseStatusCodes" display 'Unknown'

// Immunization status codes
code "immunization-completed": 'completed' from "ImmunizationStatusCodes" display 'Completed'
code "immunization-entered-in-error": 'entered-in-error' from "ImmunizationStatusCodes" display 'Entered in Error'
code "immunization-not-done": 'not-done' from "ImmunizationStatusCodes" display 'Not Done'

context Patient

/*
 * MedicationRequest status
 */

/*
@description: Returns true if the given medication request has a status of active
*/
define fluent function isActive(medicationRequest FHIR.MedicationRequest):
  medicationRequest.status ~ "medicationrequest-active".code

/*
@description: Returns the medication requests in the given list that have a status of active
*/
define fluent function active(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isActive()

/*
@description: Returns true if the given medication request has a status of on-hold
*/
define fluent function isOnHold(medicationRequest FHIR.MedicationRequest):
  medicationRequest.status ~ "medicationrequest-on-hold".code

/*
@description: Returns the medication requests in the given list that have a status of on-hold
*/
define fluent function onHold(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isOnHold()

/*
@description: Returns true if the given medication request has a status of completed
*/
define fluent function isCompleted(medicationRequest FHIR.MedicationRequest):
  medicationRequest.status ~ "medicationrequest-completed".code

/*
@description: Returns the medication requests in the given list that have a status of completed
*/
define fluent function completed(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isCompleted()

/*
@description: Returns true if the given medication request has a status of cancelled
*/
define fluent function isCancelled(medicationRequest FHIR.MedicationRequest):
  medicationRequest.status ~ "medicationrequest-cancelled".code

/*
@description: Returns true if the given medication request has a status of stopped
*/
define fluent function isStopped(medicationRequest FHIR.MedicationRequest):
  medicationRequest.status ~ "medicationrequest-stopped".code

/*
@description: Returns true if the given medication request has a status of draft
*/
define fluent function isDraft(medicationRequest FHIR.MedicationRequest):
  medicationRequest.status ~ "medicationrequest-draft".code

/*
@description: Returns true if the given medication request has a status of entered-in-error
@comment: A medication request with this status is an erroneous record and should be excluded from
consideration, regardless of measure intent.
*/
define fluent function isEnteredInError(medicationRequest FHIR.MedicationRequest):
  medicationRequest.status ~ "medicationrequest-entered-in-error".code

/*
 * MedicationRequest intent
 */

/*
@description: Returns true if the given medication request has an intent of order
@comment: Note that this tests only the order intent. Use isOrderIntent to test for any of the
order intents.
*/
define fluent function isOrder(medicationRequest FHIR.MedicationRequest):
  medicationRequest.intent ~ "medicationrequest-order".code

/*
@description: Returns true if the given medication request has an intent of plan
*/
define fluent function isPlan(medicationRequest FHIR.MedicationRequest):
  medicationRequest.intent ~ "medicationrequest-plan".code

/*
@description: Returns true if the given medication request has an intent of proposal
*/
define fluent function isProposal(medicationRequest FHIR.MedicationRequest):
  medicationRequest.intent ~ "medicationrequest-proposal".code

/*
@description: Returns true if the given medication request has any of the order intents, i.e. order,
original-order, reflex-order, filler-order, or instance-order
@comment: This distinguishes an actual order from a proposal, plan, or option.
*/
define fluent function isOrderIntent(medicationRequest FHIR.MedicationRequest):
  medicationRequest.intent ~ "medicationrequest-order".code
    or medicationRequest.intent ~ "medicationrequest-original-order".code
    or medicationRequest.intent ~ "medicationrequest-reflex-order".code
    or medicationRequest.intent ~ "medicationrequest-filler-order".code
    or medicationRequest.intent ~ "medicationrequest-instance-order".code

/*
@description: Returns the medication requests in the given list that have any of the order intents
*/
define fluent function orderIntent(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isOrderIntent()

/*
 * MedicationRequest category
 *
 * hasCategory, isCommunity, and isDischarge for MedicationRequest were previously defined in FHIRCommon,
 * and are defined here with the same signatures and meaning, so that the category functions for the
 * medication resources are together.
 */

/*
@description: Returns true if the given medication request has the given category
@comment: MedicationRequest.category is a list, so this tests whether any of the categories matches.
A category is matched by any of its codings.
*/
define fluent function hasCategory(medicationRequest FHIR.MedicationRequest, category Code):
  exists (medicationRequest.category C where C ~ category)

/*
@description: Returns true if the given medication request has a category of inpatient
*/
define fluent function isInpatient(medicationRequest FHIR.MedicationRequest):
  exists (medicationRequest.category C where C ~ "medicationrequest-inpatient")

/*
@description: Returns the medication requests in the given list that have a category of inpatient
*/
define fluent function inpatient(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isInpatient()

/*
@description: Returns true if the given medication request has a category of outpatient
*/
define fluent function isOutpatient(medicationRequest FHIR.MedicationRequest):
  exists (medicationRequest.category C where C ~ "medicationrequest-outpatient")

/*
@description: Returns the medication requests in the given list that have a category of outpatient
*/
define fluent function outpatient(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isOutpatient()

/*
@description: Returns true if the given medication request has a category of community
*/
define fluent function isCommunity(medicationRequest FHIR.MedicationRequest):
  exists (medicationRequest.category C where C ~ "medicationrequest-community")

/*
@description: Returns the medication requests in the given list that have a category of community
*/
define fluent function community(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isCommunity()

/*
@description: Returns true if the given medication request has a category of discharge
*/
define fluent function isDischarge(medicationRequest FHIR.MedicationRequest):
  exists (medicationRequest.category C where C ~ "medicationrequest-discharge")

/*
@description: Returns the medication requests in the given list that have a category of discharge
*/
define fluent function discharge(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests medicationRequest
    where medicationRequest.isDischarge()

/*
 * MedicationRequest selection
 *
 * This overload of mostRecent was previously defined in FHIRCommon, alongside those for Condition,
 * Observation, Procedure, and ServiceRequest, and is defined here with the same signature and meaning.
 */

/*
@description: Returns the most recent medication request by authoredOn
@comment: Requests are sorted by authoredOn, and nulls sort first, so a request with no authoredOn is
only returned if none of the requests has one.
*/
define fluent function mostRecent(medicationRequests List<FHIR.MedicationRequest>):
  Last(
    medicationRequests MR
      sort by authoredOn.value
  )

/*
 * MedicationRequest temporal accessors
 *
 * This function was previously defined in FHIRCommon (see https://jira.hl7.org/browse/FHIR-60026). No
 * relevantPeriod() function is defined for MedicationRequest, because the clinically relevant period of
 * a request depends on its dosage and dispense information.
 */

/*
@description: Returns when the given medication request was authored, i.e. the `authoredOn` element
@comment: Returns the `authoredOn` element of the medication request as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(medicationRequest FHIR.MedicationRequest):
  medicationRequest.authoredOn.value

/*
 * MedicationAdministration status
 */

/*
@description: Returns true if the given medication administration has a status of completed
*/
define fluent function isCompleted(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.status ~ "medicationadministration-completed".code

/*
@description: Returns the medication administrations in the given list that have a status of completed
*/
define fluent function completed(medicationAdministrations List<FHIR.MedicationAdministration>):
  medicationAdministrations medicationAdministration
    where medicationAdministration.isCompleted()

/*
@description: Returns true if the given medication administration has a status of in-progress
*/
define fluent function isInProgress(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.status ~ "medicationadministration-in-progress".code

/*
@description: Returns true if the given medication administration has a status of on-hold
*/
define fluent function isOnHold(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.status ~ "medicationadministration-on-hold".code

/*
@description: Returns true if the given medication administration has a status of stopped
*/
define fluent function isStopped(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.status ~ "medicationadministration-stopped".code

/*
@description: Returns true if the given medication administration has a status of not-done
@comment: Profiles that represent an administration that was not done may fix status to not-done, so
logic using such a profile does not need this function.
*/
define fluent function isNotDone(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.status ~ "medicationadministration-not-done".code

/*
@description: Returns true if the given medication administration has a status of entered-in-error
*/
define fluent function isEnteredInError(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.status ~ "medicationadministration-entered-in-error".code

/*
 * MedicationAdministration category
 */

/*
@description: Returns true if the given medication administration has the given category
@comment: MedicationAdministration.category has at most one value, so this compares the element
directly. A category is matched by any of its codings.
*/
define fluent function hasCategory(medicationAdministration FHIR.MedicationAdministration, category Code):
  medicationAdministration.category ~ category

/*
@description: Returns true if the given medication administration has a category of inpatient
*/
define fluent function isInpatient(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.category ~ "medicationadministration-inpatient"

/*
@description: Returns the medication administrations in the given list that have a category of inpatient
*/
define fluent function inpatient(medicationAdministrations List<FHIR.MedicationAdministration>):
  medicationAdministrations medicationAdministration
    where medicationAdministration.isInpatient()

/*
@description: Returns true if the given medication administration has a category of outpatient
*/
define fluent function isOutpatient(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.category ~ "medicationadministration-outpatient"

/*
@description: Returns the medication administrations in the given list that have a category of outpatient
*/
define fluent function outpatient(medicationAdministrations List<FHIR.MedicationAdministration>):
  medicationAdministrations medicationAdministration
    where medicationAdministration.isOutpatient()

/*
@description: Returns true if the given medication administration has a category of community
*/
define fluent function isCommunity(medicationAdministration FHIR.MedicationAdministration):
  medicationAdministration.category ~ "medicationadministration-community"

/*
@description: Returns the medication administrations in the given list that have a category of community
*/
define fluent function community(medicationAdministrations List<FHIR.MedicationAdministration>):
  medicationAdministrations medicationAdministration
    where medicationAdministration.isCommunity()

/*
 * MedicationDispense status
 */

/*
@description: Returns true if the given medication dispense has a status of completed
*/
define fluent function isCompleted(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-completed".code

/*
@description: Returns the medication dispenses in the given list that have a status of completed
*/
define fluent function completed(medicationDispenses List<FHIR.MedicationDispense>):
  medicationDispenses medicationDispense
    where medicationDispense.isCompleted()

/*
@description: Returns true if the given medication dispense has a status of in-progress
*/
define fluent function isInProgress(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-in-progress".code

/*
@description: Returns true if the given medication dispense has a status of preparation
*/
define fluent function isPreparation(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-preparation".code

/*
@description: Returns true if the given medication dispense has a status of on-hold
*/
define fluent function isOnHold(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-on-hold".code

/*
@description: Returns true if the given medication dispense has a status of cancelled
*/
define fluent function isCancelled(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-cancelled".code

/*
@description: Returns true if the given medication dispense has a status of stopped
*/
define fluent function isStopped(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-stopped".code

/*
@description: Returns true if the given medication dispense has a status of declined
@comment: Profiles that represent a declined dispense may fix status to declined, so logic using such
a profile does not need this function.
*/
define fluent function isDeclined(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-declined".code

/*
@description: Returns true if the given medication dispense has a status of entered-in-error
*/
define fluent function isEnteredInError(medicationDispense FHIR.MedicationDispense):
  medicationDispense.status ~ "medicationdispense-entered-in-error".code

/*
 * Immunization status
 */

/*
@description: Returns true if the given immunization has a status of completed
@comment: Note that a completed immunization may still be subpotent (i.e. the dose may not count towards
immunity), as indicated by the `isSubpotent` element.
*/
define fluent function isCompleted(immunization FHIR.Immunization):
  immunization.status ~ "immunization-completed".code

/*
@description: Returns the immunizations in the given list that have a status of completed
*/
define fluent function completed(immunizations List<FHIR.Immunization>):
  immunizations immunization
    where immunization.isCompleted()

/*
@description: Returns true if the given immunization has a status of not-done
@comment: Profiles that represent an immunization that was not given may fix status to not-done, so logic
using such a profile does not need this function.
*/
define fluent function isNotDone(immunization FHIR.Immunization):
  immunization.status ~ "immunization-not-done".code

/*
@description: Returns true if the given immunization has a status of entered-in-error
*/
define fluent function isEnteredInError(immunization FHIR.Immunization):
  immunization.status ~ "immunization-entered-in-error".code

/*
 * Immunization temporal accessors
 *
 * These functions were previously defined in FHIRCommon (see https://jira.hl7.org/browse/FHIR-60026).
 */

/*
@description: Returns the clinically relevant period for the given immunization, i.e. the `occurrence` element as an interval
@comment: Returns the `occurrence` element of the immunization, normalized to an `Interval<DateTime>` using the `toInterval()`
function.
As with `toInterval()`, a run-time error is raised if the element is a string, because a single interval cannot be determined from it.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(immunization FHIR.Immunization):
  immunization.occurrence.toInterval()

/*
@description: Returns when the given immunization was authored, i.e. the `recorded` element
@comment: Returns the `recorded` element of the immunization as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(immunization FHIR.Immunization):
  immunization.recorded.value
