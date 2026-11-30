{:toc}

{: #patterns-medications}

This topic provides patterns for accessing the FHIR medication resources (MedicationRequest, MedicationAdministration, and MedicationDispense) in CQL, principally the positive and negated forms of ordering, administering, and dispensing a medication, as well as the Immunization and ImmunizationRecommendation resources (see [Immunizations](#immunizations)). For background, see the [Medications module](https://hl7.org/fhir/R4/medications-module.html) in the base FHIR specification.

Two considerations apply throughout. First, `status`, `intent`, and `doNotPerform` are all [modifier elements](patterns.html#modifier-elements) on MedicationRequest, as is `status` on MedicationAdministration and MedicationDispense, so where a profile does not fix them, expressions must account for every value they may take. Second, each of these resources identifies the medication through the `medication` element, which may be a code or a reference; see [Accessing Medications with Terminology](#accessing-medications-with-terminology).

The status, intent, category, and temporal accessor functions used in the examples below are defined in the [MedicationCommon](Library-MedicationCommon.html) library, which content IGs can use by including it, together with the [FHIRCommon](Library-FHIRCommon.html) library:

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.MedicationCommon version '3.0.0' called MedicationCommon
```

|Quick Reference||
|---|---|
|Libraries|[MedicationCommon](Library-MedicationCommon.html), [FHIRCommon](Library-FHIRCommon.html), using the subset of the [standard include block](patterns.html#standard-include-block) shown above|
|Main functions|MedicationCommon: the status, intent, and category functions listed in [Medication Status, Intent, and Category](#medication-status-intent-and-category), `relevantPeriod()`, `mostRecent()`; FHIRCommon: `fulfillmentTasks()`, `notRejected()`, `toInterval()`|
|See also|[Patterns](patterns.html) (including the [Roadmap](patterns.html#roadmap)), [Conventions](conventions.html), [Library Reference](reference.html#shared-library-index)|
{: .grid}

### Accessing Medications with Terminology
{: #accessing-medications-with-terminology}

Each of the medication resources identifies the medication through the `medication` element, which is the primary code path for the retrieve. In FHIR R4, `medication` is a choice of a CodeableConcept or a Reference to a Medication resource. When it is a reference, the code is in the `code` element of the referenced Medication resource, not in the resource being retrieved, so there is no direct path from that resource to the code for a terminology filter to use.

Expressions should filter medication resources with the terminology filter of the retrieve, rather than resolving the referenced Medication in logic. This keeps the medication value sets in the data requirements of the artifact, so a system providing data knows exactly which medications the artifact needs. In turn, the approach relies on the system providing data transforming a medication resource that uses a reference, so that its `medication` element carries the CodeableConcept from the `code` element of the referenced Medication. For example:

```cql
define "Antithrombotic Therapy Orders":
  [MedicationRequest: "Antithrombotic Therapy"] Antithrombotic
    where Antithrombotic.isActive()
      and Antithrombotic.isOrder()
```

`isActive()` and `isOrder()` are defined in MedicationCommon; see [Medication Status, Intent, and Category](#medication-status-intent-and-category). The patterns in this topic all access medications this way. Note also that the `medication` element may specify the medication with a value set rather than a code, using the `codeOptions` extension; see [Activity Extent](patterns.html#activity-extent).

### Medication Status, Intent, and Category
{: #medication-status-intent-and-category}

The `MedicationCommon` library defines status, intent, category, and selection functions for the medication resources, following the [item-level and list-level conventions](conventions.html#item-level-and-list-level-functions): an `is` prefixed predicate over a single resource and, for the commonly filtered values, an unprefixed form that filters a list:

| Resource | Functions |
|----|----|
| MedicationRequest status | `isActive()`, `isOnHold()`, `isCompleted()`, `isCancelled()`, `isStopped()`, `isDraft()`, `isEnteredInError()`, and the list forms `active()`, `onHold()`, `completed()` |
| MedicationRequest intent | `isOrder()`, `isPlan()`, `isProposal()`, and `isOrderIntent()` for any of the order intents, with the list form `orderIntent()` |
| MedicationRequest category | `hasCategory()`, `isInpatient()`, `isOutpatient()`, `isCommunity()`, `isDischarge()`, and the list forms `inpatient()`, `outpatient()`, `community()`, `discharge()` |
| MedicationRequest selection | `mostRecent()`, the request in a list with the latest `authoredOn` |
| MedicationRequest temporal accessor | `authorDateTime()`, the `authoredOn` element (see [Temporal Accessors](patterns.html#temporal-accessors)) |
| MedicationAdministration status | `isCompleted()`, `isInProgress()`, `isOnHold()`, `isStopped()`, `isNotDone()`, `isEnteredInError()`, and the list form `completed()` |
| MedicationAdministration category | `hasCategory()`, `isInpatient()`, `isOutpatient()`, `isCommunity()`, and the list forms `inpatient()`, `outpatient()`, `community()` |
| MedicationDispense status | `isCompleted()`, `isInProgress()`, `isPreparation()`, `isOnHold()`, `isCancelled()`, `isStopped()`, `isDeclined()`, `isEnteredInError()`, and the list form `completed()` |
| Immunization status | `isCompleted()`, `isNotDone()`, `isEnteredInError()`, and the list form `completed()` |
| Immunization temporal accessors | `relevantPeriod()`, the `occurrence` element as an interval, and `authorDateTime()`, the `recorded` element |
{: .grid}

`isOrderIntent()` covers `order`, `original-order`, `reflex-order`, `filler-order`, and `instance-order`; it distinguishes an actual order from a proposal, plan, or option.

The category functions use the [medicationrequest-category](https://terminology.hl7.org/CodeSystem-medicationrequest-category.html) and [medication-admin-category](https://terminology.hl7.org/CodeSystem-medication-admin-category.html) code systems respectively. The two are distinct, so the MedicationRequest `inpatient` code does not match a MedicationAdministration category, and MedicationAdministration has no `discharge` category. `MedicationRequest.category` is a list, and a request has a category if any of its categories matches; `MedicationAdministration.category` has at most one value. `mostRecent()` sorts by `authoredOn`, so a request with no `authoredOn` is only returned if none of the requests has one.

> NOTE: No aggregate functions are defined for recurring combinations of statuses, such as `active` or `completed` for a request that is in force or was filled, or `in-progress`, `completed`, or `on-hold` for a positive dispensing event, because naming them requires agreement on what they mean. The examples below compose the individual predicates instead.

### Medication Ordered
{: #medication-ordered}

A MedicationRequest represents medication proposals, plans, and orders:

```cql
define "Antithrombotic Therapy At Discharge":
  (
    [MedicationRequest: "Antithrombotic Therapy"] Antithrombotic
      where (Antithrombotic.isCommunity() or Antithrombotic.isDischarge())
        and (Antithrombotic.isActive() or Antithrombotic.isCompleted())
        and Antithrombotic.isOrder()
        and Antithrombotic.doNotPerform is not true
  ).notRejected()
```

Here `active` and `completed` identify active or filled prescriptions. The FHIRCommon `notRejected()` function excludes requests that have been rejected, because a rejected proposal may be recorded against any request; see [Rejected Requests](patterns.html#rejected-requests). Because `doNotPerform` is a modifier element, the expression must ensure the request is not a prohibition.

### Medication Not Ordered
{: #medication-not-ordered}

A MedicationRequest with a `doNotPerform` of `true` documents that a medication or class of medications should not be ordered, together with the reason; see [Prohibited Activities](patterns.html#prohibited-activities):

```cql
define "Antithrombotic Therapy Prohibited For Reason":
  [MedicationRequest: "Antithrombotic Therapy"] NoAntithrombotic
    where NoAntithrombotic.doNotPerform is true
      and NoAntithrombotic.reasonCode in "Medical Reason"
      and (NoAntithrombotic.isCommunity() or NoAntithrombotic.isDischarge())
      and (NoAntithrombotic.isActive() or NoAntithrombotic.isCompleted())
      and NoAntithrombotic.isOrder()
```

A prohibition is a different statement from the rejection of a proposal, which uses a Task with a status of `rejected` against the positive request:

```cql
define "Antithrombotic Therapy Rejected For Reason":
  [MedicationRequest: "Antithrombotic Therapy"] Antithrombotic
    where Antithrombotic.isActive()
      and Antithrombotic.doNotPerform is not true
      and exists (
        (Antithrombotic.fulfillmentTasks()) T
          where T.status = 'rejected'
            and T.statusReason in "Medical Reason"
      )
```

The FHIRCommon `fulfillmentTasks()` function returns the fulfillment Tasks for the request, whether separate or contained; where the reason for the rejection is not needed, the `isRejected()` function can be used instead.

Where the intent of the artifact accepts either, the two can be combined, and the same approach can be extended to the other negated forms:

```cql
define "Antithrombotic Therapy Not Provided For Reason":
  exists "Antithrombotic Therapy Prohibited For Reason"
    or exists "Antithrombotic Therapy Rejected For Reason"
    or exists "Antithrombotic Therapy Not Administered For Reason"
    or exists "Antithrombotic Therapy Not Dispensed For Reason"
```

### Medication Administered
{: #medication-administered}

A MedicationAdministration represents the administration of a medication to a patient. Because `status` is a modifier element, it must be tested:

```cql
define "Antithrombotic Therapy Administered":
  [MedicationAdministration: "Antithrombotic Therapy"] Antithrombotic
    where Antithrombotic.isCompleted()
      and Antithrombotic.isInpatient()
```

`isInpatient()` here is the MedicationAdministration overload, which tests for the `inpatient` code from the medication-admin-category code system, not the medicationrequest-category code system.

### Medication Not Administered
{: #medication-not-administered}

A MedicationAdministration with a status of `not-done` documents that an administration did not occur, together with the reason; see [Negation Rationale](patterns.html#negation-rationale):

```cql
define "Antithrombotic Therapy Not Administered For Reason":
  [MedicationAdministration: "Antithrombotic Therapy"] NotAdministered
    where NotAdministered.isNotDone()
      and NotAdministered.statusReason in "Medical Reason"
      and NotAdministered.isInpatient()
```

### Medication Dispensed
{: #medication-dispensed}

A MedicationDispense represents the fulfillment of a medication request, in either a hospital or a community pharmacy. Because `status` is a modifier element, it must be tested:

```cql
define "Antithrombotic Therapy Dispensed":
  [MedicationDispense: "Antithrombotic Therapy"] Dispensed
    where Dispensed.isInProgress()
      or Dispensed.isCompleted()
      or Dispensed.isOnHold()
```

The `in-progress`, `completed`, and `on-hold` statuses together identify any positive dispensing event.

### Medication Not Dispensed
{: #medication-not-dispensed}

A MedicationDispense with a status of `declined` documents that a dispense did not occur, together with the reason:

```cql
define "Antithrombotic Therapy Not Dispensed For Reason":
  [MedicationDispense: "Antithrombotic Therapy"] NotDispensed
    where NotDispensed.isDeclined()
      and NotDispensed.statusReason as CodeableConcept in "Medical Reason"
```

Because `statusReason` on MedicationDispense is a choice of a CodeableConcept or a Reference, the expression casts it to a CodeableConcept for the membership test.

### Medication in Use
{: #medication-in-use}

Beyond medications ordered at discharge or administered in a facility, an artifact may need the medications a patient is currently using, including those not prescribed by a provider:

```cql
define "Antithrombotic Therapy Active":
  [MedicationRequest: "Antithrombotic Therapy"] Antithrombotic
    where Antithrombotic.isActive()
      and Antithrombotic.doNotPerform is not true
```

Where the intent of the artifact requires an actual order, rather than a proposal or plan, add `and Antithrombotic.isOrderIntent()`. Depending on the implementation guides in use, medications in use may also be represented with the MedicationStatement resource.

### Immunizations
{: #immunizations}

The [Immunization](https://hl7.org/fhir/R4/immunization.html) resource records the administration of a vaccine to a patient, or a record of a vaccine administration reported by the patient or another source, and identifies the vaccine with the `vaccineCode` element, which is the primary code path for the retrieve. The `status` element is a [modifier element](patterns.html#modifier-elements), with the values `completed`, `not-done`, and `entered-in-error`.

> NOTE: The Immunization `relevantPeriod()` and `authorDateTime()` functions, and the MedicationRequest `authorDateTime()` function, were defined in FHIRCommon in previous versions of this implementation guide, and are now defined in MedicationCommon.

#### Immunization Performed
{: #immunization-performed}

An immunization with a status of `completed` documents that the vaccine was given. Note that a completed immunization may still be _subpotent_, meaning that the dose does not count towards immunity (for example, because only a partial dose was given, or the vaccine was not stored correctly), as indicated by the `isSubpotent` element, so logic that is concerned with whether a patient is immunized should exclude subpotent doses:

```cql
define "Influenza Immunizations":
  [Immunization: "Influenza Vaccine"] I
    where I.isCompleted()
      and I.isSubpotent is not true
      and I.relevantPeriod() during "Measurement Period"
```

As with `doNotPerform`, systems commonly omit the `isSubpotent` element unless it is true, so the test should be `isSubpotent is not true`.

Depending on the system and workflow, the administration of a vaccine may be recorded using the Immunization resource, the MedicationAdministration resource, or both, so logic may need to consider both resources. Note that the vaccine may be identified using different code systems in each (for example, CVX for Immunization, and RxNorm for MedicationAdministration), so the value sets used should include the codes expected in each:

```cql
define "Influenza Vaccine Administered":
  exists "Influenza Immunizations"
    or exists (
      [MedicationAdministration: "Influenza Vaccine"] A
        where A.isCompleted()
          and A.effective.toInterval() during "Measurement Period"
    )
```

#### Immunization Not Done
{: #immunization-not-done}

An immunization with a status of `not-done` documents that a vaccine was not given, together with the reason, in the `statusReason` element; see [Negation Rationale](patterns.html#negation-rationale):

```cql
define "Influenza Immunization Not Given":
  [Immunization: "Influenza Vaccine"] I
    where I.isNotDone()
      and I.statusReason in "Patient Refusal"
```

Where the immunization documents that any of a class of vaccines was not given, the `vaccineCode` element may specify the class with a value set, using the `codeOptions` extension; see [Activity Extent](patterns.html#activity-extent).

#### Immunization Recommendations
{: #immunization-recommendations}

The [ImmunizationRecommendation](https://hl7.org/fhir/R4/immunizationrecommendation.html) resource records the recommendations for a patient's immunizations, typically produced by a forecasting system, with each recommendation identifying the vaccine (or the target disease), the status of the recommendation (such as `due` or `overdue`), and the relevant dates. Because the vaccine is identified within the repeating `recommendation` element, the resource has no primary code path, and the recommendations must be filtered in the logic, rather than with the terminology filter of the retrieve (see [Resources Without a Primary Code Path](patterns-service.html#resources-without-a-primary-code-path)):

```cql
define "Influenza Immunization Recommendations":
  [ImmunizationRecommendation] R
    where exists (
      R.recommendation Recommendation
        where exists (Recommendation.vaccineCode C where C in "Influenza Vaccine")
    )
```
