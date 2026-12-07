{:toc}

{: #patterns-encounter}

This topic provides patterns for accessing information about encounters in CQL, using the FHIR [Encounter](https://hl7.org/fhir/R4/encounter.html) resource. An encounter is an interaction between a patient and one or more healthcare providers for the purpose of providing healthcare services or assessing the health status of the patient, such as an office visit, an emergency department visit, or an inpatient admission.

The functions used in the examples below are defined in the [EncounterCommon](Library-EncounterCommon.html) library, which content IGs can use by including it, together with the [FHIRCommon](Library-FHIRCommon.html) library. Some examples also use functions for the Condition resource defined in the [ConditionCommon](Library-ConditionCommon.html) library (see [Condition and Allergy Patterns](patterns-condition.html)):

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.EncounterCommon version '3.0.0' called EncounterCommon
include hl7.fhir.uv.cql.ConditionCommon version '3.0.0' called ConditionCommon
```

|Quick Reference||
|---|---|
|Libraries|[EncounterCommon](Library-EncounterCommon.html), [ConditionCommon](Library-ConditionCommon.html), [FHIRCommon](Library-FHIRCommon.html), using the subset of the [standard include block](patterns.html#standard-include-block) shown above|
|Main functions|EncounterCommon: `relevantPeriod()`, `lengthOfStay()`, `isReasonForVisit()`, `diagnoses()`, `principalDiagnosis()`, `isDiagnosisFor()`, `locationsOfType()`, `hospitalization()`, `hospitalizationLengthOfStay()`, `hospitalDays()`, `hospitalDayNumber()`, and the codes `"AD"`, `"ER"`, and `"ICU"`; ConditionCommon: `isProblemListItem()`, `prevalencePeriod()`, `relevantPeriod()`|
|See also|[Patterns](patterns.html) (including the [Roadmap](patterns.html#roadmap)), [Conventions](conventions.html), [Library Reference](reference.html#shared-library-index)|
{: .grid}

> NOTE: The diagnosis role codes (`"AD"`, `"DD"`, `"CC"`, `"CM"`, `"pre-op"`, `"post-op"`, `"billing"`, and `"Billing"`), the location role codes (`"ER"` and `"ICU"`), and the Encounter `relevantPeriod()` function were defined in FHIRCommon in previous versions of this implementation guide, and are now defined in EncounterCommon. The `"billing"` code duplicates the `"Billing"` code, and is deprecated.

### Modifier Elements
{: #encounter-modifier-elements}

The Encounter resource defines `status` as a [modifier element](patterns.html#modifier-elements). In particular, an encounter with a status of `entered-in-error` does not represent an encounter that took place, and an encounter with a status of `cancelled` did not take place. Logic should therefore always consider the status of an encounter, typically by limiting the encounters considered to those with the status (or statuses) appropriate for the use case.

### Status and Period
{: #encounter-status-and-period}

For logic that is concerned with encounters that have taken place, such as a quality measure, the typical pattern is to consider encounters that have finished, and whose period ends (or occurs entirely) during a period of interest:

```cql
define "Office Visits During Measurement Period":
  [Encounter: "Office Visit"] E
    where E.status = 'finished'
      and E.period during day of "Measurement Period"
```

The `period` element is a FHIR `Period`, which FHIRHelpers implicitly converts to a CQL `Interval<DateTime>`. The EncounterCommon library also defines the `relevantPeriod()` [temporal accessor](patterns.html#temporal-accessors) for Encounter, which returns the `period` normalized using the FHIRCommon `toInterval()` function:

```cql
define "Office Visits Ending During Measurement Period":
  [Encounter: "Office Visit"] E
    where E.status = 'finished'
      and E.relevantPeriod() ends during day of "Measurement Period"
```

Note that an encounter that is still in progress typically has a `period` with no end. The `toInterval()` function treats a period with no end as ongoing (i.e. ending at the maximum DateTime value), so timing comparisons that consider the end of the period, and duration calculations, should be applied only to encounters that have ended, or should account for the possibility of an ongoing encounter explicitly (see [Interval Calculations](patterns.html#interval-calculations)).

For logic evaluated within a clinical workflow, such as decision support, the encounter of interest is often the current encounter, which is in progress, and may be provided as part of the context in which the logic is evaluated, rather than retrieved.

### Class and Type
{: #encounter-class-and-type}

The `class` element of an Encounter characterizes the setting of the encounter (e.g. ambulatory, emergency, inpatient), and is a single `Coding`, whereas the `type` element characterizes the specific kind of encounter (e.g. an office visit, or a particular kind of consultation), and is a list of `CodeableConcept`. The `type` element is the primary code path of Encounter, so terminology criteria on the type of encounter can be expressed in the retrieve:

```cql
define "Inpatient Encounters":
  [Encounter: "Inpatient Encounter"] E
    where E.status = 'finished'
```

Because `type` is a list, testing it in a `where` clause against a direct-reference code requires either an `exists` or the `~contains` operator (see [CodeableConcept](patterns.html#codeableconcept)), whereas the single-valued `class` element can be tested using `~` directly:

```cql
define "Inpatient Class Encounters":
  [Encounter] E
    where E.class ~ "Inpatient"
      and E.status = 'finished'
```

Where both the class and the type are relevant, expressing the terminology criteria in the retrieve where possible improves the ability of the data requirements of the artifact to describe the data needed (see [Authoring for Retrievability](patterns.html#authoring-for-retrievability)).

The class expected for encounters of a given type can also be shared as a concept map from encounter types to encounter classes, rather than being embedded in the logic (see [Concept Maps](patterns.html#concept-maps)).
{:.new-content}

### Length of Stay
{: #length-of-stay}

The EncounterCommon library defines the following functions for determining the length of an encounter in days:

* `.lengthInDays()`: The length of a given `Interval<DateTime>` in days, as the number of calendar days between the start and the end of the interval
* `.lengthOfStay()`: The length of stay of an encounter, as the `lengthInDays()` of its `relevantPeriod()`

These functions use the CQL `difference in days between` operator, which counts the day boundaries crossed, rather than the number of whole 24-hour periods, consistent with the way length of stay is typically counted for inpatient encounters. For example, an encounter from 23:00 on one day until 01:00 the following day has a length of stay of 1 day. Where the number of whole periods is needed instead, logic can use the `duration` operator directly:

```cql
define "Inpatient Encounters Longer Than 120 Days":
  "Inpatient Encounters" E
    where E.lengthOfStay() > 120

define "Encounters Longer Than 24 Hours":
  "Inpatient Encounters" E
    where duration in hours of E.relevantPeriod() > 24
```

To determine the length of stay of a hospitalization that includes more than one encounter, use the `hospitalizationLengthOfStay()` function (see [Hospitalization](#hospitalization)).

### Reason for Visit
{: #reason-for-visit}

The reason for an encounter may be recorded as a code, using the `reasonCode` element, or as a reference to a Condition (or other resource), using the `reasonReference` element. Logic can test the `reasonCode` element directly, and the EncounterCommon `isReasonForVisit()` function tests whether a Condition is referenced by the `reasonReference` element:

```cql
define "Encounters For Diabetes":
  [Encounter: "Office Visit"] E
    where E.reasonCode in "Diabetes"
      or exists ([Condition: "Diabetes"] C where C.isReasonForVisit(E))
```

### Encounter Diagnoses
{: #encounter-diagnoses}

The `diagnosis` element of Encounter lists the diagnoses relevant to the encounter, each referencing a Condition (or a Procedure), and each with a `use` that indicates the role of the diagnosis (e.g. admission diagnosis, discharge diagnosis, or billing diagnosis, from the [DiagnosisRole](https://hl7.org/fhir/R4/valueset-diagnosis-role.html) value set), and a `rank` within that role. The EncounterCommon library defines code declarations for the diagnosis roles, and the following functions:

* `.isDiagnosisFor(encounter)`: Returns true if a Condition is referenced by a diagnosis of the encounter, or references the encounter using its `encounter` element
* `.diagnoses(conditions, role)`: Returns the conditions in the given list that are referenced by a diagnosis of the encounter with the given role
* `.principalDiagnosis(conditions)`: Returns the condition in the given list referenced by the diagnosis of the encounter with a `use` of `billing` and a `rank` of 1
* `.principalProcedure(procedures)`: Returns the procedure in the given list referenced by the diagnosis of the encounter with a `use` of `billing` and a `rank` of 1

Because a diagnosis references a Condition, rather than containing its code, these functions take the list of resources to consider as an argument, so that the logic retrieving the resources determines the terminology (and other) criteria that apply:

```cql
define "Encounters With Principal Diagnosis Of Heart Failure":
  "Inpatient Encounters" E
    where E.principalDiagnosis([Condition: "Heart Failure"]) is not null

define "Encounters With Admission Diagnosis Of Heart Failure":
  "Inpatient Encounters" E
    where exists E.diagnoses([Condition: "Heart Failure"], EncounterCommon."AD")
```

Note that the identification of a principal diagnosis using a `rank` of 1 with a `use` of `billing` is a convention, and realm-specific implementation guides may establish other conventions, or define extensions for related information (for example, whether a diagnosis was present on admission).

### Evidence of a Diagnosis During an Encounter
{: #evidence-of-a-diagnosis-during-an-encounter}

A common requirement is to determine whether a patient had a particular diagnosis during, or at the time of, an encounter. Depending on the system and the workflow, this information may be represented in several ways:

* As a `reasonCode` of the encounter, or a Condition referenced by its `reasonReference` (see [Reason for Visit](#reason-for-visit))
* As a Condition referenced by a `diagnosis` of the encounter, or a Condition (typically with a category of `encounter-diagnosis`) that references the encounter
* As a Condition on the problem list (with a category of `problem-list-item`), whose prevalence period overlaps the period of the encounter

For example:

```cql
define "Encounters With Evidence Of Diabetes":
  "Office Visits During Measurement Period" E
    where E.reasonCode in "Diabetes"
      or exists (
        [Condition: "Diabetes"] C
          where C.isDiagnosisFor(E)
            or C.isReasonForVisit(E)
            or (C.isProblemListItem() and C.prevalencePeriod() overlaps E.relevantPeriod())
      )
```

When establishing evidence of a diagnosis in this way, consider:

* **Timing:** Whether the diagnosis must have been present when the encounter started, or only at some point during it, and whether a condition with an onset after the end of the encounter should be excluded
* **Status:** Whether the clinical status of the condition is relevant, or only its prevalence period (a condition that has resolved may still have been present during the encounter)
* **Verification:** Whether conditions that are unconfirmed, provisional, differential, or refuted should be considered (see [Verification Status](patterns-condition.html#verification-status))
* **Which date:** Whether the onset, the date the condition was asserted, or the date it was recorded best represents when the diagnosis was established (see [Diagnosis Date and Relevant Period](patterns-condition.html#diagnosis-date-and-relevant-period))

### Admission and Discharge
{: #admission-and-discharge}

For inpatient encounters, the `hospitalization` element provides information about the admission and discharge, including the source of the admission (`admitSource`) and the disposition of the patient on discharge (`dischargeDisposition`). These elements are CodeableConcepts and can be tested using the [terminology patterns](patterns.html#codeableconcept):

```cql
define "Inpatient Encounters With Discharge To Home":
  "Inpatient Encounters" E
    where E.hospitalization.dischargeDisposition in "Discharge To Home"

define "Inpatient Encounters Admitted From Emergency Department":
  "Inpatient Encounters" E
    where E.hospitalization.admitSource in "Emergency Department Admission Sources"
```

Note that an element such as `dischargeDisposition`, which has no corresponding search parameter, cannot be expressed in a query, so all the encounters (within any other criteria) are retrieved and filtered by the evaluating system (see [Authoring for Retrievability](patterns.html#authoring-for-retrievability)).

Information about the urgency of an encounter may be represented in several ways, depending on the system: using the `priority` element of the encounter, the `class` of the encounter (e.g. an emergency encounter), the admission source, or the `priority` of the ServiceRequest that resulted in the encounter. Logic should consider which of these representations are likely to be available in the systems where it will be used.

### Locations
{: #encounter-locations}

The `location` element of Encounter lists the locations where the patient was during the encounter, each with a `period`, and each referencing a Location resource, whose `type` characterizes the kind of location (e.g. an emergency room or an intensive care unit, using codes from the [v3 RoleCode](https://terminology.hl7.org/CodeSystem-v3-RoleCode.html) code system). The EncounterCommon library defines code declarations for the `"ER"` (emergency room), `"ETU"` (emergency trauma unit), and `"ICU"` (intensive care unit) location types, and the `locationsOfType()` function, which returns the location entries of an encounter that reference a Location of a given type (or a type in a given value set), ordered by the start of their period:

```cql
define "Inpatient Encounters With Intensive Care Unit Stay":
  "Inpatient Encounters" E
    where exists E.locationsOfType([Location], EncounterCommon."ICU")

define "Emergency Department Arrival Time":
  "Inpatient Encounters" E
    return start of First(E.locationsOfType([Location], EncounterCommon."ER")).period
```

As with diagnoses, the function takes the list of Location resources to consider as an argument.

### Hospitalization
{: #hospitalization}

Although systems often record each stage of a hospital stay as a separate encounter (for example, an emergency department visit, followed by observation, followed by an inpatient admission), logic is often concerned with the hospital stay as a whole: for example, whether an intervention was performed at any point during the stay, or the total length of the stay. A common approach is to treat a series of encounters as a single _hospitalization_ when each encounter starts no more than 1 hour after the end of the previous encounter (or overlaps it). The EncounterCommon library defines the following functions for this approach:

* `encounters.hospitalizationPeriods()`: Returns the hospitalization periods represented by the given encounters
* `.hospitalization(encounters)`: Returns the hospitalization period that includes the given encounter, considering the given encounters
* `.hospitalizationEncounters(encounters)`: Returns the encounters included in the hospitalization that includes the given encounter, ordered by the start of their period
* `.hospitalizationLengthOfStay(encounters)`: Returns the length of stay in days of the hospitalization that includes the given encounter

The encounters given determine which encounters can form part of a hospitalization, so the logic determines, for example, whether an observation stay or an outpatient surgery is considered part of the hospitalization. The encounters given should be limited to encounters that have ended:

```cql
define "Hospital Encounters":
  ([Encounter: "Emergency Department Visit"]
    union [Encounter: "Observation Services"]
    union [Encounter: "Inpatient Encounter"]) E
    where E.status = 'finished'

define "Inpatient Hospitalizations":
  "Inpatient Encounters" E
    where E.hospitalization("Hospital Encounters") ends during day of "Measurement Period"

define "Comfort Measures During Hospitalization":
  "Inpatient Hospitalizations" E
    with [Procedure: "Comfort Measures"] P
      such that P.status = 'completed'
        and start of P.performed.toInterval() during E.hospitalization("Hospital Encounters")

define "Hospitalizations Longer Than 120 Days":
  "Inpatient Hospitalizations" E
    where E.hospitalizationLengthOfStay("Hospital Encounters") > 120
```

Note that the measurement period in the second example is applied to the hospitalization as a whole, rather than to each encounter, so that an emergency department visit that ended before the start of the measurement period can still be part of a hospitalization that ended during it. The included encounters can also be used to access information from the other encounters in the hospitalization, such as their locations:

```cql
define "Hospitalization Emergency Department Arrival Time":
  "Inpatient Hospitalizations" E
    return Min(
      (flatten ((E.hospitalizationEncounters("Hospital Encounters")) HE
        return HE.locationsOfType([Location], EncounterCommon."ER"))) L
        return start of L.period
    )
```

### Hospital Days
{: #hospital-days}

Some logic counts a hospitalization in _hospital days_ rather than as a length of time. Hospital day 1 is the calendar date on which the hospitalization starts, day 2 begins at the following midnight, and so on, so a hospital day is a calendar date, not a 24-hour period. For example, a measure of hospital-onset infections may treat an infection identified on hospital days 1 through 3 as present on admission, and one identified on day 4 or later as hospital onset.

The EncounterCommon library defines the following functions for working with hospital days. Each one is a fluent function on the hospitalization period, normally the result of the `hospitalization()` function (see [Hospitalization](#hospitalization)), so that day 1 is the date of the first encounter in the hospitalization, such as an emergency department visit that preceded the inpatient admission:

* `.hospitalDayNumber(dateTime)`: Returns the hospital day number of the given date and time: 1 on the date the hospitalization starts, 2 on the following date, and so on
* `.hospitalDay(dayNumber)`: Returns the interval covering the given hospital day
* `.hospitalDays(startDayNumber, endDayNumber)`: Returns the interval covering the given hospital days, where a null `endDayNumber` means through the end of the hospitalization

The intervals returned by `hospitalDays()` and `hospitalDay()` are limited to the hospitalization: day 1 starts at the start of the hospitalization rather than at midnight, the last day ends at the end of the hospitalization, and the result is null if the starting day begins after the hospitalization ends.

To test whether an event occurred on a range of hospital days, determine the interval covering those days, and test whether the event falls within it. Where the window is used more than once, define it as a fluent function on the encounter, which also gives the concept a name:

```cql
define fluent function hospitalOnsetWindow(encounter Encounter):
  encounter.hospitalization("Hospital Encounters").hospitalDays(4, null)

define "Hospitalizations With Blood Culture On Day 4 Or Later":
  "Inpatient Hospitalizations" E
    with [Observation: "Blood Culture"] BloodCulture
      such that BloodCulture.status in { 'final', 'amended', 'corrected' }
        and BloodCulture.effective.toInterval() starts during E.hospitalOnsetWindow()
```

The same test can be written with the day number, as `E.hospitalization("Hospital Encounters").hospitalDayNumber(start of BloodCulture.effective.toInterval()) >= 4`.

The number of calendar hospital days from one date and time to another, counting both, is the difference of their day numbers plus 1. So the number of hospital days in a hospitalization is the day number of its end, and the number of hospital days of a hospitalization within the measurement period is:

```cql
define function CountHospitalDaysDuringMeasurementPeriod(encounter Encounter):
  (encounter.hospitalization("Hospital Encounters")) Hospitalization
    let duringPeriod: Hospitalization intersect "Measurement Period"
    return Hospitalization.hospitalDayNumber(end of duringPeriod)
      - Hospitalization.hospitalDayNumber(start of duringPeriod) + 1
```

Note the following about hospital days:

* **Hospital days are not the length of stay.** The `hospitalizationLengthOfStay()` function counts the midnights crossed during the hospitalization, so a hospitalization from the evening of one day to the morning of the next has a length of stay of 1, but covers 2 hospital days. The number of hospital days is one more than the length of stay.
* **Day boundaries depend on timezone offsets.** The intervals returned by `hospitalDays()` and `hospitalDay()` start at midnight in the timezone offset of the start of the hospitalization. The `hospitalDayNumber()` function calculates the difference in days, which the CQL specification defines without normalizing timezone offsets, so it uses the date of each value in its own timezone offset. The two agree when the date and time has the same timezone offset as the start of the hospitalization, but may differ by a day when it does not (for example, a time recorded in UTC). If the data for a hospitalization may be recorded with different timezone offsets, including across a daylight saving change, consider which day boundary the use case requires (see [Timezone and Timezone Offset Handling](patterns.html#timezone-and-timezone-offset-handling)).
* **Precision is preserved.** Midnight is calculated with the FHIRCommon `startOfDay()` function (see [Interval Calculations](patterns.html#interval-calculations)), which preserves the precision of the start of the hospitalization, so comparing a day boundary with date and time values at that precision does not produce an uncertain result.
