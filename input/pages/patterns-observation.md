{:toc}

{: #patterns-observation}

This topic provides patterns for accessing observations in CQL, using the FHIR [Observation](https://hl7.org/fhir/R4/observation.html) resource, and the reports that group them, using the [DiagnosticReport](https://hl7.org/fhir/R4/diagnosticreport.html) resource. The Observation resource supports a wide variety of information, including vital signs, laboratory results, other clinical results, survey and assessment responses, and social history, as simple name and value pairs, as observations with multiple components, and as groupings of related observations.

The functions used in the examples below are defined in the [ObservationCommon](Library-ObservationCommon.html) library, which content IGs can use by including it, together with the [FHIRCommon](Library-FHIRCommon.html) library. One example also uses functions for the Condition resource defined in the [ConditionCommon](Library-ConditionCommon.html) library (see [Information in Multiple Resources](#information-in-multiple-resources)):

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.ObservationCommon version '3.0.0' called ObservationCommon
include hl7.fhir.uv.cql.ConditionCommon version '3.0.0' called ConditionCommon
```

|Quick Reference||
|---|---|
|Libraries|[ObservationCommon](Library-ObservationCommon.html), [ConditionCommon](Library-ConditionCommon.html), [FHIRCommon](Library-FHIRCommon.html), using the subset of the [standard include block](patterns.html#standard-include-block) shown above|
|Main functions|ObservationCommon: `isFinal()`, `isResulted()` and `resulted()`, `isLaboratory()` and the other category predicates, `component()`, `systolic()`, `diastolic()`, `isPositive()` and `positive()`, `relevantPeriod()`, `mostRecent()`, `results()`; ConditionCommon: `isVerified()`, `relevantPeriod()`; FHIRCommon: `references()`|
|See also|[Patterns](patterns.html) (including the [Roadmap](patterns.html#roadmap)), [Conventions](conventions.html), [Library Reference](reference.html#shared-library-index)|
{: .grid}

> NOTE: The Observation category and status functions and code declarations, the Observation `mostRecent()` function, and the Observation and DiagnosticReport temporal accessors were defined in FHIRCommon in previous versions of this implementation guide, and are now defined in ObservationCommon.

### Modifier Elements
{: #observation-modifier-elements}

The Observation resource defines `status` as a [modifier element](patterns.html#modifier-elements). The element is required, with a required binding, and an observation with a status of `entered-in-error` does not represent a valid observation, while one with a status of `registered`, `preliminary`, or `cancelled` may not have a result that can be relied on. Logic should therefore always consider the status of an observation (see [Status](#observation-status)).

The Observation `value` element is also accompanied by a `dataAbsentReason` element, which provides the reason a value is missing (see [Missing Information](patterns.html#missing-information)).

### Status
{: #observation-status}

The ObservationCommon library defines the following functions for testing the status of an observation. The `is` functions test a single observation, while the other functions filter a list of observations:

* `.isResulted()` and `.resulted()`: A status of `final`, `amended`, or `corrected`
* `.isFinal()` and `.final()`: A status of `final`
* `.isAmended()` and `.amended()`: A status of `amended`
* `.isCorrected()` and `.corrected()`: A status of `corrected`

```cql
define "HbA1c Results":
  [Observation: "HbA1c Laboratory Test"] O
    where O.isResulted()
```

Note that preliminary results are not considered resulted. Where preliminary results are in scope for the intent of the logic, the status can be tested directly:

```cql
define "Pap Tests With Results Including Preliminary":
  [Observation: "Pap Test"] O
    where O.value is not null
      and (O.isResulted() or O.status = 'preliminary')
```

### Category
{: #observation-category}

The `category` element classifies the general type of an observation, using codes from the [ObservationCategoryCodes](https://terminology.hl7.org/CodeSystem-observation-category.html) code system. The ObservationCommon library defines code declarations for each category, the `.hasCategory(category)` function, and the following functions, each of which returns true if the observation has the corresponding category:

|Function|Category|
|---|---|
|`.isSocialHistory()`|`social-history`|
|`.isVitalSign()`|`vital-signs`|
|`.isImaging()`|`imaging`|
|`.isLaboratory()`|`laboratory`|
|`.isProcedure()`|`procedure`|
|`.isSurvey()`|`survey`|
|`.isExam()`|`exam`|
|`.isTherapy()`|`therapy`|
|`.isActivity()`|`activity`|
{: .grid}

The `code` element is the primary code path of Observation, so in most cases the code alone identifies the observations of interest, and the category does not need to be tested. Where the category is significant (for example, to distinguish a laboratory result from a point-of-care test with the same code), it can be tested in the retrieve, or using these functions:

```cql
define "Laboratory Glucose Results":
  [Observation: "Glucose Test"] O
    where O.isLaboratory()
      and O.isResulted()
```

Note that a retrieve against a profile that fixes the category or code (for example, a vital signs profile) does not need to test the category or code again, because the retrieve only returns resources that conform to the profile (see [Profile-informed Authoring](patterns.html#profile-informed-authoring)).

### Values
{: #observation-values}

The `value` element of Observation is a choice of several types (`Quantity`, `CodeableConcept`, `string`, `boolean`, `integer`, `Range`, `Ratio`, `SampledData`, `time`, `dateTime`, and `Period`; see [Choices](patterns.html#choices)). The type of value used depends on the kind of observation, and is often indicated by the observation code (for example, by the scale of a LOINC code). Logic should access the value as the type it expects:

```cql
define "HbA1c Greater Than 9 Percent":
  "HbA1c Results" O
    where O.value as Quantity > 9 '%'

define "Positive Pregnancy Status":
  [Observation: "Pregnancy Status"] O
    where O.isResulted()
      and O.value ~ "Pregnant"
```

Quantity comparisons in CQL take the units of the quantities into account, converting between compatible [UCUM](https://ucum.org) units where necessary, and a comparison between quantities with incompatible units results in `null`. Quantities in FHIR that use a unit system other than UCUM, or that have no unit code, may not be comparable, so logic should consider the units in which the values are expected to be recorded (see also [Time-Valued Quantities](patterns.html#time-valued-quantities)).

### Components
{: #observation-components}

Some observations are recorded as a single observation with multiple components, each with its own code and value, such as a blood pressure observation, with systolic and diastolic components. The ObservationCommon library defines the following functions for accessing components:

* `.component(code)`: Returns the component of the observation with the given code
* `.systolic()` and `.diastolic()`: Return the systolic (`8480-6`) and diastolic (`8462-4`) components of a blood pressure observation, as defined by the FHIR [Blood Pressure](https://hl7.org/fhir/R4/bp.html) vital signs profile

```cql
define "Blood Pressure Readings":
  [Observation: "Blood Pressure"] BP
    where BP.isResulted()

define "Elevated Blood Pressure Readings":
  "Blood Pressure Readings" BP
    where BP.systolic().value as Quantity >= 140 'mm[Hg]'
      or BP.diastolic().value as Quantity >= 90 'mm[Hg]'
```

Note that the code of a component is a CodeableConcept, so a component may be coded with more than one code (for example, a LOINC code and a SNOMED CT code), and the functions test for an equivalent code.

### Interpretation
{: #observation-interpretation}

The `interpretation` element provides a categorical assessment of the value of an observation, such as positive, negative, high, or low, typically using codes from the [ObservationInterpretation](https://terminology.hl7.org/CodeSystem-v3-ObservationInterpretation.html) code system. The ObservationCommon library defines the following functions:

* `.hasInterpretation(code)`: Returns true if the observation has an interpretation equivalent to the given code
* `.isPositive()` and `.positive()`: An interpretation of positive (`POS`)
* `.isNegative()` and `.negative()`: An interpretation of negative (`NEG`)

```cql
define "Positive COVID-19 Tests":
  ([Observation: "COVID-19 Test"]).resulted().positive()
```

Note that the interpretation element is optional, and may not be coded as expected, so logic should ensure that the data it will be used with conforms to its expectations. Where the value of the observation is available, testing the value directly is often more reliable than relying on the interpretation.

### Timing
{: #observation-timing}

The `effective` element of Observation is the clinically relevant time of the observation (typically the time the specimen was collected, or the time of the procedure or assessment), and is a choice of `dateTime`, `Period`, `Timing`, and `instant`, whereas the `issued` element is the time the observation was made available. The ObservationCommon library defines the [temporal accessors](patterns.html#temporal-accessors) for Observation:

* `.relevantPeriod()`: The `effective` element, as an interval
* `.authorDateTime()`: The `issued` element

The library also defines a `.mostRecent()` function for a list of observations, which returns the most recently issued observation (see [Most Recent Functions](conventions.html#most-recent-functions)). Where the most recent observation by clinically relevant time is needed instead, sort the observations by their effective time:

```cql
define "Most Recent HbA1c Result":
  Last(
    "HbA1c Results" O
      sort by start of effective.toInterval()
  )

define "HbA1c Results During Measurement Period":
  "HbA1c Results" O
    where O.relevantPeriod() during day of "Measurement Period"
```

#### Specimen Collection Time
{: #specimen-collection-time}

Although the [Specimen](https://hl7.org/fhir/R4/specimen.html) resource defines a `collection.collected[x]` element, specimen information is often not available, and the `effective` element of an observation is documented as the physiologically relevant time, which is usually either the time of the procedure or the time of specimen collection. Where the specimen collection time is significant, logic can use the specimen collection time when it is available, and fall back to the effective time otherwise:

```cql
define "Blood Culture Results With Collection Time":
  [Observation: "Blood Culture"] R
    let specimen: singleton from ([Specimen: "Blood Specimen"] S where R.specimen.references(S))
    return {
      result: R,
      collectionTime: Coalesce(
        start of specimen.collection.collected.toInterval(),
        start of R.effective.toInterval()
      )
    }
```

Because the specimen is looked up for each result, rather than joined with it, results with no matching specimen are retained, and use the effective time.

Note that the type of specimen generally needs to be identified explicitly (using a value set, in this example), because it usually cannot be reliably inferred from the type of test.

### Information in Multiple Resources
{: #information-in-multiple-resources}

Some information may be represented in several ways, depending on the system and workflow. For example, pregnancy may be recorded as an observation of pregnancy status, as a laboratory result, as an encounter diagnosis, or as a problem list item. Logic that needs to establish such information should consider each of the representations likely to be available:

```cql
define "Is Pregnant During Measurement Period":
  exists (
    [Observation: "Pregnancy Status"] O
      where O.isResulted()
        and O.value ~ "Pregnant"
        and O.relevantPeriod() overlaps "Measurement Period"
  )
    or exists (
      [Observation: "Pregnancy Test"] O
        where O.isResulted()
          and O.isPositive()
          and O.relevantPeriod() overlaps "Measurement Period"
    )
    or exists (
      [Condition: "Pregnancy"] C
        where C.isVerified()
          and C.relevantPeriod() overlaps "Measurement Period"
    )
```

The last criterion uses the ConditionCommon `isVerified()` and `relevantPeriod()` functions (see [Condition and Allergy Patterns](patterns-condition.html)). Note that only the Condition resource has a prevalence period, so where the question is whether the information was true throughout a period (rather than at some point during it), only the conditions can answer it.

### Diagnostic Reports
{: #diagnostic-reports}

A DiagnosticReport groups the results of a diagnostic investigation, such as a laboratory panel or an imaging study, together with the interpretation of the results, and references the individual results as observations, using the `result` element. The ObservationCommon library defines the following functions for DiagnosticReport:

* `.isResulted()` and `.resulted()`: A status of `final`, `amended`, `corrected`, or `appended`
* `.results(observations)`: Returns the observations in the given list that are referenced as results of the report
* `.relevantPeriod()`: The `effective` element, as an interval
* `.authorDateTime()`: The `issued` element

```cql
define "Complete Blood Count Reports":
  [DiagnosticReport: "Complete Blood Count"] D
    where D.isResulted()

define "Hemoglobin Results From Complete Blood Count":
  flatten (
    "Complete Blood Count Reports" D
      return D.results([Observation: "Hemoglobin"])
  )
```

As with the encounter diagnosis functions, the observations to consider are given as an argument, so that the logic retrieving them determines the criteria that apply. Note that the results of a report are often also available directly as observations, so logic that is concerned with the result values, rather than with the report, can typically retrieve the observations directly.
