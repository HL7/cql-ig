{:toc}

{: #patterns-claims}

This topic provides patterns for using claim information in CQL. FHIR uses the [Claim](https://hl7.org/fhir/R4/claim.html) resource for provider-submitted billing information, and the [ExplanationOfBenefit](https://hl7.org/fhir/R4/explanationofbenefit.html) resource for the payer-adjudicated response. Logic reaches into these resources for billing-related information that is not reliably available in the clinical record, such as which diagnosis was principal, which procedure was primary, and whether a diagnosis was present on admission. For background, see the [Financial module](https://hl7.org/fhir/R4/financial-module.html) in the base FHIR specification.

The patterns in this topic are built on two libraries, which content IGs can use by including them:

* [ClaimCommon](Library-ClaimCommon.html) defines status, use, and type functions for Claim and ExplanationOfBenefit, type functions for claim diagnoses and procedures, and status functions for Coverage.
* [ClaimElements](Library-ClaimElements.html) unfolds the items, diagnoses, and procedures of a Claim into flat elements, and defines a function to relate claim information to an encounter.

The examples also use functions defined in the [FHIRCommon](Library-FHIRCommon.html) library, and the Encounter functions defined in the [EncounterCommon](Library-EncounterCommon.html) library (see [Encounter Patterns](patterns-encounter.html)):

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.EncounterCommon version '3.0.0' called EncounterCommon
include hl7.fhir.uv.cql.ClaimCommon version '3.0.0' called ClaimCommon
include hl7.fhir.uv.cql.ClaimElements version '3.0.0' called ClaimElements
```

|Quick Reference||
|---|---|
|Libraries|[EncounterCommon](Library-EncounterCommon.html), [ClaimCommon](Library-ClaimCommon.html), [ClaimElements](Library-ClaimElements.html), [FHIRCommon](Library-FHIRCommon.html), using the subset of the [standard include block](patterns.html#standard-include-block) shown above|
|Main functions|ClaimCommon: the status, use, and type functions listed in [Claim Status, Use, and Type](#claim-status-use-and-type), `isPrincipalDiagnosis()`, `isPrimaryProcedure()`; ClaimElements: `"Claim Item"`, `"Claim Item Diagnosis"`, `"Claim Item Procedure"`, `"Claim Encounter Item"`, `isRelatedTo()`; EncounterCommon: `isDiagnosisFor()`, `relevantPeriod()`; FHIRCommon: `toInterval()`, `references()`|
|See also|[Patterns](patterns.html) (including the [Roadmap](patterns.html#roadmap)), [Conventions](conventions.html), [Library Reference](reference.html#shared-library-index)|
{: .grid}

> NOTE: Many aspects of claims are defined by realm-specific implementation guides rather than the base specification, such as the institutional claim subtypes used to distinguish inpatient from outpatient institutional claims, the supporting information categories used for discharge status and point of origin, and the code systems used for present-on-admission indicators. These libraries cover only the universal aspects; see the relevant realm-specific implementation guides for the rest.

### Clinical Versus Billing Representations
{: #clinical-versus-billing-representations}

Many facts about a patient's care can be found in both the clinical record and the billing record. For example, a diagnosis may be recorded as a Condition (on the problem list, or referenced as an encounter diagnosis), and as a diagnosis on a Claim; and a procedure may be recorded as a Procedure, and as a procedure or item on a Claim. The two representations serve different purposes, and are not interchangeable:

* **Claim information is coded for billing.** Claim diagnoses and procedures are typically coded by trained coders after the encounter, using the code systems required for billing, and identify billing-specific facts that the clinical record usually does not, such as the principal diagnosis, the primary procedure, and whether a diagnosis was present on admission. Where the intent of the logic depends on these facts, claim information is usually preferred.
* **Clinical information is more timely and more complete clinically.** Claims are created after the care is provided, may be adjusted, cancelled, or resubmitted, and include only what is billed, so they may be unavailable for recent care, and may omit clinically relevant information that does not affect billing.
* **The source of the claim matters.** Claims provided by a payer may not reference encounters or other clinical resources, and so must be related to clinical information by date (see [Relating Claim Information to an Encounter](#relating-claim-information-to-an-encounter)).

Where the intent of the logic allows either representation, a common pattern is to use the claim information for an encounter when it is available, and to fall back to the clinical information for encounters without a related claim:

```cql
define "Encounters With Heart Failure Diagnosis":
  [Encounter] E
    where exists (
        ClaimElements."Claim Item Diagnosis" D
          where D.isRelatedTo(E)
            and D.diagnosis in "Heart Failure"
      )
      or (
        not exists (ClaimElements."Claim Encounter Item" I where I.encounter.references(E))
          and exists ([Condition: "Heart Failure"] C where C.isDiagnosisFor(E))
      )
```

This example uses the EncounterCommon `isDiagnosisFor()` function (see [Encounter Patterns](patterns-encounter.html)). Note that the fallback considers only claim items that reference the encounter directly, so an encounter whose claims are related only by date would use both representations. Logic using this pattern should consider how claims are related to encounters in the data it will be used with, and whether a claim that does not include the diagnosis should take precedence over a clinical record that does.

### Claim Status, Use, and Type
{: #claim-status-use-and-type}

The `ClaimCommon` library defines status, use, and type functions for Claim and ExplanationOfBenefit, following the [item-level and list-level conventions](conventions.html#item-level-and-list-level-functions): an `is` prefixed predicate over a single resource and, for the commonly filtered values, an unprefixed form that filters a list:

| Aspect | Functions |
|----|----|
| Status | `isActive()`, `isCancelled()`, `isDraft()`, `isEnteredInError()`, and the list form `active()` |
| Use | `isClaim()`, `isPreauthorization()`, `isPredetermination()`, and the list form `claims()` |
| Type | `isInstitutional()`, `isProfessional()`, `isPharmacy()`, `isOral()`, `isVision()`, and the list forms `institutional()`, `professional()` |
{: .grid}

Each function is defined for both Claim and ExplanationOfBenefit. Note that the two resources do not share a status code system, though the codes in each are the same.

In most cases, logic should consider only active claims that are requests for adjudication (a use of `claim`), rather than preauthorizations or predeterminations:

```cql
define "Active Claims":
  [Claim] C
    where C.isActive()
      and C.isClaim()
```

No aggregate function is defined for recurring combinations of status, use, and type, such as an active claim with a use of claim of an institutional or professional type, because naming one requires agreement on what it means. Compose the individual predicates instead:

```cql
define "Active Institutional Or Professional Claims":
  [Claim] C
    where C.isActive()
      and C.isClaim()
      and (C.isInstitutional() or C.isProfessional())
```

### Institutional and Professional Claims
{: #institutional-and-professional-claims}

The `type` element of a claim distinguishes institutional claims, submitted by hospitals and other facilities for both inpatient and outpatient services, from professional claims, submitted by physicians and other practitioners for their services. The two often describe the same encounter from different perspectives: a hospital stay may result in an institutional claim from the hospital, and professional claims from each of the practitioners involved.

```cql
define "Institutional Claims":
  [Claim] C
    where C.isActive()
      and C.isClaim()
      and C.isInstitutional()
```

Distinguishing inpatient from outpatient institutional claims uses the `subType` element, which has no universal value set; realm-specific implementation guides define the codes to use.

### Claim Elements
{: #claim-elements}

A claim relates to an encounter through its items, and carries diagnoses and procedures in parallel lists keyed by sequence:

| Element | Used for |
|----|----|
| `Claim.item.encounter` | Relating a claim item to an encounter |
| `Claim.item.serviced[x]` | The date or period the item's service was provided |
| `Claim.item.diagnosisSequence` / `Claim.item.procedureSequence` | Selecting the diagnoses and procedures that apply to the item |
| `Claim.diagnosis.diagnosis[x]` | The diagnosis itself, as a code or a reference to a Condition |
| `Claim.diagnosis.sequence` | Matching a diagnosis to an item's `diagnosisSequence` |
| `Claim.diagnosis.type` | Identifying the principal, admitting, or discharge diagnosis |
| `Claim.diagnosis.onAdmission` | Whether the diagnosis was present on admission |
| `Claim.procedure.procedure[x]` | The procedure itself, as a code or a reference to a Procedure |
| `Claim.procedure.sequence` / `Claim.procedure.type` | Matching a procedure to an item, and identifying the primary procedure |
| `Claim.billablePeriod` | The period for which charges are being submitted |
{: .grid}

Navigating that structure directly is verbose, so the `ClaimElements` library flattens it. Each definition considers only active claims with a use of claim, and returns a flat element carrying the claim-level context alongside the item, diagnosis, or procedure, so that logic filters rather than traverses:

| Definition | Returns |
|----|----|
| `Claim Item` | One element per claim item, carrying the claim it came from in a `claim` element, and the item's service details |
| `Claim Encounter Item` | The same, with one element for each encounter an item references; an item that references no encounter is not included |
| `Claim Diagnosis` | One element per claim diagnosis, with its sequence, type, and present-on-admission indicator |
| `Claim Item Diagnosis` | Each item joined to the diagnoses its `diagnosisSequence` selects |
| `Claim Procedure` | One element per claim procedure, with its sequence, type, and date |
| `Claim Item Procedure` | Each item joined to the procedures its `procedureSequence` selects |
{: .grid}

In each item-based element, `serviced` is an `Interval<DateTime>`: `Claim.item.serviced[x]` is a date or a period, and a date becomes a day-precision interval that starts and ends on that date. So elements can be compared directly, as in `D.serviced during E.period`.

Because each element carries the claim it came from in its `claim` element (and the id of that claim in its `claimId` element), the ClaimCommon functions apply to those elements as well, as in `D.claim.isInstitutional()`.

> NOTE: `Claim.diagnosis.diagnosis[x]` and `Claim.procedure.procedure[x]` are choices of a CodeableConcept or a Reference, so logic should handle both if there is an expectation that both will be present in the source data.

### Relating Claim Information to an Encounter
{: #relating-claim-information-to-an-encounter}

There are multiple ways that claim item information can be related to an encounter:

1. by direct encounter reference, using the `encounter` element
2. temporally, using the `serviced` element
3. temporally, using the `claim.billablePeriod` element

```cql
define "Encounters With Claim Item Diagnosis By Reference":
  [Encounter] E
    with ClaimElements."Claim Item Diagnosis" D
      such that D.encounter.references(E)
```

```cql
define "Encounters With Claim Item Diagnosis By Serviced Date":
  [Encounter] E
    with ClaimElements."Claim Item Diagnosis" D
      such that D.serviced during E.period
```

```cql
define "Encounters With Claim Item Diagnosis By Billable Period":
  [Encounter] E
    with ClaimElements."Claim Item Diagnosis" D
      such that D.claim.billablePeriod during E.period
```

Authors may need to use more than one method, depending on the likelihood of the information being available (claims sourced from a payer may not have a direct encounter reference, for example). The most comprehensive approach allows any of the three, and the `isRelatedTo()` function in ClaimElements captures that combination for `Claim Item Diagnosis` elements:

```cql
define "Encounters With Related Claim Item Diagnosis":
  [Encounter] E
    with ClaimElements."Claim Item Diagnosis" D
      such that D.isRelatedTo(E)
```

`isRelatedTo()` returns false only if all three tests are false. The reference test is never null, but either date test is null when its interval is missing (no `serviced` element, no billable period, or an encounter with no period) or can't be compared at the precision given, such as a `serviced` date on the day the encounter starts. If none of the tests is true and either date test is null, the result is null. As with any CQL expression, the null is propagated rather than treated as false, so `not D.isRelatedTo(E)` is null too. Such an element is neither included as related nor counted as unrelated, which matters when the function is negated.

For `Claim Item Procedure` elements, compose the tests as in the examples above.

### Diagnoses on Claims
{: #diagnoses-on-claims}

The `Claim Item Diagnosis` element can be used to look for a diagnosis on any claim related to a given encounter:

```cql
define "Encounters With Asthma Claim Diagnosis":
  [Encounter] E
    with ClaimElements."Claim Item Diagnosis" D
      such that D.isRelatedTo(E)
        and D.diagnosis in "Asthma"
```

or for a history of a condition, regardless of encounter:

```cql
define "History Of Asthma From Claims":
  ClaimElements."Claim Item Diagnosis" D
    where D.diagnosis in "Asthma"
```

A principal diagnosis is the condition chiefly responsible for the encounter. On a claim it is identified by `diagnosis.type` including the `principal` code, which the ClaimCommon `isPrincipalDiagnosis()` function tests for (with `isAdmittingDiagnosis()` and `isDischargeDiagnosis()` for the admitting and discharge diagnoses):

```cql
define "Encounters With Principal Diagnosis Of Asthma":
  [Encounter] E
    with ClaimElements."Claim Item Diagnosis" D
      such that D.isRelatedTo(E)
        and D.diagnosis in "Asthma"
        and D.diagnosisType.isPrincipalDiagnosis()
```

Whether a diagnosis was present on admission is recorded on the claim diagnosis in the `onAdmission` element, which `Claim Item Diagnosis` carries as `onAdmission`. The code system for present-on-admission indicators is realm-specific, so test it against a value set defined for the realm:

```cql
define "Encounters With Asthma Present On Admission":
  [Encounter] E
    with ClaimElements."Claim Item Diagnosis" D
      such that D.isRelatedTo(E)
        and D.diagnosis in "Asthma"
        and D.onAdmission in "Present On Admission"
```

> NOTE: There are multiple reasons that a present-on-admission indicator may not be present for a given diagnosis on a claim, such as the diagnosis being exempt from reporting, or the claim being for an encounter in a setting where reporting is not required. Logic should account for a missing indicator as appropriate to its intent.

### Procedures on Claims
{: #procedures-on-claims}

The `Claim Item Procedure` element can be used to look for a procedure on a claim related to an encounter. The primary procedure is identified by `procedure.type` including the `primary` code, which the ClaimCommon `isPrimaryProcedure()` function tests for (with `isSecondaryProcedure()` for a secondary procedure):

```cql
define "Encounters With Primary Colonoscopy":
  [Encounter] E
    with ClaimElements."Claim Item Procedure" P
      such that (
        P.encounter.references(E)
          or P.serviced during E.period
          or P.claim.billablePeriod during E.period
      )
        and P.procedure in "Colonoscopy"
        and P.procedureType.isPrimaryProcedure()
```

> NOTE: The procedure type code system defines a `primary` code, but no `principal` code, though the term _principal procedure_ is often encountered as well. The concept is the same.

Procedures and other services are also identified by the `productOrService` element of each claim item, which typically carries the billing code for the service (as opposed to the procedure code of a `Claim.procedure`, which is typically used for institutional claims). The `Claim Item` element can be used to look for a billed service related to an encounter:

```cql
define "Encounters With Colonoscopy Billed":
  [Encounter] E
    with ClaimElements."Claim Item" I
      such that (
        I.encounter.references(E)
          or I.serviced during E.period
      )
        and I.productOrService in "Colonoscopy"
```

Where a procedure may be represented either way, logic should consider both the claim procedures and the claim items, with value sets that include the codes expected in each.

### Coverage
{: #coverage}

The [Coverage](https://hl7.org/fhir/R4/coverage.html) resource represents the insurance or other payment arrangement for a patient's care, and is used by logic that depends on the payer, or on whether the patient was covered at a particular time. The ClaimCommon library defines the following functions for Coverage:

* `.isActive()` and `.active()`: A status of `active`
* `.isCancelled()`, `.isDraft()`, and `.isEnteredInError()`: A status of `cancelled`, `draft`, or `entered-in-error`

Note that the status of a coverage indicates whether the coverage record is in force, not whether the coverage applied at a particular time, which is determined by the `period` element. Logic that is concerned with whether a patient was covered during a period, or on the date of a service, should compare the `period` element:

```cql
define "Coverage During Measurement Period":
  [Coverage] C
    where C.isActive()
      and C.period.toInterval() overlaps "Measurement Period"

define "Encounters With Coverage":
  [Encounter] E
    with [Coverage] C
      such that C.isActive()
        and C.period.toInterval() includes E.relevantPeriod()
```

The FHIRCommon `toInterval()` function treats a period with no end as ongoing, so a coverage with no end date is considered to apply from its start onward. The second example uses the EncounterCommon `relevantPeriod()` function (see [Encounter Patterns](patterns-encounter.html)).

Other considerations when using Coverage include:

* **Beneficiary and subscriber:** The `beneficiary` element is the patient who receives the benefit of the coverage, while the `subscriber` is the policy holder, who may be a different person (for example, a parent). In the Patient context, a retrieve of Coverage returns the coverages for which the patient is the beneficiary.
* **Payor:** The `payor` element identifies the issuer of the coverage (typically an Organization, but it may be the patient, or a related person, for self-pay arrangements), and the `type` element classifies the coverage (for example, as a health insurance plan or a public program). The value sets for coverage types are typically defined by realm-specific implementation guides.
* **Order:** A patient may have more than one coverage in force at the same time, and the `order` element indicates the relative order of the coverages for coordination of benefits, where `1` identifies the primary coverage:

```cql
define "Primary Coverage During Measurement Period":
  "Coverage During Measurement Period" C
    where C.order = 1
```
