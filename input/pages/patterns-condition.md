{:toc}

{: #patterns-condition}

This topic provides patterns for accessing information about conditions and allergies and intolerances in CQL, using the FHIR [Condition](https://hl7.org/fhir/R4/condition.html) and [AllergyIntolerance](https://hl7.org/fhir/R4/allergyintolerance.html) resources. The two resources are structurally similar: both have clinical and verification status elements, onset and abatement elements, and similar date elements, and so the patterns for accessing them are similar as well.

The functions used in the examples below are defined in the [ConditionCommon](Library-ConditionCommon.html) library, which content IGs can use by including it, together with the [FHIRCommon](Library-FHIRCommon.html) library:

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.ConditionCommon version '3.0.0' called ConditionCommon
```

|Quick Reference||
|---|---|
|Libraries|[ConditionCommon](Library-ConditionCommon.html), [FHIRCommon](Library-FHIRCommon.html), using the subset of the [standard include block](patterns.html#standard-include-block) shown above|
|Main functions|ConditionCommon: `isProblemListItem()`, `isEncounterDiagnosis()`, `isActive()` and `active()`, `isVerified()` and `verified()`, `prevalencePeriod()`, `relevantDate()`, `relevantPeriod()`, `mostRecent()`; FHIRCommon: `toInterval()`|
|See also|[Patterns](patterns.html) (including the [Roadmap](patterns.html#roadmap)), [Conventions](conventions.html), [Library Reference](reference.html#shared-library-index)|
{: .grid}

> NOTE: The functions and code declarations for the Condition and AllergyIntolerance resources (including the category, clinical status, verification status, onset, abatement, prevalence, relevant date, and temporal accessor functions, and the Condition `mostRecent()` function) were defined in FHIRCommon in previous versions of this implementation guide, and are now defined in ConditionCommon. The `Period()` function used to construct prevalence periods remains in FHIRCommon. The Condition clinical and verification status codes are now prefixed with `condition-` (for example, `"condition-active"` and `"condition-confirmed"`), in the same way as the AllergyIntolerance status codes are prefixed with `allergy-`, so that they do not share names with the status functions.

### Modifier Elements
{: #condition-modifier-elements}

The Condition and AllergyIntolerance resources both define the following [modifier elements](patterns.html#modifier-elements):

* `clinicalStatus`: Whether the condition (or allergy or intolerance) is currently active, inactive, or resolved (for Condition, also recurrence, relapse, or remission)
* `verificationStatus`: The verification status of the condition (or allergy or intolerance), such as confirmed, unconfirmed, or refuted

Neither element is required, but because each has the potential to change the meaning of the resource (e.g. a condition that has been refuted, or an allergy that has resolved), logic should consider both elements explicitly, using the functions described in [Clinical Status](#clinical-status) and [Verification Status](#verification-status).

### Category
{: #condition-category}

Many clinical systems distinguish between the problem list of a patient and the diagnoses associated with an encounter. FHIR represents both using the Condition resource, distinguished by the `category` element. Problem list items are typically recorded with additional information, such as the prevalence period and clinical status of the condition, whereas encounter diagnoses are typically recorded in the context of a particular encounter, and often have no clinical status. The ConditionCommon library defines the following functions for testing the category of a condition:

* `.hasCategory(category)`: Returns true if the condition has the given category
* `.isProblemListItem()`: Returns true if the condition has a category of `problem-list-item`
* `.isEncounterDiagnosis()`: Returns true if the condition has a category of `encounter-diagnosis`

Realm-specific implementation guides may define additional categories (for example, US Core defines a `health-concern` category), and the libraries defined by those guides may provide functions for testing them. Where the intent of the logic covers a condition regardless of how it was recorded, the category test can be omitted:

```cql
define "Diabetes Problem List Items":
  [Condition: "Diabetes"] C
    where C.isProblemListItem()

define "Any Diabetes Condition":
  [Condition: "Diabetes"]
```

### Clinical Status
{: #clinical-status}

The ConditionCommon library defines the following functions for testing the clinical status of a condition or an allergy or intolerance. The `is` functions test a single resource, and so are typically used in a `where` clause, while the other functions filter a list of resources:

|Resource|Functions|
|---|---|
|Condition|`.isActive()` (a clinical status of `active`, `recurrence`, or `relapse`), `.isRecurrence()`, `.isRelapse()`, `.isInactive()` (a clinical status of `inactive`, `remission`, or `resolved`), `.isRemission()`, `.isResolved()`, and the list forms `.active()`, `.recurrence()`, `.relapse()`, `.inactive()`, `.remission()`, and `.resolved()`|
|AllergyIntolerance|`.isActive()`, `.isInactive()` (a clinical status of `inactive` or `resolved`), `.isResolved()`, and the list forms `.active()`, `.inactive()`, and `.resolved()`|
{: .grid}

```cql
define "Active Diabetes Conditions":
  [Condition: "Diabetes"] C
    where C.isActive()
```

Note that the `clinicalStatus` element represents the _current_ status of the record. In logic that is evaluated retrospectively, such as a quality measure, the logic is evaluated on the data that exists at the time of evaluation, so a condition that was active during the period of interest may no longer be active when the logic is evaluated. Where the question is whether a condition was present during a period, rather than whether it is currently active, logic should use the prevalence or relevant period of the condition instead (see [Onset, Abatement, and Prevalence Period](#onset-abatement-and-prevalence-period)).

### Verification Status
{: #verification-status}

The `verificationStatus` element represents the certainty of the condition, or of the allergy or intolerance. For most uses, when the intent of the logic is to find positive evidence of a condition, the resources with a verification status of `refuted` or `entered-in-error` should be excluded. The ConditionCommon library defines the `isVerified()` function for this purpose, which returns true if the resource either has no verification status, or has a verification status that does not negate it:

|Resource|isVerified()|Other functions|
|---|---|---|
|Condition|No verification status, or `confirmed`, `unconfirmed`, `provisional`, or `differential`|`.isConfirmed()`, `.isUnconfirmed()`, `.isProvisional()`, `.isDifferential()`, `.isRefuted()`|
|AllergyIntolerance|No verification status, or `confirmed` or `unconfirmed`|`.isConfirmed()`, `.isUnconfirmed()`, `.isRefuted()`|
{: .grid}

Each of these functions also has a list form without the `is` prefix (e.g. `.verified()`, `.confirmed()`), which filters a list of resources:

```cql
define "Verified Diabetes Conditions":
  [Condition: "Diabetes"] C
    where C.isVerified()

define "Confirmed Diabetes Conditions":
  ([Condition: "Diabetes"]).confirmed()
```

### Onset, Abatement, and Prevalence Period
{: #onset-abatement-and-prevalence-period}

The `onset` and `abatement` elements of Condition are choices of several types (`dateTime`, `Age`, `Period`, `Range`, and `string`), allowing systems flexibility in how this information is represented (see [Choices](patterns.html#choices)). AllergyIntolerance has an `onset` element of the same types, and represents abatement using either the `lastOccurrence` element, or the [resolutionAge]({{site.data.fhir.ver.ext}}/StructureDefinition-allergyintolerance-resolutionAge.html) and [abatement]({{site.data.fhir.ver.ext}}/StructureDefinition-allergyintolerance-abatement.html) extensions. The ConditionCommon library defines the following functions to normalize this information:

* `.abatementInterval()`: Returns the abatement of the condition (or of the allergy or intolerance, considering the `abatement` and `resolutionAge` extensions) as an `Interval<DateTime>`
* `.prevalencePeriod()`: Returns the period during which the condition (or allergy or intolerance) was present, from the start of the onset through the end of the abatement
* `.abatement()` and `.resolutionAge()`: Return the values of the AllergyIntolerance `abatement` and `resolutionAge` extensions

The `onset` element (and its conversion to an interval using the FHIRCommon `toInterval()` function) can be used directly where only the onset is relevant:

```cql
define "Diabetes Onset Within The Last Year":
  [Condition: "Diabetes"] C
    where start of C.onset.toInterval() 1 year or less on or before Today()

define "Diabetes During Measurement Period":
  [Condition: "Diabetes"] C
    where C.isVerified()
      and C.prevalencePeriod() overlaps "Measurement Period"
```

Note the following about the boundaries of the prevalence period:

* A record with no onset has a closed null starting boundary, and so is treated as present from the beginning of time.
* The ending boundary depends on the clinical status, as determined by the `isActive()` function. If the record is active, the interval is closed at the end with no ending value, and so is treated as ongoing, regardless of any abatement. If the record is not active, the interval ends at the end of the abatement, if known. A record that is not active and has no abatement has an unknown (open null) ending boundary, so comparisons such as `overlaps "Measurement Period"` may result in `null`, rather than `true`. Because `isActive()` is false when there is no clinical status, this is particularly relevant for encounter diagnoses, which often have no clinical status.

> NOTE: The `prevalenceInterval()` function, which constructed a similar interval, is deprecated in favor of `prevalencePeriod()`.

For AllergyIntolerance, note that the `lastOccurrence` element is the date and time of the last known occurrence of a reaction, not the end of the period during which the allergy or intolerance was present, and so should not be used as the end of a prevalence period.

### Diagnosis Date and Relevant Period
{: #diagnosis-date-and-relevant-period}

There is no single element of Condition that represents the date of diagnosis. Depending on the system, it may be represented by the onset, by the [assertedDate]({{site.data.fhir.ver.ext}}/StructureDefinition-condition-assertedDate.html) extension, or by the `recordedDate` element. The same is true of AllergyIntolerance, which uses the same assertedDate extension (the AllergyIntolerance-specific allergyintolerance-assertedDate extension is deprecated in favor of it). The ConditionCommon library defines the following functions for Condition and AllergyIntolerance:

* `.assertedDate()`: Returns the value of the assertedDate extension, if present
* `.relevantDate()`: Returns the first available of the start of the onset, the asserted date, and the recorded date
* `.relevantPeriod()`: Returns the period from the `relevantDate()` through the end of the abatement, with the same boundary semantics as `prevalencePeriod()`
* `.authorDateTime()`: Returns the `recordedDate` (see [Temporal Accessors](patterns.html#temporal-accessors))

The result of `relevantDate()` is not necessarily the clinically documented onset, but it is a useful approximation where onset is not consistently recorded. The `relevantPeriod()` function can be used wherever `prevalencePeriod()` is used, noting that:

* `prevalencePeriod()` is appropriate when the logic should consider _only_ the clinically recorded onset when determining whether a condition is present
* `relevantPeriod()` is appropriate when the logic should _preferentially_ consider the clinically recorded onset, but fall back to the asserted date, and then the recorded date

```cql
define "Diabetes Relevant During Measurement Period":
  [Condition: "Diabetes"] C
    where C.isVerified()
      and C.relevantPeriod() overlaps "Measurement Period"
```

The ConditionCommon library also defines a `.mostRecent()` function for a list of conditions, which returns the most recent condition by `recordedDate` (see [Most Recent Functions](conventions.html#most-recent-functions)).

### History of a Condition
{: #history-of-a-condition}

To determine whether a patient has ever had a condition, logic can consider all the conditions with the relevant codes, typically excluding those that have been refuted or entered in error:

```cql
define "History Of Diabetes":
  exists ([Condition: "Diabetes"] C where C.isVerified())
```

To determine whether a patient has had a condition within a given time frame, use the prevalence or relevant period:

```cql
define "COVID In The Last 3 Months":
  exists (
    [Condition: "COVID-19"] C
      where C.isVerified()
        and C.relevantPeriod() overlaps Interval[Today() - 3 months, Today()]
  )
```

When determining the history of a condition, consider:

* **Timing:** What the look-back period is, and how the timing of the diagnosis relates to it
* **Status vs prevalence:** Whether to use the current clinical status, or the prevalence period, particularly for conditions that are unlikely to resolve
* **Verification:** Whether and how stringently to test the verification status
* **Which date:** Whether the onset, the asserted date, or the recorded date best represents the start of the condition (see [Diagnosis Date and Relevant Period](#diagnosis-date-and-relevant-period))

Where claim information is available, it may also be used as evidence of a history of a condition (see [Claim Patterns](patterns-claims.html)). To determine whether a patient had a diagnosis during, or at the time of, a particular encounter, see [Evidence of a Diagnosis During an Encounter](patterns-encounter.html#evidence-of-a-diagnosis-during-an-encounter). Whether a diagnosis is the principal diagnosis of an encounter is represented on the Encounter, rather than the Condition (see [Encounter Diagnoses](patterns-encounter.html#encounter-diagnoses)).

### Allergies and Intolerances
{: #allergies-and-intolerances}

The AllergyIntolerance resource represents a propensity of the patient to an adverse reaction to a substance, distinguished by the `type` element as either an allergy or an intolerance, and characterized by the `category` element (`food`, `medication`, `environment`, or `biologic`) and the `criticality` element. These elements are `code` elements with required bindings, and so can be compared to the code values directly (see [code](patterns.html#code)):

```cql
define "Active Food Allergies":
  [AllergyIntolerance] A
    where A.isActive()
      and A.isVerified()
      and A.type = 'allergy'
      and exists (A.category C where C = 'food')

define "Active Allergy To Statins":
  [AllergyIntolerance: "Statin Allergen"] A
    where A.isActive()
      and A.isVerified()
```

As with conditions, the clinical status of an allergy or intolerance is its current status. Because many systems do not record the onset or abatement of an allergy or intolerance, the clinical status may be the most reliable indicator, even for retrospective uses, particularly for allergies and intolerances that are not expected to resolve. Where onset and abatement information is available, the `prevalencePeriod()` and `relevantPeriod()` functions can be used, as for conditions:

```cql
define "Egg Allergy During Measurement Period":
  [AllergyIntolerance: "Egg Allergen"] A
    where A.isVerified()
      and A.relevantPeriod() overlaps "Measurement Period"
```

An assertion that the patient has no known allergies is typically represented as an AllergyIntolerance with a code indicating that there are no known allergies (for example, the SNOMED CT code `716186003` _No known allergy (situation)_). Logic that relies on such an assertion should consider its clinical and verification status, and realm-specific implementation guides may establish additional conventions for this representation (for example, to distinguish an assertion that was confirmed with the patient from one that was not).
