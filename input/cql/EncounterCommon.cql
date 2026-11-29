/*
@description: Common terminologies and functions used in FHIR-based CQL artifacts to access information about encounters
@comment: Functions for accessing information about encounters, aligned with the
[Encounter Patterns](https://hl7.org/fhir/uv/cql/patterns-encounter.html) topic of this implementation guide.
The diagnosis role and location role code declarations, and the Encounter `relevantPeriod()` function, were defined
in FHIRCommon in previous versions of this implementation guide (see https://jira.hl7.org/browse/FHIR-60026).
*/
library EncounterCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'

codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'
codesystem "Diagnosis Role": 'http://terminology.hl7.org/CodeSystem/diagnosis-role'

// Location Role Codes
code "ER": 'ER' from "RoleCode" display 'Emergency room'
code "ETU": 'ETU' from "RoleCode" display 'Emergency trauma unit'
code "ICU": 'ICU' from "RoleCode" display 'Intensive care unit'

// Diagnosis Role Codes
code "AD": 'AD' from "Diagnosis Role" display 'Admission diagnosis'
code "DD": 'DD' from "Diagnosis Role" display 'Discharge diagnosis'
code "CC": 'CC' from "Diagnosis Role" display 'Chief complaint'
code "CM": 'CM' from "Diagnosis Role" display 'Comorbidity diagnosis'
code "pre-op": 'pre-op' from "Diagnosis Role" display 'pre-op diagnosis'
code "post-op": 'post-op' from "Diagnosis Role" display 'post-op diagnosis'
code "billing": 'billing' from "Diagnosis Role" display 'billing diagnosis'
code "Billing": 'billing' from "Diagnosis Role" display 'Billing'

context Patient

/*
 * Temporal accessors
 */

/*
@description: Returns the clinically relevant period for the given encounter, i.e. the `period` element as an interval
@comment: Returns the `period` element of the encounter, normalized to an `Interval<DateTime>` using the `toInterval()`
function.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(encounter FHIR.Encounter):
  encounter.period.toInterval()

/*
 * Length of stay
 */

/*
@description: Returns the length of the given interval in days, as the number of calendar days between the start and
the end of the interval
@comment: Uses `difference in days between`, so that the result counts the day boundaries crossed, rather than the
number of whole 24-hour periods. For example, an interval from 23:00 on one day to 01:00 the following day has a
length of 1 day.
*/
define fluent function lengthInDays(period Interval<DateTime>):
  difference in days between start of period and end of period

/*
@description: Returns the length of stay of the given encounter in days
@comment: Returns the `lengthInDays()` of the `relevantPeriod()` of the encounter. Note that this considers only the
given encounter. To determine the length of stay of a hospitalization that includes several encounters (e.g. an
emergency department visit followed by an inpatient admission), use the `hospitalizationLengthOfStay()` function.
Because `toInterval()` treats a period with no end as ongoing (i.e. ending at the maximum DateTime value), the length
of stay of an encounter that has not ended is very large, so logic should typically consider only encounters that
have ended (e.g. `status = 'finished'`).
*/
define fluent function lengthOfStay(encounter FHIR.Encounter):
  encounter.relevantPeriod().lengthInDays()

/*
 * Reasons and diagnoses
 */

/*
@description: Returns true if the given condition is referenced as a reason for the given encounter
@comment: Considers only the `reasonReference` element of the encounter. A reason may also be recorded as a code,
using the `reasonCode` element, which logic can test directly (e.g. `E.reasonCode in "Diabetes"`).
*/
define fluent function isReasonForVisit(condition FHIR.Condition, encounter FHIR.Encounter):
  encounter.reasonReference.references(condition)

/*
@description: Returns true if the given condition is a diagnosis of the given encounter
@comment: Returns true if a `diagnosis` of the encounter references the condition, or if the `encounter` element of
the condition references the encounter. This function does not consider the category of the condition, or whether
the condition was present during the encounter. See the Encounter Patterns topic for a discussion of how to establish
evidence of a diagnosis during an encounter.
*/
define fluent function isDiagnosisFor(condition FHIR.Condition, encounter FHIR.Encounter):
  exists (encounter.diagnosis D where D.condition.references(condition))
    or condition.encounter.references(encounter) is true

/*
@description: Returns the conditions from the given list that are referenced by a diagnosis of the given encounter
with the given role
@comment: The role is tested against the `use` element of the diagnosis, which is bound to the
[DiagnosisRole](http://terminology.hl7.org/ValueSet/diagnosis-role) value set (e.g. `"AD"`, `"DD"`, `"billing"`).
*/
define fluent function diagnoses(encounter FHIR.Encounter, conditions List<FHIR.Condition>, role System.Code):
  conditions C
    where exists (encounter.diagnosis D where D.use ~ role and D.condition.references(C))

/*
@description: Returns the principal diagnosis of the given encounter, from the given list of conditions
@comment: The principal diagnosis is the condition referenced by the diagnosis of the encounter with a `use` of
`billing` and a `rank` of 1. If the encounter has no such diagnosis, or the diagnosis references a condition that is
not in the given list, the result is `null`.
*/
define fluent function principalDiagnosis(encounter FHIR.Encounter, conditions List<FHIR.Condition>):
  First(
    conditions C
      where exists (encounter.diagnosis D where D.use ~ "billing" and D.rank = 1 and D.condition.references(C))
  )

/*
@description: Returns the principal procedure of the given encounter, from the given list of procedures
@comment: The `condition` element of an encounter diagnosis may reference a Procedure. The principal procedure is the
procedure referenced by the diagnosis of the encounter with a `use` of `billing` and a `rank` of 1. If the encounter
has no such diagnosis, or the diagnosis references a procedure that is not in the given list, the result is `null`.
*/
define fluent function principalProcedure(encounter FHIR.Encounter, procedures List<FHIR.Procedure>):
  First(
    procedures P
      where exists (encounter.diagnosis D where D.use ~ "billing" and D.rank = 1 and D.condition.references(P))
  )

/*
 * Locations
 */

/*
@description: Returns the locations of the given encounter whose Location has the given type
@comment: Returns the `location` entries of the encounter (with their `period`, `status`, and `physicalType`) that
reference a Location in the given list with a `type` equivalent to the given code (e.g. `"ER"`, `"ETU"`, or `"ICU"`),
ordered by the start of their period.
*/
define fluent function locationsOfType(encounter FHIR.Encounter, locations List<FHIR.Location>, type System.Code):
  (encounter.location) EL
    where exists (
      locations L
        where EL.location.references(L)
          and exists (L.type T where T ~ type)
    )
    sort by start of period.toInterval()

/*
@description: Returns the locations of the given encounter whose Location has a type in the given value set
@comment: Returns the `location` entries of the encounter (with their `period`, `status`, and `physicalType`) that
reference a Location in the given list with a `type` in the given value set, ordered by the start of their period.
*/
define fluent function locationsOfType(encounter FHIR.Encounter, locations List<FHIR.Location>, type System.ValueSet):
  (encounter.location) EL
    where exists (
      locations L
        where EL.location.references(L)
          and L.type in type
    )
    sort by start of period.toInterval()

/*
 * Hospitalization
 */

/*
@description: Returns the hospitalization periods represented by the given encounters
@comment: A hospitalization period is the period covered by a series of encounters in which each encounter starts
no more than 1 hour after the end of the previous encounter, or overlaps it (for example, an emergency department
visit, followed by observation, followed by an inpatient admission). The encounters given determine which
encounters are considered, and should be limited to encounters that have ended (e.g. `status = 'finished'`).
*/
define function hospitalizationPeriods(encounters List<FHIR.Encounter>):
  (collapse (encounters E return Interval[start of E.relevantPeriod() - 1 hour, end of E.relevantPeriod()])) P
    return Interval[start of P + 1 hour, end of P]

/*
@description: Returns the hospitalization period that includes the given encounter, considering the given encounters
@comment: Returns the hospitalization period (see `hospitalizationPeriods()`) determined from the given encounter
and the given list of encounters that includes the given encounter. For example, given an inpatient encounter and
the list of the patient's finished emergency department, observation, and inpatient encounters, the result is the
period from the start of an emergency department visit or observation stay that immediately preceded the inpatient
encounter (if any) to the end of the inpatient encounter (or of any encounter that immediately followed it).
*/
define fluent function hospitalization(encounter FHIR.Encounter, encounters List<FHIR.Encounter>):
  First(
    (hospitalizationPeriods(encounters union { encounter })) H
      where encounter.relevantPeriod() during H
  )

/*
@description: Returns the encounters included in the hospitalization that includes the given encounter
@comment: Returns the encounters from the given list (and the given encounter itself) whose period is during the
hospitalization period that includes the given encounter (see `hospitalization()`), ordered by the start of their
period.
*/
define fluent function hospitalizationEncounters(encounter FHIR.Encounter, encounters List<FHIR.Encounter>):
  (encounters union { encounter }) E
    where E.relevantPeriod() during encounter.hospitalization(encounters)
    sort by start of period.toInterval()

/*
@description: Returns the length of stay in days of the hospitalization that includes the given encounter
@comment: Returns the `lengthInDays()` of the hospitalization period that includes the given encounter (see
`hospitalization()`).
*/
define fluent function hospitalizationLengthOfStay(encounter FHIR.Encounter, encounters List<FHIR.Encounter>):
  encounter.hospitalization(encounters).lengthInDays()

/*
 * Hospital days
 */

/*
@description: Returns midnight at the start of the date of the given date time, with the precision and timezone
offset of the given date time
@comment: Used to determine the start of hospital day 1. Preserving the precision of the given date time ensures that
comparing a day boundary with date times at that precision does not produce an uncertain result.
*/
define private function StartOfDay(dateTime DateTime):
  DateTime(
    year from dateTime,
    month from dateTime,
    day from dateTime,
    if hour from dateTime is not null then 0 else null,
    if minute from dateTime is not null then 0 else null,
    if second from dateTime is not null then 0 else null,
    if millisecond from dateTime is not null then 0 else null,
    timezoneoffset from dateTime
  )

/*
@description: Returns the interval covering the given hospital days of the given hospitalization, or null if the
starting day begins after the hospitalization ends
@comment: Hospital day 1 is the calendar date on which the hospitalization starts, and each subsequent hospital day
starts at midnight, in the timezone offset of the start of the hospitalization. The interval starts at midnight on
the starting day, or at the start of the hospitalization if that is later, and ends just before midnight after the
ending day, or at the end of the hospitalization (inclusive) if that is earlier. A null `endDayNumber` means through
the end of the hospitalization. The hospitalization is typically the result of the `hospitalization()` function.
*/
define fluent function hospitalDays(hospitalization Interval<DateTime>, startDayNumber Integer, endDayNumber Integer):
  hospitalization H
    let
      dayOne: StartOfDay(start of H),
      daysStart: dayOne + ((startDayNumber - 1) * 1 day),
      daysEnd: dayOne + (endDayNumber * 1 day)
    return
      if daysStart > end of H then null
      else if daysEnd is null or end of H < daysEnd then Interval[Max({ start of H, daysStart }), end of H]
      else Interval[Max({ start of H, daysStart }), daysEnd)

/*
@description: Returns the interval covering the given hospital day of the given hospitalization, or null if the day
begins after the hospitalization ends
@comment: Equivalent to `hospitalDays(dayNumber, dayNumber)`; see `hospitalDays()`.
*/
define fluent function hospitalDay(hospitalization Interval<DateTime>, dayNumber Integer):
  hospitalization.hospitalDays(dayNumber, dayNumber)

/*
@description: Returns the hospital day number of the given date time within the given hospitalization: 1 on the date
the hospitalization starts, 2 on the following date, and so on
@comment: Uses `difference in days between`, which counts the calendar dates from the start of the hospitalization to
the given date time, so a date time on the date before the hospitalization starts has a day number of 0. As the CQL
specification defines for calculations at day precision, each date is taken in the timezone offset of its own value,
so the result agrees with `hospitalDay()` when the date time has the same timezone offset as the start of the
hospitalization. Subtracting two day numbers and adding 1 gives the number of calendar hospital days from one date time
to the other, counting both, so the number of hospital days in a hospitalization is the day number of its end.
*/
define fluent function hospitalDayNumber(hospitalization Interval<DateTime>, dateTime DateTime):
  (difference in days between start of hospitalization and dateTime) + 1
