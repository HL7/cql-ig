{:toc}

{: #patterns}

This topic provides general guidance and best-practices for authors building FHIR-based Knowledge Artifacts that make use of Clinical Quality Language (CQL). The topics provide informative guidance to facilitate authoring CQL directly with the FHIR data model, including support for primitives, choices, slices, and extensions, as well as guidance for dealing with missing information, negation, the use of terminologies in FHIR, and some discussion of profile-informed authoring.

### Roadmap
{: #roadmap .new-content}

The patterns are supported by a set of shared libraries published by this implementation guide, organized in layers, with each layer building on the ones below it:
{:.new-content}

1. {:.new-content} **[FHIRHelpers](Library-FHIRHelpers.html)** defines the implicit conversions between FHIR data types and CQL system types (see [Primitives](#primitives)). Any library that uses FHIR includes it.
2. {:.new-content} **[FHIRCommon](Library-FHIRCommon.html)** defines functions that are not specific to a resource area, such as interval normalization (`toInterval()`), references, extensions, missing information, birth date and time, and request rejection and fulfillment (see [FHIRCommon](#fhircommon)).
3. {:.new-content} **Area libraries** ([PatientCommon](Library-PatientCommon.html), [EncounterCommon](Library-EncounterCommon.html), [ConditionCommon](Library-ConditionCommon.html), [ObservationCommon](Library-ObservationCommon.html), [ServiceCommon](Library-ServiceCommon.html), [MedicationCommon](Library-MedicationCommon.html), and [ClaimCommon](Library-ClaimCommon.html)) define the status, intent, category, temporal accessor, and selection functions, and the code declarations, for the resources of one area.
4. {:.new-content} **[ClaimElements](Library-ClaimElements.html)** is an elements library built on ClaimCommon: unlike the other libraries, it contains retrieves, and flattens the items, diagnoses, and procedures of a Claim.

The conventions the libraries follow, including how they are layered (see [Library Organization](conventions.html#library-organization)), how functions, codes, and item-level and list-level functions are named, and what the `mostRecent()` functions sort by, are described in the [Conventions](conventions.html) topic. Every declaration in the libraries is indexed in the [Library Reference](reference.html#shared-library-index).
{:.new-content}

This topic describes patterns that apply across resources. The following topics describe the patterns for specific resource areas:
{:.new-content}

|Topic|Resources|Covers|Libraries|
|---|---|---|---|
|[Patient Patterns](patterns-patient.html)|Patient|Birth date and time, age, gender, sex parameter for clinical use, deceased, name|PatientCommon, FHIRCommon|
|[Encounter Patterns](patterns-encounter.html)|Encounter|Status and period, class and type, length of stay, reason for visit, encounter diagnoses, admission and discharge, locations, hospitalization, hospital days|EncounterCommon|
|[Condition and Allergy Patterns](patterns-condition.html)|Condition, AllergyIntolerance|Category, clinical and verification status, onset, abatement, and prevalence period, diagnosis date, history of a condition, allergies and intolerances|ConditionCommon|
|[Observation Patterns](patterns-observation.html)|Observation, DiagnosticReport|Status, category, values, components, interpretation, timing, diagnostic reports|ObservationCommon|
|[Service and Device Patterns](patterns-service.html)|ServiceRequest, Procedure, DeviceRequest, Device, DeviceUseStatement, Communication|Requested services, procedures performed, devices, communication, resources without a primary code path|ServiceCommon|
|[Medication Patterns](patterns-medications.html)|MedicationRequest, MedicationAdministration, MedicationDispense, Immunization, ImmunizationRecommendation|Medication terminology, status, intent, and category, positive and negated ordering, administration, and dispensing, medications in use, immunizations|MedicationCommon|
|[Claim Patterns](patterns-claims.html)|Claim, ExplanationOfBenefit, Coverage|Clinical versus billing representations, claim status, use, and type, claim elements, relating claims to encounters, diagnoses and procedures on claims, coverage|ClaimCommon, ClaimElements|
{: .grid .new-content}

#### Standard Include Block
{: #standard-include-block .new-content}

The examples in the pattern topics assume the following declarations. Each pattern topic begins with the subset of this block that its examples use, so that the examples can be copied into a library as written:
{:.new-content}

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.PatientCommon version '3.0.0' called PatientCommon
include hl7.fhir.uv.cql.EncounterCommon version '3.0.0' called EncounterCommon
include hl7.fhir.uv.cql.ConditionCommon version '3.0.0' called ConditionCommon
include hl7.fhir.uv.cql.ObservationCommon version '3.0.0' called ObservationCommon
include hl7.fhir.uv.cql.ServiceCommon version '3.0.0' called ServiceCommon
include hl7.fhir.uv.cql.MedicationCommon version '3.0.0' called MedicationCommon
include hl7.fhir.uv.cql.ClaimCommon version '3.0.0' called ClaimCommon
include hl7.fhir.uv.cql.ClaimElements version '3.0.0' called ClaimElements
```
{:.new-content}

The `hl7.fhir.uv.cql` qualifier is the namespace of the libraries published by this implementation guide (see [Library Namespaces](using-cql.html#library-namespaces)). Each include declaration uses a `called` clause, and the alias is the name of the library, so that the aliases are the same in every library that uses them (see [Conformance Requirement 2.3 (Nested Libraries)](using-cql.html#conformance-requirement-2-3)). Expression and code declarations from an included library are referenced using the alias (e.g. `EncounterCommon."ICU"` or `ClaimElements."Claim Item Diagnosis"`), while fluent functions are invoked on their first argument (e.g. `C.isActive()`) without qualification. The examples in this topic use functions from several of these libraries, and assume the complete block.
{:.new-content}

### FHIR Patterns

#### Primitives

As an exchange specification, FHIR has a rich syntax for expressing the values of elements defined in FHIR
resources. In particular, FHIR data types for representing basic values such as integers, strings, and dates and
times allow for [extensions](https://hl7.org/fhir/R4/extensibility.html#extension). This means that a FHIR
`string` is not just a string value, but has elements (specifically, `id`, `extension`, and
`value`, where the `value` element contains the actual string value). This means that to access
the actual value of a FHIR `string` element in CQL, authors would need to reference the `value` element:

```cql
define "Patient Is Female":
  Patient.gender.value = 'female'
```
  
To avoid this, the [FHIRHelpers](Library-FHIRHelpers.html) library published by this implementation guide defines implicit conversions for all the FHIR types, allowing authors to treat
FHIR elements as integers, strings, etc. directly:

```cql
define "Patient Is Female":
  Patient.gender = 'female'
```

Note that these conversions are performed automatically by the [CQL-to-ELM translator](https://github.com/cqframework/clinical_quality_language/blob/master/Src/java/cql-to-elm/OVERVIEW.md) when they are used by CQL, resulting in a conversion error if the FHIRHelpers library is not included using an [include declaration](https://cql.hl7.org/02-authorsguide.html#libraries):
  
```cql
include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
```
{:.modified-content}

> NOTE: This STU 3 edition of the implementation guide introduces a new version of FHIRHelpers (4.0.2) that adds `getValue()` functions for all the primitive types in FHIR, to improve type inference for FHIRPath expressions that use the `getValue()` approach defined in the [FHIRPath topic of the FHIR specification](https://hl7.org/fhir/R4/fhirpath.html#functions) to access the value of FHIR primitives. Version 4.0.2 also honors the `time-precision` and `quantity-precision` extensions in its conversions (see [Precision Extensions](#precision-extensions)), so for values that carry these extensions, the results of the conversions differ from version 4.0.1. Otherwise, the conversions are unchanged. Version 4.0.2 supersedes any FHIRHelpers content built in to the CQL-to-ELM translator, and is used to explicitly give the library a new version that does not clash with any published version of the FHIR specification (see [Using ModelInfo](using-modelinfo.html)).
> {:.modified-content}

##### Precision Extensions
{: .new-content}

The precision of a FHIR `dateTime`, `time`, or `decimal` value is not always conveyed by the value itself. For example, the FHIR `dateTime` format requires seconds whenever a time is given, so a value known only to the minute is represented as `2014-02-01T10:00:00Z`, and a JSON number such as `6.30` may lose its trailing zero when it is processed. FHIR defines two extensions to carry the actual precision of such values (see the [CQL-to-FHIR type mapping](conformance.html#conformance-requirement-4-3)), and the FHIRHelpers conversions honor them:
{: .new-content}

* [time-precision]({{site.data.fhir.ver.ext}}/StructureDefinition-time-precision.html) on a `dateTime`, `instant`, or `time`: `ToDateTime` and `ToTime` truncate the value to the given precision (`a`, `mo`, `d`, `h`, `min`, or `s` for a `dateTime` or `instant`; `h`, `min`, or `s` for a `time`). A precision of `ms` leaves the value as given, and any other code results in null.
* [quantity-precision]({{site.data.fhir.ver.ext}}/StructureDefinition-quantity-precision.html) on a `decimal`: `ToDecimal` rounds the value to the given number of decimal places. FHIRHelpers only considers the extension on the `decimal` value (for a `Quantity`, on `Quantity.value`); the extension on a `Quantity` element itself is ignored.
{: .new-content}

The implicit conversions of `dateTime`, `instant`, `time`, and `decimal` values, the `getValue()` functions for those types, `ToValue`, `ToInterval` for a `Period`, and `ToQuantity` (and so `ToInterval` for a `Range`, and `ToRatio`) all use these functions, so the precision is honored wherever these values are used in CQL. For example, given the following Observation:
{: .new-content}

```json
"effectiveDateTime": "2014-02-01T10:00:00Z",
"_effectiveDateTime": {
  "extension": [ {
    "url": "http://hl7.org/fhir/StructureDefinition/time-precision",
    "valueCode": "min"
  } ]
},
"valueQuantity": {
  "value": 6.3,
  "_value": {
    "extension": [ {
      "url": "http://hl7.org/fhir/StructureDefinition/quantity-precision",
      "valueInteger": 2
    } ]
  },
  "unit": "mmol/L",
  "system": "http://unitsofmeasure.org",
  "code": "mmol/L"
}
```
{: .new-content}

The `effective` element converts to the CQL DateTime `@2014-02-01T10:00Z`, with minute precision, rather than `@2014-02-01T10:00:00Z`, so comparisons with it are performed at minute precision (for example, `effective same second as @2014-02-01T10:00:30Z` is null, rather than false). The `value` element converts to the CQL Quantity `6.30 'mmol/L'`.
{: .new-content}

##### FHIRPath Representation of Primitive Values

As an aside, the FHIRPath specification establishes a mental model wherein the `value` of primitive elements is _not_ a node in the graph. By contrast, most representations of FHIR resources in object-oriented languages, CQL included, represent FHIR "primitives" as classes with a `value` element. This difference in mental models has implications for some fundamental FHIRPath operations, including:

1. Because FHIRPath models do not have an actual `value` element, the `getValue()` function _must_ be used to access the actual primitive value (i.e. `Patient.gender.value` is not, strictly speaking, valid FHIRPath, though some FHIRPath implementations do allow this).
2. For the same reason, FHIR primitive values cannot be constructed with a general-purpose selector (i.e. `FHIR.string { value: 'Abel' }` is valid CQL, but in a pure FHIRPath environment, a FHIR string constructor would need to be provided, and some FHIRPath implementations handle this implicitly).
3. The result of graph operations such as `.children()` and `.descendants()` _should not_ include `value` elements, even if the underlying object representations use `value` elements directly. CQL implementations should take care to ensure they provide the correct handling for these operations.

#### Choices

FHIR includes the notion of [_choice_](https://hl7.org/fhir/R4/formats.html#choice) types, or elements that can be represented as any of a number of types. For example,
the `Patient.deceased` element can be specified as a `boolean` or as a `dateTime`. CQL also supports [choice](https://cql.hl7.org/03-developersguide.html#choice-types) types, so these elements are represented directly as Choice Types within the ModelInfo.

When authoring CQL using FHIR, logic must take into account the possible choice types of the elements involved. For example, the `Observation.effective` element may be represented as a `dateTime` or a `Period` (among other types):

```cql
define "Blood Pressure Observations Within 30 Days":
  [Observation: "Blood Pressure"] O
    where O.status = 'final'
      and (
        (O.effective as dateTime).value 30 days or less before Today()
          or (O.effective as Period) starts 30 days or less before Today()
      )
```

Rather than requiring different representations to be considered in the logic each time they are encountered, a [fluent function](https://cql.hl7.org/03-developersguide.html#fluent-functions) can be defined that accepts a choice type argument:

```cql
define fluent function toInterval(choice Choice<FHIR.dateTime, FHIR.Period>):
  case
    when choice is FHIR.dateTime then
      Interval[FHIRHelpers.ToDateTime(choice as FHIR.dateTime), FHIRHelpers.ToDateTime(choice as FHIR.dateTime)]
    when choice is FHIR.Period then
      FHIRHelpers.ToInterval(choice as FHIR.Period)
    else null as Interval<DateTime>
  end
```

This can then be written as:

```cql
define "Blood Pressure Observations Within 30 Days (refined)":
  [Observation: "Blood Pressure"] O
    where O.status = 'final'
      and O.effective.toInterval() starts 30 days or less before Today()
```

#### Slices

Another common pattern in FHIR is the use of [_slices_](https://hl7.org/fhir/R4/profiling.html#slicing) to constrain list-valued elements into sub-lists and elements. Consider the [Blood Pressure](https://hl7.org/fhir/R4/bp.html) profile that defines "Systolic" and "Diastolic" elements:

```cql
define "Blood Pressure With Slices":
  [Observation: "Blood Pressure"] BP
    where (singleton from (BP.component C where C.code ~ "Systolic Blood Pressure")).value < 140 'mm[Hg]'
      and (singleton from (BP.component C where C.code ~ "Diastolic Blood Pressure")).value < 90 'mm[Hg]'
```

To reuse slices, CQL fluent functions can be defined for each slice:

```cql
define fluent function systolic(observation Observation):
  singleton from (observation.component C where C.code ~ "Systolic Blood Pressure")

define fluent function diastolic(observation Observation):
  singleton from (observation.component C where C.code ~ "Diastolic Blood Pressure")
```

Note that the [ObservationCommon](Library-ObservationCommon.html) library provides `systolic()` and `diastolic()` functions for blood pressure observations, so artifacts that include ObservationCommon do not need to define their own (see [Observation Patterns](patterns-observation.html)).

These fluent functions can then be used to access the slices:

```cql
define "Blood Pressure With Slices (refined)":
  [Observation: "Blood Pressure"] BP
    where BP.systolic().value < 140 'mm[Hg]'
      and BP.diastolic().value < 90 'mm[Hg]'
```

#### Extensions

FHIR also supports defining [_extensions_](https://hl7.org/fhir/R4/extensibility.html) to allow additional information beyond what is available in the base FHIR resources to be specified. Profiles then make use of these extensions to establish how this additional information is exchanged in specific use cases. As a simple example, consider the [interpreterRequired]({{site.data.fhir.ver.ext}}/StructureDefinition-patient-interpreterRequired.html) extension for Patients:

```cql
define "Patient Interpreter Required":
  Patient P
    let interpreterRequired: singleton from (
        P.extension E where E.url.value = 'http://hl7.org/fhir/StructureDefinition/patient-interpreterRequired'
    ).value as FHIR.boolean
    where interpreterRequired is true
```

In this example, a _let clause_ is used to build an `interpreterRequired` element in the query that finds the interpreterRequired extension value. As with slicing, fluent functions can be used to provide access to extensions:

```cql
define fluent function interpreterRequired(patient Patient):
  (singleton from (
    patient.extension E where E.url = 'http://hl7.org/fhir/StructureDefinition/patient-interpreterRequired'
  )).value as FHIR.boolean
```

This function can then be used to easily access the interpreterRequired extension:

```cql
define "Patient Interpreter Required (refined)":
  Patient P
    where P.interpreterRequired() is true
```

This approach can be used for _complex_ extensions as well (i.e. extensions that have multiple elements, rather than just a single value). For example, consider the [animal]({{site.data.fhir.ver.ext}}/StructureDefinition-patient-animal.html) extension, which can appear at most once on a Patient, and defines `species`, `breed`, and `genderStatus`:
{:.modified-content}

```cql
define "Canine Patient":
  Patient P
    let
      animal: singleton from (
        P.extension E where E.url.value = 'http://hl7.org/fhir/StructureDefinition/patient-animal'
      ),
      species: singleton from (animal.extension E where E.url = 'species' return E.value as CodeableConcept),
      breed: singleton from (animal.extension E where E.url = 'breed' return E.value as CodeableConcept)
    where species ~ "Dog"
```
{:.modified-content}

> NOTE: The `singleton from` operator results in a run-time error if its argument contains more than one element, so it is only appropriate for extensions (and elements within extensions) that can appear at most once. Logic that accesses an extension that can repeat, such as the [citizenship]({{site.data.fhir.ver.ext}}/StructureDefinition-patient-citizenship.html) extension, needs to account for multiple occurrences, for example by testing whether any of them meets the criteria using `exists`.
{:.new-content}

Again, these can be accessed directly using a let clause as above, or by defining a fluent function:

```cql
define fluent function animal(patient Patient):
  (singleton from (patient.extension E where E.url = 'http://hl7.org/fhir/StructureDefinition/patient-animal')) A
    return {
      species: singleton from (A.extension E where E.url = 'species' return E.value as CodeableConcept),
      breed: singleton from (A.extension E where E.url = 'breed' return E.value as CodeableConcept),
      genderStatus: singleton from (A.extension E where E.url = 'genderStatus' return E.value as CodeableConcept)
    }

define "Canine Patient (refined)":
  Patient P
    where P.animal().species ~ "Dog"
```
{:.modified-content}

To make this even easier, the FHIRCommon library discussed in the next section introduces fluent functions for dealing with extensions generally, so that these examples can be further simplified to:

```cql
define fluent function interpreterRequired(patient Patient):
  patient.ext('http://hl7.org/fhir/StructureDefinition/patient-interpreterRequired').value as FHIR.boolean
```

and

```cql
define fluent function animal(patient Patient):
  (patient.ext('http://hl7.org/fhir/StructureDefinition/patient-animal')) A
    return {
      species: A.ext('species').value as CodeableConcept,
      breed: A.ext('breed').value as CodeableConcept,
      genderStatus: A.ext('genderStatus').value as CodeableConcept
    }
```
{:.modified-content}

The [FHIRCommon](Library-FHIRCommon.html) library includes the following functions for accessing extensions:
{:.new-content}

* {:.new-content} `.ext(url)`: Returns the extension with the given url from a resource or element, if present, null otherwise, and results in a run-time error if more than one such extension is present
* {:.new-content} `.exts(url)`: Returns the extensions with the given url from a resource or element
* {:.new-content} `.modifierExt(url)`: Returns the modifier extension with the given url from a resource or backbone element, if present, null otherwise, and results in a run-time error if more than one such extension is present
* {:.new-content} `.modifierExts(url)`: Returns the modifier extensions with the given url from a resource or backbone element

Because `.ext()` and `.modifierExt()` result in a run-time error when more than one extension with the given url is present, they should only be used for extensions that cannot repeat; for extensions that can repeat, use `.exts()` or `.modifierExts()` (see the note on `singleton from` above). Note also that modifier extensions can only appear on resources and backbone elements. For accessing the [data-absent-reason]({{site.data.fhir.ver.ext}}/StructureDefinition-data-absent-reason.html) extension of an element, FHIRCommon also provides the `.absentReason()` function (see [Missing Information](#missing-information)).
{:.new-content}

#### References
{: #references .new-content}

Many elements of FHIR resources are [references](https://hl7.org/fhir/R4/references.html) to other resources. A reference is always represented in one direction, from a source to a target, and references target a resource based on its identity. There are several types of resource [identities](https://hl7.org/fhir/R4/resource.html#id) in FHIR, and a reference may be a relative or absolute URL (optionally version-specific), a reference to a resource contained within the source resource, or a logical reference using a business identifier.
{:.new-content}

The FHIRHelpers and FHIRCommon libraries include several functions for dealing with references in FHIR:
{:.new-content}

* {:.new-content} `reference(String)` (FHIRHelpers): Returns a `FHIR.Reference` with the given value as the reference target
* {:.new-content} `reference(Resource)` (FHIRHelpers): Returns a `FHIR.Reference` to the given resource
* {:.new-content} `.references(Resource)` (FHIRCommon): Returns true if the reference (or any of a list of references) is to the given resource
* {:.new-content} `.references(String)` (FHIRCommon): Returns true if the reference (or any of a list of references) is to a resource with the given id
* {:.new-content} `.resourceId()` (FHIRCommon): Returns the id of the resource targeted by the reference, for relative, absolute, version-specific, and contained references
* {:.new-content} `.isContained()` (FHIRCommon): Returns true if the reference is to a resource contained within the source resource

For example, to determine whether an Observation references an Encounter:
{:.new-content}

```cql
define "Encounters With Blood Pressure Observation":
  [Encounter] E
    with [Observation: "Blood Pressure"] BP
      such that BP.encounter.references(E)
```
{:.new-content}

These reference functions are used throughout the patterns in this guide to establish relationships between resources. Note that the `references` functions compare only the id of the targeted resource, not its type, and assume that the referenced resources are on the same server as the source resource (or, for contained references, are contained within the source resource). See the documentation of the functions in [FHIRCommon](Library-FHIRCommon.html) for more information.
{:.new-content}

Note also that references are not always populated in the source data, and establishing a temporal relationship can often be more robust:
{:.new-content}

```cql
define "Encounters With Blood Pressure Observation During Encounter":
  [Encounter] E
    with [Observation: "Blood Pressure"] BP
      such that BP.effective.toInterval() during E.period
```
{:.new-content}

> NOTE: Although FHIR provides a mechanism for business identifiers to be used for both the source and target of a reference, this is not a common practice, and should typically be avoided. Implementation guides commonly specify that references include a logical id, rather than a business identifier (for example, US Core specifies this for [references to US Core profiles](https://hl7.org/fhir/us/core/general-guidance.html#referencing-us-core-profiles)).
{:.new-content}

> NOTE: Although FHIRHelpers provides a `resolve()` function that can be used to retrieve the resource targeted by a reference, this approach is not recommended in CQL, because CQL already has a retrieve mechanism. Using `resolve()` means that implementing systems need to support multiple ways of accomplishing the same underlying task. As well, CQL data access layers use the retrieve syntax in CQL as a primary optimization strategy, and the `resolve()` function is not likely to be understood or used by those optimization strategies (see [Authoring for Retrievability](#authoring-for-retrievability)).
{:.new-content}

#### FHIRCommon

For common use cases, this implementation guide provides a [FHIRCommon](Library-FHIRCommon.html) library that defines many of these types of functions and declarations that are commonly used with CQL and FHIR. By including a reference to this implementation guide, content IGs can build CQL that refers to these common functions by including the FHIRCommon library:

```cql
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
```

For the Patient resource, this implementation guide also provides a [PatientCommon](Library-PatientCommon.html) library that defines age, name, deceased, and sex parameter for clinical use functions. See [Patient Patterns](patterns-patient.html) for patterns that make use of this library.
{:.new-content}

For the Encounter resource, this implementation guide also provides an [EncounterCommon](Library-EncounterCommon.html) library that defines length of stay, reason for visit, diagnosis, location, and hospitalization functions. See [Encounter Patterns](patterns-encounter.html) for patterns that make use of this library.
{:.new-content}

For the Condition and AllergyIntolerance resources, this implementation guide also provides a [ConditionCommon](Library-ConditionCommon.html) library that defines category, clinical status, verification status, prevalence, and relevant date functions. See [Condition and Allergy Patterns](patterns-condition.html) for patterns that make use of this library.
{:.new-content}

For the Observation and DiagnosticReport resources, this implementation guide also provides an [ObservationCommon](Library-ObservationCommon.html) library that defines category, status, interpretation, component, and result functions. See [Observation Patterns](patterns-observation.html) for patterns that make use of this library.
{:.new-content}

For the Procedure, ServiceRequest, DeviceRequest, and DeviceUseStatement resources, this implementation guide also provides a [ServiceCommon](Library-ServiceCommon.html) library that defines temporal accessor, status, intent, and selection functions. See [Service and Device Patterns](patterns-service.html) for patterns that make use of this library.
{:.new-content}

For the FHIR medication resources, this implementation guide also provides a [MedicationCommon](Library-MedicationCommon.html) library that defines status, intent, category, selection, and temporal accessor functions for MedicationRequest, MedicationAdministration, MedicationDispense, and Immunization. See [Medication Patterns](patterns-medications.html) for patterns that make use of this library.
{:.new-content}

For the FHIR financial resources, this implementation guide also provides a [ClaimCommon](Library-ClaimCommon.html) library that defines status, use, and type functions for Claim and ExplanationOfBenefit, and status functions for Coverage, and a [ClaimElements](Library-ClaimElements.html) library that flattens the items, diagnoses, and procedures of a Claim. See [Claim Patterns](patterns-claims.html) for patterns that make use of these libraries.
{:.new-content}

### Element Considerations

Whether logic in general should make use of the various elements of a resource (or profile of a resource) depends on measure or rule intent. However, there are some general guidelines that should be followed to ensure correct expression and evaluation of CQL.

#### Element Cardinality

To begin with, all elements in FHIR resources and profiles have a cardinality that determines whether and how many values may appear in that element. Cardinality is expressed as a range, typically from `0` or `1` to `1` or `*`. A cardinality of `0..1` means the element is optional. A cardinality of `1..1` means the element is required. A cardinality of `0..*` means the element may appear any number of times, and a cardinality of `1..*` means the element must appear at least once, but may appear multiple times. Although other cardinalities are possible, those described above are the most common.

NOTE: Cardinality determines whether and how many values may appear for a given element, but the fact that an element is specified as required (e.g., 1..1) does not mean that expressions using that profile must use that element.

#### Must Support Elements

In addition, elements in FHIR profiles may be marked _must support_, meaning that implementations are required to provide values for the element if they are present in the system. To ensure expression logic can be evaluated correctly, expressions should only make use of elements that are marked must support (or otherwise have a reasonable expectation of being present). The specific meaning and implications of the must support element are provided by implementation guides; authors should refer to the must support documentation to ensure that they are using resources consistent with the expectations of the implementation guides.

#### Modifier Elements

And finally, elements in FHIR resources and profiles may be marked as _modifier_ elements, meaning that the value of the element may change the overall meaning of the resource. For example, the `clinicalStatus` element of a `Condition` is a modifier element because the value determines whether the `Condition` overall represents the presence or absence of a condition. As a result, for each modifier element, authors must carefully consider whether each possible value would impact the intent of the expression.

##### Modifier Extensions

In addition to modifier elements, extensions in FHIR may be modifier extensions, and any FHIR resource that has modifier extensions that are not understood cannot be processed. Applications may consider performing this check as part of the overall environment, or the CQL logic may be used to ensure that either no modifier extensions are specified, or that only expected modifier extensions are present using the [`checkModifiers()`](https://hl7.org/fhir/R4/fhirpath.html#functions) function.

##### Implicit Rules

A key modifier element that must be considered for any FHIR resource is [`implicitRules`](https://hl7.org/fhir/R4/resource-definitions.html#Resource.implicitRules). If this element is specified, it must be respected and understood. Applications may consider performing this check as part of the overall environment, or the CQL logic may be used to ensure that either no implicit rules are specified, or that the implicitRules are expected:

```cql
define fluent function checkImplicitRules(resource Resource, knownImplicitRules String):
  Message(
    resource,
    resource.implicitRules is not null and resource.implicitRules !~ knownImplicitRules,
    'implicit-rules-check',
    'Error',
    'Implicit rules check failed for resource ' + resource.id
  )
```
{:.modified-content}

See [Errors and Messages](architectural-guidance.html#errors-and-messages) for guidance on the use of the `Message` operator, and on how errors and messages surface when artifacts are evaluated.
{:.new-content}

### Accessing Data

To summarize, _cardinality_ determines whether data will be present at all, _must support_ determines whether the element can reasonably be expected to be present, and _modifier_ elements must always be considered to determine the impact of possible values of the element on the result of the expression.

With these element considerations in mind, there are some general patterns for accessing data within CQL using the [Retrieve](https://cql.hl7.org/02-authorsguide.html#retrieve) expression:

```cql
define "All Allergies And Intolerances":
  [AllergyIntolerance]
```
{:.modified-content}

This retrieve expression consists only of the name of the resource type being requested, and will result in all AllergyIntolerance resources for the patient being retrieved. When a profile-informed model is used, the retrieve names the profile instead, and results in the resources that conform to the profile (see [Profile-informed Authoring](#profile-informed-authoring)).
{:.modified-content}

Because the `clinicalStatus` and `verificationStatus` elements of the AllergyIntolerance resource are modifier elements, they should be considered whenever accessing and using these types of resources.

The [ConditionCommon](Library-ConditionCommon.html) library provides fluent functions for checking these status elements (see [Condition and Allergy Patterns](patterns-condition.html)):
{:.modified-content}

```cql
define "Active Confirmed Allergies And Intolerances":
  "All Allergies And Intolerances".active().confirmed()
```
{:.modified-content}

### Authoring for Retrievability
{: #authoring-for-retrievability .new-content}

The data requirements of an artifact are derived from the retrieves in its CQL, together with any criteria on those retrieves that can be determined by analyzing the logic (see [Artifact Data Requirements](https://cql.hl7.org/05-languagesemantics.html#artifact-data-requirements) in the CQL specification). Systems providing data to the artifact may then express each data requirement as one or more FHIR queries, as described in [FHIR Query Patterns](query-patterns.html), where the _coverage_ of those queries indicates how much of the data requirement the queries express, and therefore how much of the data retrieved must still be filtered by the evaluating system. Reduced coverage never makes the results of the artifact incorrect, because a criterion that cannot be expressed in a query is omitted rather than approximated, but it increases the amount of data that must be retrieved and processed.
{:.new-content}

Authoring choices have a predictable effect on coverage. In general, coverage is improved by:
{:.new-content}

* {:.new-content} Expressing terminology criteria in the retrieve itself (e.g. `[Encounter: "Inpatient Encounter"]`, or `[Condition: category in "Problem List Categories"]` for a path other than the primary code path), rather than in a `where` clause. Terminology criteria in the retrieve are always represented in the data requirement, while criteria in a `where` clause are only represented if the data requirements analysis can infer them.
* {:.new-content} Comparing elements of the retrieved resources directly against values that can be determined without evaluating the logic, such as literals and parameters (e.g. `E.status = 'finished'`, or `E.period during "Measurement Period"`). Criteria that compare against values computed from other data, or that are expressed through function calls (including fluent functions such as `toInterval()`, or status functions such as those in MedicationCommon), may not be visible to the analysis.
* {:.new-content} Filtering on elements that have a corresponding search parameter in the base specification.
{:.new-content}

The following authoring choices predictably reduce coverage:
{:.new-content}

|Authoring Choice|Effect on Coverage|
|---|---|
|A `where` clause on an element that has no corresponding search parameter (e.g. `Encounter.hospitalization.dischargeDisposition`)|The criterion cannot be expressed in a query, so all resources of the type (within any other criteria) are retrieved and filtered by the evaluating system|
|A filter on a polymorphic element, where the search parameters cover only some of its choices (e.g. a code filter on `MedicationRequest.medication`, whose `code` search parameter covers only the CodeableConcept choice, or a date filter on `Condition.onset`, whose `onset-date` search parameter does not cover the Age, Range, or string choices)|Either more than one query is required (see [Multiple Query Patterns](query-patterns.html#multiple-query-patterns)), or resources using the uncovered choices are retrieved without the criterion|
|A retrieve of a profile-typed class (e.g. a type from a ModelInfo derived from FHIR profiles), against a data source that does not declare profile conformance in `meta.profile`, or does not support the `_profile` search parameter|Profile conformance cannot be expressed in the query without excluding data the artifact requires, so the query omits it and the evaluating system determines conformance|
|A date criterion on a period-valued or range-valued element|FHIR search uses overlap semantics, so the query returns a superset of the data described by the criterion|
|A criterion expressed through a function call, or against a value computed from other data|The criterion may not be represented in the data requirement at all|
{: .grid .new-content}

For example, both of the following expressions return the same result, but the first expresses the terminology, status, and date criteria in a form that can be represented in the data requirement for the retrieve, whereas the second may result in a data requirement that describes all Encounters for the patient:
{:.new-content}

```cql
define "Inpatient Encounters During Measurement Period":
  [Encounter: "Inpatient Encounter"] E
    where E.status = 'finished'
      and E.period during "Measurement Period"

define "Inpatient Encounters Filtered In Logic":
  [Encounter] E
    where E.type in "Inpatient Encounter"
      and E.status = 'finished'
      and E.period.toInterval() during "Measurement Period"
```
{:.new-content}

Reduced coverage is sometimes unavoidable, or an acceptable cost of clearer or more reusable logic, and criteria on elements without search parameters are often necessary to express the intent of the artifact. Authors should be aware of the trade-off, and should review the data requirements produced for an artifact, including the [query patterns and coverage](query-patterns.html#indicating-coverage) where these are provided, to confirm that they describe the data the artifact needs as precisely as practical.
{:.new-content}

### Derived ModelInfo

Note that in addition to using FHIR directly, CQL also supports models derived from implementation guides specifically. For example:

```cql
using USCore version '7.0.0'
```

With this approach, the profiles defined in the USCore implementation guide are represented directly as types in the model, with types _derived_ from the base definition of the profile. For example, the US Core Encounter Profile is derived from the FHIR Encounter resource. The _Computable Name_ of the profile is used to define the identifier of the type in CQL, with the exception that if the computable name is prefixed with the name of the model, the prefix is dropped. For example:

```cql
define "Encounters":
  [EncounterProfile]
```

Conceptually, this results in any Encounter resource that conforms to the US Core Encounter Profile.

For detailed information on how Derived ModelInfo is produced for an implementation guide, see the [Derived ModelInfo](using-modelinfo.html#derived-modelinfo) section.

### Profile-informed Authoring
{: #profile-informed-authoring}

As an alternative to Derived ModelInfo, Profile-informed Authoring can be used. This approach was used specifically for QI-Core and US Core versions 6 and below as a way to simplify the model presented to CQL authors. Similar to derived model info, this approach creates types based on the profiles defined in the implementation guide, however, it automates the patterns described above, and "flattens" the hierarchy so that authors are presented with as simple a view of the profile as possible. For example:

```cql
define "Blood Pressure With Slices":
  [BloodPressureProfile] BP
    where BP.systolic.value < 140 'mm[Hg]'
      and BP.diastolic.value < 90 'mm[Hg]'

define "Patient With Birthsex":
  Patient P
    where P.birthsex = 'M'

define "Patient With Race":
  Patient P
    where P.race.ombCategory contains "American Indian or Alaska Native"
      and P.race.detailed contains "Alaska Native"
```

For detailed information on how ModelInfo is produced for an implementation guide, see the [Profile-informed ModelInfo](using-modelinfo.html#profile-informed-modelinfo) section.

### Use of Terminologies
{: #use-of-terminologies}

FHIR supports various types of terminology values, including:

* [code](https://hl7.org/fhir/R4/datatypes.html#code)
* [Coding](https://hl7.org/fhir/R4/datatypes.html#Coding)
* [CodeableConcept](https://hl7.org/fhir/R4/datatypes.html#CodeableConcept)

These types map to the following CQL primitive types, respectively:

* [String](https://cql.hl7.org/09-b-cqlreference.html#string-1)
* [Code](https://cql.hl7.org/09-b-cqlreference.html#code-1)
* [Concept](https://cql.hl7.org/09-b-cqlreference.html#concept-1)

These types are used extensively throughout FHIR to define terminology-valued elements. In addition to the type of element, FHIR provides the ability to fix the value of these elements to specific codes, in the form of a direct-reference code (fixed constraint to a specific code in a [CodeSystem](https://hl7.org/fhir/R4/codesystem.html)), or to bind these elements to a [ValueSet](https://hl7.org/fhir/R4/valueset.html) (i.e. establish the set of possible values for the element). These bindings can be different [binding strengths](https://hl7.org/fhir/R4/codesystem-binding-strength.html).

Within CQL, references to terminology code systems, value sets, codes, and concepts are directly supported, and all such usages are declared within CQL libraries, as described in the [Terminology](https://cql.hl7.org/02-authorsguide.html#terminology) section of the CQL Author's Guide.

When referencing terminology-valued elements within CQL, the following comparison operations are supported:

* [Equal (`=`)](https://cql.hl7.org/09-b-cqlreference.html#equal-3)
* [Equivalent (`~`)](https://cql.hl7.org/09-b-cqlreference.html#equivalent-3)
* [In (`in`)](https://cql.hl7.org/09-b-cqlreference.html#in-valueset)
* {:.new-content} [Equivalent In (`~in`)](https://cql.hl7.org/09-b-cqlreference.html#equivalentin-valueset) (CQL 2.0)
* {:.new-content} [Equivalent Contains (`~contains`)](https://cql.hl7.org/09-b-cqlreference.html#equivalentcontains-valueset) (CQL 2.0)

As a general rule, the equivalent (`~`) operator should be used whenever the terminology being compared is a direct-reference code, and the `in` operator should be used whenever the terminology being compared is a value set. The equal (`=`) operator should _only_ be used with code-valued elements that have a required binding.

CQL 2.0 introduces the equivalent in (`~in`) and equivalent contains (`~contains`) operators. For terminology, `~in` tests whether a code, concept, or list of codes is in a value set or code system (the `in` operator remains available for backwards compatibility), and `~contains` is its converse, so that `"Asthma" ~contains Condition.code` gives the same result as `Condition.code ~in "Asthma"`. For lists, `~in` and `~contains` test whether a list contains an item using equivalence semantics, so that a multi-cardinality element can be tested directly against a direct-reference code, as in `Condition.bodySite ~contains "Right Breast"` (see [CodeableConcept](#codeableconcept)).
{:.modified-content}

> Note that these operators were introduced in CQL 2.0, with trial-use status, and some engines may not yet support CQL 2.0. Artifacts that need to be evaluated by engines that support only CQL 1.5 should use the `in` operator for membership testing, and the `includesCode` function defined in the `FHIRCommon` library in place of `~contains` for lists of codes. The `contains` operator (without the `~`) does not have a terminological overload in either version, and should not be used with terminology-valued elements in FHIR.
{:.modified-content}

In some cases, logic depends on terminology transformations, such as a ConceptMap used to translate or normalize codes before they are evaluated. Because a mapping can change the results of the logic even when the logic and value sets are unchanged, such transformations are dependencies of the artifact, in the same way as the code systems and value sets it uses, and need to be declared and managed as such. See [Terminology Transformations](conformance.html#terminology-transformations) for more information, and [Concept Maps and Code System Supplements](#concept-maps-and-code-system-supplements) for examples of using a ConceptMap, and code system supplements, in CQL.
{:.new-content}

#### code

In FHIR, code-valued elements are most often used with required bindings, meaning that the only values that can appear are established by the specification. Because of this, basic string comparison can be used, for example:

```cql
  where Encounter.status = 'finished'
```
> NOTE: The comparison here is to the _code_ value, not the _display_

> NOTE: Note also that there are edge-cases where the string-valued elements may contain terminology values. For more detail on this case, refer to the [String-based Membership Testing](using-cql.html#string-based-membership-testing) section.
> {:.modified-content}

#### CodeableConcept

Most terminology-valued elements in FHIR are CodeableConcepts. If the terminology being compared is a value set (e.g. `valueset "Inpatient Encounter"`), use the `in` operator:

```cql
  where Encounter.type in "Inpatient Encounter"
```

Note that the `in` operator works whether the element is single cardinality or multi-cardinality.

If the terminology being compared is a direct-reference code (e.g. `code "Blood Pressure"`), use the `~` operator:

```cql
  where Observation.code ~ "Blood Pressure"
```

Note that this comparison only works if the element is single-cardinality. For multi-cardinality elements with direct-reference code comparison (e.g. `code "Right Breast"`), each CodeableConcept must be tested using the ~ operator, so an exists is used:

```cql
  where exists (Condition.bodySite S where S ~ "Right Breast")
```

In CQL 2.0, the [`~contains`](https://cql.hl7.org/09-b-cqlreference.html#equivalentcontains) operator can be used to test whether a list contains an item using equivalence semantics. Because the list of FHIR CodeableConcepts is implicitly converted to a list of CQL Concepts (using FHIRHelpers), and the CQL Code is implicitly converted to a Concept, this pattern can be expressed directly:
{:.new-content}

```cql
  where Condition.bodySite ~contains "Right Breast"
```
{:.new-content}

For CQL 1.5, the `includesCode` function in FHIRCommon provides the equivalent functionality (see [Terminology Functions](#terminology-functions)):
{:.new-content}

```cql
  where Condition.bodySite.includesCode("Right Breast")
```
{:.new-content}

#### Coding

Some terminology-valued elements in FHIR use the Coding type specifically. The same comparison patterns are used for elements of this type. For value sets (e.g. `valueset "Inpatient Class"`), use `in`:

```cql
  where Encounter.class in "Inpatient Class"
```

And for direct-reference codes (e.g. `code "Inpatient"`), use `~`:

```cql
  where Encounter.class ~ "Inpatient"
```

#### Terminology Functions
{: #terminology-functions .new-content}

The [FHIRCommon](Library-FHIRCommon.html) library includes several functions to facilitate the use of terminology-valued elements in FHIR:
{:.new-content}

* {:.new-content} `.includesCode(code)`: Returns true if a list of CodeableConcepts contains the given code. This is the CQL 1.5 equivalent of the CQL 2.0 [`~contains`](https://cql.hl7.org/09-b-cqlreference.html#equivalentcontains) operator.
* {:.new-content} `.codeOptions()`: Returns the value set referenced by the [codeOptions]({{site.data.fhir.ver.ext}}/StructureDefinition-codeOptions.html) extension of a CodeableConcept, if present, null otherwise. See [Activity Extent](#activity-extent) and [Negation in FHIR](#negation-in-fhir) for more information.
* {:.new-content} `.toValueSet()`: Returns the CQL ValueSet representation of a canonical reference to a value set.
* {:.new-content} `.toActivityExtent()`: Returns the extent of an activity, either the CodeableConcept, or, if the CodeableConcept uses the codeOptions extension, the ValueSet it references. See [Activity Extent](#activity-extent) for more information.

#### Concept Maps and Code System Supplements
{: #concept-maps-and-code-system-supplements .new-content}

In addition to code systems and value sets, logic may make use of other terminology resources:
{:.new-content}

* {:.new-content} A [ConceptMap]({{site.data.fhir.path}}conceptmap.html), to transform codes, such as determining the expected encounter class for an encounter type.
* {:.new-content} A [code system supplement]({{site.data.fhir.path}}codesystem.html#supplements) that provides configuration for the logic, such as the conversion factors used to calculate Morphine Milligram Equivalents (MME).
* {:.new-content} A code system supplement that provides additional information about the concepts of a code system, such as the ingredient strengths of RxNorm clinical drugs, or the genus and species classification of SNOMED CT organisms.

Representing this information as terminology resources, rather than embedding it in the logic, allows it to be distributed, versioned, and maintained using the same infrastructure as the code systems and value sets the logic uses, and to be updated independently of the logic.
{:.new-content}

CQL does not define operators for translating codes using a concept map, or for accessing the properties a code system supplement defines for a concept. Instead, the logic retrieves the ConceptMap or CodeSystem resource as data, identifying it by its canonical URL, and navigates its content using the FHIR model. Because a retrieve is evaluated by the data provider, not the terminology provider, the resources need to be available to the data provider when the logic is evaluated. As with code systems and value sets, these resources are dependencies of the logic, and are declared and managed as described in [Terminology Transformations](conformance.html#terminology-transformations).
{:.new-content}

The [TerminologyResourcesExample](Library-TerminologyResourcesExample.html) library illustrates each of these uses, with the following examples:
{:.new-content}

* {:.new-content} [Encounter Type to Encounter Class Example](ConceptMap-encounter-type-to-class-example.html): a concept map from encounter type value sets to the expected encounter class
* {:.new-content} [MME Conversion Factors Supplement Example](CodeSystem-mme-conversion-factors-example.html): an RxNorm code system supplement that provides MME conversion factors
* {:.new-content} [RxNorm Ingredient Strengths Supplement Example](CodeSystem-rxnorm-ingredient-strengths-example.html): an RxNorm code system supplement that provides the ingredient and strength of clinical drugs
* {:.new-content} [Organism Taxonomy Supplement Example](CodeSystem-organism-taxonomy-example.html): a SNOMED CT code system supplement that provides the genus and species classification of organisms

These examples are adapted from the examples of the [Canonical Resource Management Infrastructure](https://hl7.org/fhir/uv/crmi/) implementation guide.
{:.new-content}

##### Concept Maps
{: #concept-maps .new-content}

The Encounter Type to Encounter Class example maps each encounter type value set to the encounter class expected for encounters of that type. Each mapping applies to all the codes in a value set, identified by the R5 `ConceptMap.group.element.valueSet` element, which is represented in R4 using the cross-version extension. The following functions retrieve the concept map, and return the target codes it gives for a value set:
{:.new-content}

```cql
define "Encounter Type to Class Map":
  singleton from (
    [ConceptMap] M
      where M.url = 'http://hl7.org/fhir/uv/cql/ConceptMap/encounter-type-to-class-example'
  )

define fluent function sourceValueSet(element FHIR.ConceptMap.Group.Element):
  singleton from (
    element.extension E
      where E.url = 'http://hl7.org/fhir/5.0/StructureDefinition/extension-ConceptMap.group.element.valueSet'
      return (E.value as FHIR.canonical).value
  )

define fluent function targets(map FHIR.ConceptMap, source System.ValueSet):
  flatten (
    (map.group) G
      return flatten (
        (G.element) E
          where E.sourceValueSet() = source.id
          return (E.target) T
            return System.Code { code: T.code.value, system: G.target.value, display: T.display.value }
      )
  )

define fluent function expectedClasses(encounterType System.ValueSet):
  "Encounter Type to Class Map".targets(encounterType)

define fluent function hasExpectedClass(encounter FHIR.Encounter, encounterType System.ValueSet):
  exists (
    (encounterType.expectedClasses()) C
      where encounter.class ~ C
  )
```

These functions can then be used to identify the encounters of a type that have the expected encounter class:
{:.new-content}

```cql
define "Inpatient Encounters With Expected Class":
  [Encounter: "Encounter Inpatient"] E
    where E.hasExpectedClass("Encounter Inpatient")
```

The `targets` function identifies the value set by its canonical URL, without a version. A concept map that maps codes, rather than value sets, would be navigated in the same way, comparing the `code` of each element (and the `source` of each group) with the code being translated.
{:.new-content}

##### Code System Supplements for Configuration
{: #code-system-supplements-for-configuration .new-content}

The MME Conversion Factors Supplement example defines the conversion factors used to calculate MME as properties of the RxNorm ingredient concepts, in one of three forms: a conversion factor for the ingredient (`conversion-factor`), a conversion factor for a dose form of the ingredient (`dose-form-conversion-factor`), or a conversion factor for a range of daily doses of the ingredient (`dose-range-conversion-factor`). Because the conversion factors are configuration, the supplement used is identified by a parameter of the library, so that a different set of conversion factors can be used by supplying the canonical URL of a different supplement, without changing the logic:
{:.new-content}

```cql
parameter "MME Conversion Factors" String default 'http://hl7.org/fhir/uv/cql/CodeSystem/mme-conversion-factors-example'

define "MME Conversion Factor Supplement":
  singleton from (
    [CodeSystem] C
      where C.url = "MME Conversion Factors"
        and C.supplements = 'http://www.nlm.nih.gov/research/umls/rxnorm'
  )

define function MMEConversionFactor(ingredient System.Code, dailyDose Decimal):
  singleton from (
    ("MME Conversion Factor Supplement".concept) C
      where ingredient.system = 'http://www.nlm.nih.gov/research/umls/rxnorm'
        and ingredient.code = C.code
      return Coalesce(
        singleton from (C.property P where P.code = 'conversion-factor' return (P.value as FHIR.decimal).value),
        singleton from (
          (
            C.property P
              where P.code = 'dose-range-conversion-factor'
              return DoseRangeConversionFactor((P.value as FHIR.string).value, dailyDose)
          ) F
            where F is not null
        )
      )
  )
```

The `DoseRangeConversionFactor` function parses the value of a `dose-range-conversion-factor` property (e.g. `21-40:8`), and returns the conversion factor if the daily dose is in the range (see the [TerminologyResourcesExample](Library-TerminologyResourcesExample.html) library). The [CDC Opioid MME](https://fhir.org/guides/cdc/opioid-mme-r4/) implementation guide uses this approach for its MME calculation, selecting the supplement either by a name given as a parameter, or by a usage context of the supplement.
{:.new-content}

##### Code System Supplements for Additional Information
{: #code-system-supplements-for-additional-information .new-content}

The RxNorm Ingredient Strengths Supplement example defines the ingredient and strength of RxNorm clinical drugs as properties of the clinical drug concepts. The following function returns the ingredient and strength of a medication:
{:.new-content}

```cql
define "RxNorm Ingredient Strengths":
  singleton from (
    [CodeSystem] C
      where C.url = 'http://hl7.org/fhir/uv/cql/CodeSystem/rxnorm-ingredient-strengths-example'
        and C.supplements = 'http://www.nlm.nih.gov/research/umls/rxnorm'
  )

define fluent function ingredientStrength(medication System.Concept):
  singleton from (
    ("RxNorm Ingredient Strengths".concept) C
      where exists (
        medication.codes M
          where M.system = 'http://www.nlm.nih.gov/research/umls/rxnorm'
            and M.code = C.code
      )
      return {
        ingredient: FHIRHelpers.ToCode(singleton from (C.property P where P.code = 'ingredient' return P.value as FHIR.Coding)),
        strength: System.Quantity {
          value: singleton from (C.property P where P.code = 'strength' return (P.value as FHIR.decimal).value),
          unit: singleton from (C.property P where P.code = 'strength-unit' return (P.value as FHIR.string).value)
        }
      }
  )
```

Together with the MME conversion factors, this provides the information needed to calculate the daily MME of a medication, given the dose and the number of doses per day (e.g. 1 tablet of oxycodone hydrochloride 5 MG Oral Tablet 4 times a day is a daily dose of 20 mg of oxycodone, which, with a conversion factor of 1.5, is 30 MME; the `DailyDose` function multiplies the strength by the dose and the number of doses per day):
{:.new-content}

```cql
define function DailyMME(medication System.Concept, dose Decimal, dosesPerDay Decimal):
  (medication.ingredientStrength()) S
    return (DailyDose(S.strength, dose, dosesPerDay)) D
      return D * MMEConversionFactor(S.ingredient, D)
```

Similarly, the Organism Taxonomy Supplement example defines the genus and species that SNOMED CT organism concepts roll up to, as `Coding`-valued properties. The following functions return the genus or species of an organism, and determine whether two organisms are the same, based on the classification:
{:.new-content}

```cql
define "Organism Taxonomy":
  singleton from (
    [CodeSystem] C
      where C.url = 'http://hl7.org/fhir/uv/cql/CodeSystem/organism-taxonomy-example'
        and C.supplements = 'http://snomed.info/sct'
  )

define fluent function rollUp(organism System.Code, propertyCode String):
  singleton from (
    ("Organism Taxonomy".concept) C
      where organism.system = 'http://snomed.info/sct'
        and organism.code = C.code
      return singleton from (
        C.property P
          where P.code = propertyCode
          return FHIRHelpers.ToCode(P.value as FHIR.Coding)
      )
  )

define fluent function genus(organism System.Code):
  organism.rollUp('roll-up-genus')

define fluent function species(organism System.Code):
  organism.rollUp('roll-up-species')

define fluent function isSameOrganism(organism System.Code, other System.Code):
  organism ~ other
    or organism.species() ~ other.species()
    or (
      organism.species() is null
        and other.species() is null
        and organism.genus() is not null
        and organism.genus() ~ other.genus()
    )
```

Note that a supplement typically defines properties for only some of the concepts of a code system, so logic that uses a supplement needs to account for concepts the supplement does not define (in these examples, the functions return null), as well as concepts for which a property is not present (e.g. the species of an organism identified only at the genus level).
{:.new-content}

#### Post-coordinated Expressions
{: #post-coordinated-expressions .new-content}

Some code systems allow a concept to be represented by a _post-coordinated expression_ that combines codes, rather than by a single pre-coordinated code, such as a SNOMED CT expression that refines a concept with additional attributes, or an ICD-11 cluster that combines a stem code with extension codes. Where a code system supports post-coordination, the expression is the value of the `code` of the Coding, and so it is the value of the `code` element of the CQL Code that the Coding is converted to.
{:.new-content}

The CQL equal (`=`) and equivalent (`~`) operators compare codes by their code system and code values, without any knowledge of the code system. Because the same concept can often be written as more than one expression (for example, with the parts of the expression in a different order), two expressions for the same concept will only compare as equal if they are written the same way. To address this, code systems may define a _normalized form_ for post-coordinated expressions (for example, ICD-11 defines rules for the order of the codes in a cluster). When post-coordinated expressions in both the data and the logic are in the normalized form defined by the code system, code-based comparison can be used for most post-coordinated expressions.
{:.new-content}

However, a normalized form does not address every case. Determining whether two expressions represent the same concept, or whether one expression is subsumed by another, may require inferencing using the definitions of the code system (for example, when a SNOMED CT expression refines a concept with attributes that are already implied by a more specific concept). Similarly, value set membership (the `in` operator) for a post-coordinated expression generally cannot be determined from an expansion that lists only pre-coordinated codes.
{:.new-content}

Implementing systems therefore need to ensure that post-coordinated expressions are handled appropriately for the code systems they support. Typically this involves using a terminology server that understands the code system, both to normalize expressions in the data before evaluation, and to perform membership testing (such as with the `$validate-code` operation) rather than relying on value set expansions. Artifact authors using code systems that support post-coordination should be aware of these considerations, and should document any expectations about how post-coordinated expressions in the data are represented.
{:.new-content}

### Date, Time, and DateTime Values

Comparing `Date` and `DateTime` values results in implicit conversion of the `Date` to a `DateTime` with `null` components, and this can lead to unexpected partial comparison cases. Authors should be explicit about precision when comparing `Date` and `DateTime` values, as comparing with mismatched precision can yield `null` results (which are often interpreted as `false`). In most cases, using `day of` precision is appropriate when comparing a `Date` and a `DateTime`.

In addition, authors should consider using `day of` when comparing between events within a specific period (such as within the measurement period) and date values are clinically appropriate, and should consider using `minute of` or `second of` precision when comparing between events where time values are clinically appropriate.

For more information on `Date`, `DateTime`, and `Time` comparison, see [Comparing Dates and Times](https://cql.hl7.org/02-authorsguide.html#comparing-dates-and-times) in the CQL Author's Guide.

> Note that a new feature of CQL 2.0, [_default comparison precision_](https://cql.hl7.org/03-developersguide.html#defaultcomparisonprecision), may be useful in supporting this best practice.

### Interval Calculations
{: #interval-calculations .new-content}

See [Interval Values](https://cql.hl7.org/02-authorsguide.html#interval-values) in the CQL Author's Guide for a discussion of intervals and the available operations in CQL generally.
{:.new-content}

Within FHIR specifically, interval-valued elements are common, and the following helper functions are defined in the [FHIRCommon](Library-FHIRCommon.html) library to facilitate access to time-valued elements as intervals and interval components, simplifying the use of FHIR resource elements in CQL timing phrases:
{:.new-content}

* {:.new-content} `.toInterval()`: Converts a choice of FHIR timing types (`date`, `dateTime`, `instant`, `Period`, `Age`, and `Range`) to an `Interval<DateTime>`. An `Age` or `Range` is converted to the interval during which the patient was that age, or in that range of ages. A single interval cannot be computed from a `Timing` or `string`, so the function raises an error for those types.
* {:.new-content} `.earliest()`: Converts a choice of FHIR timing types (`dateTime`, `Period`, `Age`, and `Range`) to the earliest `DateTime`, i.e. the start of the interval if it has one, otherwise the end
* {:.new-content} `.latest()`: Converts a choice of FHIR timing types (`dateTime`, `Period`, `Age`, and `Range`) to the latest `DateTime`, i.e. the end of the interval if it has one, otherwise the start
* {:.new-content} `.hasStart()`: Determines whether an interval has a starting boundary (i.e. the start is not null, and is not the minimum `DateTime` value)
* {:.new-content} `.hasEnd()`: Determines whether an interval has an ending boundary (i.e. the end is not null, and is not the maximum `DateTime` value)
* {:.new-content} `.startOfDay()`: Returns midnight at the start of the date of a `DateTime`, with the precision and timezone offset of the `DateTime` (e.g. `@2024-01-10T20:30-05:00.startOfDay()` is `@2024-01-10T00:00-05:00`)
* {:.new-content} `.endOfDay()`: Returns the last instant of the date of a `DateTime`, at the precision and with the timezone offset of the `DateTime` (e.g. `@2024-01-10T20:30-05:00.endOfDay()` is `@2024-01-10T23:59-05:00`)

For example:
{:.new-content}

```cql
define "Procedures During Measurement Period":
  [Procedure] P
    where P.status = 'completed'
      and P.performed.toInterval() during "Measurement Period"

define "Administrations Starting During Measurement Period":
  [MedicationAdministration] A
    where A.status = 'completed'
      and A.effective.earliest() during "Measurement Period"

define "Encounters Without An End":
  [Encounter] E
    where not E.period.toInterval().hasEnd()
```
{:.new-content}

The `startOfDay()` and `endOfDay()` functions take the date of the value in its own timezone offset, so they find the day boundaries where the value was recorded, rather than where the logic is evaluated (see [Timezone and Timezone Offset Handling](#timezone-and-timezone-offset-handling)), and they preserve the precision of the value, so that comparing the result with values at that precision does not produce an uncertain result. For example, to find encounters with an observation made on the calendar date on which the encounter started:
{:.new-content}

```cql
define "Encounters With Observation On Day Of Arrival":
  [Encounter] E
    let arrival: start of E.period.toInterval()
    with [Observation] O
      such that O.effective.toInterval() starts during Interval[arrival.startOfDay(), arrival.endOfDay()]
```
{:.new-content}

### Temporal Accessors
{: #temporal-accessors .new-content}

The timing-valued elements of FHIR resources differ from resource to resource, both in their names (e.g. `Encounter.period`, `Procedure.performed[x]`, `Observation.effective[x]`, `ServiceRequest.occurrence[x]`) and in their types (many are choices of types). As described in [Do Not Duplicate CQL Capabilities](conventions.html#do-not-duplicate-cql-capabilities), rather than defining functions that wrap timing phrases, logic can make use of _accessor_ functions that answer the resource-specific question of which element carries the relevant time, and use CQL timing phrases for the comparison.
{:.new-content}

A _temporal accessor_ pattern applies this approach consistently across the FHIR resources, using two fluent functions defined for each resource type, similar to the `relevantPeriod`, `relevantDatetime`, and `authorDatetime` attributes of the [Quality Data Model (QDM)](https://ecqi.healthit.gov/qdm):
{:.new-content}

* {:.new-content} `relevantPeriod()`: The clinically relevant time frame for the record, as an `Interval<DateTime>` (for records that are relevant at a point in time, the interval begins and ends at that point)
* {:.new-content} `authorDateTime()`: When the record was authored, as a `DateTime`

These functions are defined for the following resource types, in the library indicated:
{:.new-content}

|Resource Type|Library|relevantPeriod()|authorDateTime()|
|---|---|---|---|
|AllergyIntolerance|[ConditionCommon](Library-ConditionCommon.html)|From the onset, asserted, or recorded date (see `relevantDate()`) through abatement|`recordedDate`|
|Condition|[ConditionCommon](Library-ConditionCommon.html)|From the onset, asserted, or recorded date (see `relevantDate()`) through abatement|`recordedDate`|
|DiagnosticReport|[ObservationCommon](Library-ObservationCommon.html)|`effective.toInterval()`|`issued`|
|Encounter|[EncounterCommon](Library-EncounterCommon.html)|`period.toInterval()`|(no corresponding element)|
|Immunization|[MedicationCommon](Library-MedicationCommon.html)|`occurrence.toInterval()`|`recorded`|
|Observation|[ObservationCommon](Library-ObservationCommon.html)|`effective.toInterval()`|`issued`|
|Procedure|[ServiceCommon](Library-ServiceCommon.html)|`performed.toInterval()`|(no corresponding element in R4)|
|ServiceRequest|[ServiceCommon](Library-ServiceCommon.html)|`occurrence.toInterval()`|`authoredOn`|
|DeviceRequest|[ServiceCommon](Library-ServiceCommon.html)|`occurrence.toInterval()`|`authoredOn`|
|DeviceUseStatement|[ServiceCommon](Library-ServiceCommon.html)|`timing.toInterval()`|`recordedOn`|
|MedicationRequest|[MedicationCommon](Library-MedicationCommon.html)|(not defined; the clinically relevant period depends on the dosage and dispense information, see [Medication Patterns](patterns-medications.html))|`authoredOn`|
{: .grid .new-content}

Where the `relevantPeriod()` function uses `toInterval()`, a date or dateTime value results in an interval that begins and ends at that point, and a `Timing` or `string` value results in an error (see [Interval Calculations](#interval-calculations)). The `authorDateTime()` function returns the value of the element as a `DateTime`.
{:.new-content}

With these accessors, timing criteria can be expressed consistently across resource types (the examples assume that the libraries defining the accessors for each resource type are included):
{:.new-content}

```cql
define "Colonoscopy Performed During Measurement Period":
  [Procedure: "Colonoscopy"] P
    where P.status = 'completed'
      and P.relevantPeriod() ends during "Measurement Period"

define "Retinal Exam Ordered During Visit":
  [ServiceRequest: "Diabetic Retinal Exam"] SR
    with [Encounter: "Outpatient Visit"] E
      such that SR.authorDateTime() during E.relevantPeriod()

define "HbA1c Resulted After Visit":
  [Observation: "HbA1c Laboratory Test"] O
    with [Encounter: "Outpatient Visit"] E
      such that O.relevantPeriod() starts after end of E.relevantPeriod()
        and O.authorDateTime() 30 days or less after end of E.relevantPeriod()
```
{:.new-content}

Note that the second example compares when a request was authored to the period of an encounter, which is a different question from when the requested service was (or is to be) performed, and that the distinction is visible in the logic.
{:.new-content}

This pattern has both advantages and disadvantages:
{:.new-content}

* {:.new-content} **Consistency:** Timing criteria are expressed the same way regardless of the resource type, and authors do not need to know the name or the types of the timing element of each resource.
* {:.new-content} **Familiarity:** The pattern is similar to QDM, which may simplify the transition of logic, and of authors, from QDM to FHIR.
* {:.new-content} **Visibility of decisions:** The distinction between when something happened and when it was recorded is explicit in the logic.
* {:.new-content} **Hidden mappings:** The element that carries the time is not visible in the logic, so reviewers need to know the definition of the accessor for each resource type, and the definition may not match the intent of a particular artifact (e.g. whether the relevant period of a Condition should begin at onset or at diagnosis).
* {:.new-content} **Not every resource has an obvious mapping:** For some resource types, such as MedicationRequest, the clinically relevant period depends on other information (e.g. dosage and dispense information), and for others there is no element corresponding to one of the accessors.
* {:.new-content} **Retrievability:** Because the accessors are function calls, timing criteria expressed using them may not be represented as date filters in the data requirements of an artifact (see [Authoring for Retrievability](#authoring-for-retrievability)).

> **STU Note:** We seek feedback on the use of the temporal accessor pattern. Specifically, are the `relevantPeriod()` and `authorDateTime()` functions defined in the area libraries (such as EncounterCommon and ObservationCommon) useful for the consistent expression of timing criteria, and should they be defined for additional resource types? Are the definitions for each resource type appropriate, and what definitions should be used for resource types without an obvious mapping (such as MedicationRequest)? Do the advantages of consistency outweigh the disadvantage of the mapping not being visible in the logic?
{:.stu-note .new-content}

### Timezone and Timezone Offset Handling

In CQL generally, logic is always evaluated with an _evaluation request timestamp_ that is used to ensure consistent and deterministic behavior of expressions that involve time. In particular, the result of the `Now`, `Today`, and `TimeOfDay` functions are based on the evaluation request timestamp, so that they always return the same value within a given evaluation request, and that value is relative to the request, not to the server evaluating the logic.

In addition, all operations on `DateTime` values are defined to take timezone offset information into account. When `DateTime` values are constructed without a timezone offset, the timezone offset of the evaluation request timestamp is used. Whenever two `DateTime` values are compared to at least hour precision, they are normalized to (i.e. converted to the same timezone offset as) the timezone offset of the evaluation request timestamp.

This behavior is critical for clinical logic for two reasons:

1. Like any application involving datetime data that may be collected in different locations (and therefore in different timezone offsets), accurate comparison requires that datetimes be converted to a consistent timezone offset
2. Clinical logic often cares when _midnight_ happens, so that calculations such as "on hospital day 2" can be performed correctly. Logic that is looking for when a "day" boundary has elapsed often has to be performed based on the originating location of the data, because "midnight" in a hospital in Kansas is not the same "midnight" as the data center in Virginia that is hosting the application.

For these reasons it is critical that the client timezone offset be communicated correctly between the client and the server, and this implementation guide provides the following facilities to support this:

1. The CQL evaluation operations define a `timestamp` parameter (e.g. [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) and [$cql](OperationDefinition-cql-cql.html)) to allow the client to set the timestamp explicitly.
2. It is strongly recommended that all communication between clients and servers making use of CQL logic use headers to communicate timezone information as recommended in the [Client Timezone](https://hl7.org/fhir/R4/http.html#timezones) topic in the FHIR specification.

To determine day boundaries in the timezone offset of the data, rather than of the evaluation, use the FHIRCommon `startOfDay()` and `endOfDay()` functions (see [Interval Calculations](#interval-calculations)), and see [Hospital Days](patterns-encounter.html#hospital-days) for an example.
{:.new-content}

See also: [Constructing Date and Time Values](https://cql.hl7.org/02-authorsguide.html#constructing-datetime-values) in the CQL specification

### Time-Valued Quantities
{: #time-valued-quantities}

For time-valued quantities, in addition to the definite duration UCUM units, CQL defines calendar duration keywords to support calendar-based durations and arithmetic. For example, UCUM defines an annum ('a') as 365.25 days, whereas the year ('year') duration in CQL is specifically a calendar year. This difference is important, especially when performing calendar arithmetic.

For example, if we take a DateTime and subtract a calendar year

```cql
@2019-01-01T05:00:00 - 1 year
```

This results in `2018-01-01T05:00:00`

However, if we take the same DateTime and subtract a UCUM annum

```cql
@2019-01-01T05:00:00 - 1 'a'
```

This results in a run-time error because a UCUM annum is defined as 365.25 days and this value should never be used for calendar arithmetic. If this is truly the intended calculation, authors must convert the annum to seconds:

```cql
@2019-01-01T05:00:00 - convert 1 'a' to 's'
```

This results in `2017-12-31T23:00:00`.

Note carefully that when implicitly converting FHIR `Duration` values to CQL, a UCUM `annum` is converted to a calendar year, and a UCUM `mo` is converted to a calendar month. This is because when years and months appear in FHIR durations, it is almost universally the intent that they represent calendar durations, rather than definite-time durations:

```cql
Patient.birthDate + (Condition.onset as Age)
```

If the duration value in FHIR truly represents a definite-time duration, conversion to seconds is required in order to perform the date/time calculation.

See the definition of the [Quantity](https://cql.hl7.org/02-authorsguide.html#quantities) type in the CQL Author's Guide, as well as the [Date/Time Arithmetic](https://cql.hl7.org/02-authorsguide.html#datetime-arithmetic) discussion for more information. This behavior is inherited from FHIRPath and described in the [Use of FHIR Quantity](https://hl7.org/fhir/R4/fhirpath.html#quantity) topic in the FHIRPath topic in the base FHIR specification.

### Missing Information

Because clinical information is often incomplete, CQL provides constructs and support for representing and dealing with _unknown_ or missing information. In FHIR, when the value of an element is not present, accessing that element will result in a `null`:

```cql
MedicationRequest.doNotPerform
```

Given an instance of a MedicationRequest resource that does not have a `doNotPerform` element specified, the above expression will return `null`. In general, `null` results will _propagate_ through operations. For example:

```cql
MedicationRequest.doNotPerform = false
```

If the MedicationRequest instance does not have a `doNotPerform` element, this expression will return `null`. When a `null` result is encountered in the evaluation of a criteria (such as a `where` clause), it will be interpreted as `false`. For this reason, best-practice when comparing boolean-valued elements such as `doNotPerform` is to use the `is true | false` predicate test:

```cql
[MedicationRequest] MR
  where MR.doNotPerform is not true
```

This pattern ensures that whether the instance does not have a doNotPerform element, or the doNotPerform element is false, the result of the expression is true, correctly accounting for the potential missing information.

Another common case encountered in FHIR is the use of an `unknown` code in terminology-valued elements:

```cql
MedicationRequest.status = 'unknown'
```

This is a special-case of characterizing missing information within FHIR resources. To treat this `status` value as a null, the following pattern can be used:

```cql
if MedicationRequest.status = 'unknown' then null else MedicationRequest.status
```

Authors should consider the impact of missing information on the evaluation of an artifact and, where appropriate, describe how missing information affects the results of the logic. For example, in a prior authorization or coverage determination, a requirement that is not met because the necessary information was not provided is a very different outcome from a requirement that is not met because the information provided does not satisfy it, and logic can distinguish these cases by testing for the presence of the information separately from testing its value.
{:.new-content}

When CQL results are represented in FHIR (for example, in the results of an operation such as [Library/$evaluate](OperationDefinition-cql-library-evaluate.html)), a CQL `null` is represented using a [data-absent-reason]({{site.data.fhir.ver.ext}}/StructureDefinition-data-absent-reason.html) extension with a code of `unknown` (see [FHIR Type Mapping](conformance.html#fhir-type-mapping)). Conversely, FHIR data may use the data-absent-reason extension with other codes to indicate why a value is missing (e.g. `asked-unknown`, `asked-declined`, `not-asked`, or `masked`). An element with a data-absent-reason extension and no value is present, but its value is `null`, so CQL treats all such values as unknown, regardless of the reason. Logic that needs to distinguish the reason a value is missing must take account of it explicitly, and the `absentReason()` function defined in the [FHIRCommon](Library-FHIRCommon.html) library can be used to access the data-absent-reason of any element:
{:.new-content}

```cql
define "Birth Date Declined":
  Patient.birthDate.absentReason() = 'asked-declined'
```
{:.new-content}

> NOTE: Some resources define a dedicated element to indicate why a value is missing, rather than using the extension, such as the `dataAbsentReason` element of Observation, which is used when the `value[x]` element is not present.
{:.new-content}

Because recording the reason information is missing can add burden for the users of the systems providing data, logic should only depend on specific data-absent-reasons where the distinction is material to the intent of the artifact, and should produce appropriate results when no reason is recorded.
{:.new-content}

For more information about dealing with Missing Information in CQL in general, see the [Missing Information](https://cql.hl7.org/02-authorsguide.html#missing-information) topic in the CQL Author's Guide.

### Activity Extent
{: #activity-extent}

FHIR offers several possibilities for describing _what_ activity (i.e. request or event) is being performed (e.g. the `code` element of a Procedure, or the `medication` element of a MedicationRequest):

1. Specify a particular code
2. Specify a higher-level code that includes all the concepts by subsumption
3. Specify the items with a value set (via the `codeOptions` extension)
4. Specify a protocol
5. Use a RequestGroup to group items
6. Use the basedOn element rather than coding the activity

These approaches allow for the _extent_ of an activity to be defined:

#### Specific Code

The first two approaches make use of terminology to define the extent of an activity, and are the most common approach. The code in a terminology may identify a single, precise concept, or it may identify a class of concepts, such as a type of procedure, or a class of medications.

For example, the following MedicationAdministration indicates a specific drug:

```json
{
  "resourceType" : "MedicationAdministration",
  ...,
  "medicationCodeableConcept" : {
      "coding" : [{
          "system" : "http://www.nlm.nih.gov/research/umls/rxnorm",
          "code" : "1116635",
          "display" : "ticagrelor 90 MG Oral Tablet"
      }]
  },
  ...
}
```

As opposed to specifying only a concept code:

```json
{
  "resourceType" : "MedicationAdministration",
  ...,
  "medicationCodeableConcept" : {
      "coding" : [{
          "system" : "http://www.nlm.nih.gov/research/umls/rxnorm",
          "code" : "11289",
          "display" : "warfarin"
      }]
  },
  ...
}
```

Retrieving resources with codes specified using these approaches can be accomplished with a simple [Retrieve](https://cql.hl7.org/02-authorsguide.html#filtering-with-terminology):

```cql
define "Antithrombotic Therapy Administered":
  [MedicationAdministration: "Antithrombotic Therapy"] AntithromboticTherapy
    where AntithromboticTherapy.isCompleted()
      and AntithromboticTherapy.isInpatient()
```
{:.modified-content}

This example retrieves `MedicationAdministration` resources that have a code in the `Antithrombotic Therapy` value set, a status of `completed`, and a category of `inpatient`. The `isCompleted()` and `isInpatient()` functions are defined in the [MedicationCommon](Library-MedicationCommon.html) library; see [Medication Patterns](patterns-medications.html).
{:.modified-content}

#### Code Options

The third approach (specifying the items with a value set) is enabled through the use of the [codeOptions]({{site.data.fhir.ver.ext}}/StructureDefinition-codeOptions.html) extension. Rather than specifying a code, this extension is used to indicate that the activity may be any one of the codes in the value set:

```json
{
  "resourceType" : "MedicationAdministration",
  ...,
  "medicationCodeableConcept" : {
      "extension" : [{
          "url" : "http://hl7.org/fhir/StructureDefinition/codeOptions",
          "valueCanonical" : "http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.62"
      }],
      "text" : "Value Set: Antithrombotic Therapy for Ischemic Stroke"
  },
  ...
}
```

When this pattern is used in FHIR resources, the CQL needs to take this into account by determining the extent of the activity, using the `toActivityExtent()` function:
{:.modified-content}

```cql
define "Antithrombotic Therapy Class Administered":
  [MedicationAdministration] Administered
    where Administered.medication.toActivityExtent() = "Antithrombotic Therapy"
      and Administered.isCompleted()
      and Administered.isInpatient()
```
{:.modified-content}

This example retrieves `MedicationAdministration` resources that use the `codeOptions` extension to specify a candidate medication in the `Antithrombotic Therapy` value set, a status of `completed`, and a category of `inpatient`.
{:.modified-content}

The `toActivityExtent()` function returns the extent of the activity: if the `codeOptions` extension is present, the value set it references, as a CQL ValueSet; otherwise, the CodeableConcept itself. Note that `"Antithrombotic Therapy"` is a CQL ValueSet, which is identified by the canonical URL of the value set (its `id` is the canonical URL, not a FHIR resource id), so the comparison is true when the `codeOptions` extension references the same value set (and the same version, if a version is specified).
{:.new-content}

NOTE: See [Terminology Functions](#terminology-functions) for a description of the `toActivityExtent()` and `codeOptions()` functions defined in the FHIRCommon library.
{:.modified-content}

To ensure both approaches are accounted for, these two expressions would then be used together:

```cql
define "Antithrombotics Administered":
  "Antithrombotic Therapy Administered"
    union "Antithrombotic Therapy Class Administered"
```

> NOTE: Profile-informed authoring exposes elements that have a `codeOptions` extension using a Choice of `CodeableConcept` and `ValueSet`, which is then translated as a union, accounting for both cases as part of profile-informed authoring.

#### Structural Options

The other three approaches make use of structures such as PlanDefinition, RequestGroup, and the relationships between events and requests to establish the extent of an activity. See the [Clinical Guidelines](https://hl7.org/fhir/uv/cpg) implementation guide for more information on using these approaches to characterize and manage the extent of activities.

### Negation in FHIR
{: #negation-in-fhir}

The [HL7 Cross-Paradigm Specification: Representing Negatives](https://www.hl7.org/implement/standards/product_brief.cfm?product_id=592) provides guidance and best practices for the representation of pertinent negatives and other negative semantics in clinical information. The following sections describe how these best practices may be represented in FHIR resources and profiles, as well as guidance for accessing negated information in CQL.

For an example of a set of profiles following these best practices to support the representation of negation in FHIR, see the [negation profiles](https://fhir.org/guides/onc/us-quality-core/0.5.0/en/negation.html) in US Quality Core. 
{:.modified-content}

In summary, negation statements typically cover three different use cases:

1. Documentation that an event did not occur
2. Documentation that an activity should not be performed (i.e. is prohibited)
3. Documentation that a requested activity was not performed

The following table summarizes how each of these use cases is represented in the base FHIR resources:
{:.new-content}

|Use Case|Resources|Representation|
|---|---|---|
|Event did not occur|Procedure, Immunization, MedicationAdministration, Communication|A `status` of `not-done`, with the reason in `statusReason`|
|Event did not occur|MedicationDispense|A `status` of `declined`, with the reason in `statusReason`|
|Activity is prohibited|ServiceRequest, MedicationRequest, CommunicationRequest|A `doNotPerform` of `true`, with the reason in `reasonCode`|
|Activity is prohibited|DeviceRequest|The `DeviceRequest.doNotPerform` cross-version modifier extension with a value of `true`, with the reason in `reasonCode` (see [Service and Device Patterns](patterns-service.html#service-modifier-elements))|
|Requested activity was not performed|Any request resource (e.g. ServiceRequest, MedicationRequest, DeviceRequest)|A fulfillment Task with a `status` of `rejected`, with the reason in `statusReason` (see [Rejected Requests](#rejected-requests))|
{: .grid .new-content}

In each case, the activity that did not occur, or should not be performed, is identified by the code element of the resource, which may specify a value set using the `codeOptions` extension (see [Activity Extent](#activity-extent)).
{:.new-content}

Given the representation of negative information in FHIR, two commonly used patterns for negation in clinical logic are:

* Absence of evidence for a particular event
* Documentation of an event not occurring (represented as one of the above 3 use cases), together with a reason

For the purposes of clinical reasoning, when looking for documentation that a particular event did not occur, it must
be documented with a reason in order to meet the intent. If a reason is not part of the intent, then the absence of
evidence pattern should be used, rather than documentation of an event not occurring.

To address the reason an action did not occur (negation rationale), clinical logic must define the event it expects to occur
using appropriate terminology to identify the kind of event (using a value set or direct-reference code), and then use
additional criteria to indicate that the event did not occur, as well as identifying a reason.

The following examples illustrate methods to indicate (a) presence of evidence of an action, (b) absence of evidence
of an action, and (c) negation rationale for not performing an action. In each case, the "action" is an administration
of medication included within a value set for "Antithrombotic Therapy".

#### Presence
{: #presence}

Evidence that "Antithrombotic Therapy" (defined by a medication-specific value set) was administered:

```cql
define "Antithrombotic Administered":
  [MedicationAdministration: "Antithrombotic Therapy"] AntithromboticTherapy
    where AntithromboticTherapy.isCompleted()
      and AntithromboticTherapy.isInpatient()
```
{:.modified-content}

#### Absence
{: #absence}

No evidence that "Antithrombotic Therapy" medication was administered:

```cql
define "No Antithrombotic Therapy":
  not exists (
    [MedicationAdministration: "Antithrombotic Therapy"] AntithromboticTherapy
      where AntithromboticTherapy.isCompleted()
        and AntithromboticTherapy.isInpatient()
  )
```
{:.modified-content}

#### Negation Rationale
{: #negation-rationale}

Evidence that "Antithrombotic Therapy" medication administration did not occur for an acceptable medical reason as
defined by a value set referenced by the clinical logic (i.e., negation rationale):

```cql
define "Antithrombotic Not Administered":
  [MedicationAdministration: "Antithrombotic Therapy"] NotAdministered
    where NotAdministered.isNotDone()
      and NotAdministered.statusReason in "Medical Reason"
```
{:.modified-content}

In this example for negation rationale, the logic looks for a member of the value set "Medical Reason" as the rationale
for not administering any of the anticoagulant and antiplatelet medications specified in the "Antithrombotic Therapy"
value set.

As discussed in the [Activity Extent](#activity-extent) section, to represent "Antithrombotic Therapy Not Administered", implementing systems can use the [`codeOptions`]({{site.data.fhir.ver.ext}}/StructureDefinition-codeOptions.html) extension on the `MedicationAdministration.medication` element to reference the "Antithrombotic Therapy" value set, and set the status to `not-done`. This MedicationAdministration then represents the statement that a provider did not administer any of the medications in the "Antithrombotic Therapy" value set.
{:.modified-content}

When this pattern is used in FHIR resources, the CQL needs to take this into account by determining the extent of the activity, using the `toActivityExtent()` function:
{:.modified-content}

```cql
define "Antithrombotic Class Not Administered":
  [MedicationAdministration] NotAdministered
    where NotAdministered.medication.toActivityExtent() = "Antithrombotic Therapy"
      and NotAdministered.isNotDone()
      and NotAdministered.statusReason in "Medical Reason"
```
{:.modified-content}

To ensure both cases are accounted for, these two expressions would then be used together:

```cql
define "Antithrombotics Not Administered":
  "Antithrombotic Not Administered"
    union "Antithrombotic Class Not Administered"
```

This approach ensures that the logic will retrieve negated activities whether they are recorded as singular activities (i.e. with a code from the value set) or as indications that none of the activities were performed (i.e. with a reference to a value set).

> NOTE: The two extents should not contradict each other. A statement that none of the medications in a value set were administered should not be recorded alongside an administration of a member of that value set during the same period, and logic that encounters both should treat the positive record as the more specific evidence (or, depending on the intent of the logic, as an inconsistency in the data).
{:.new-content}

The same patterns apply to each of the event resources listed above. For example, documentation that a communication did not occur, for an acceptable reason, uses the Communication resource, identified by its `topic`, with a status of `not-done` (see [Communication](patterns-service.html#communication)):
{:.new-content}

```cql
define "Abnormal Result Not Communicated":
  [Communication: "Abnormal Laboratory Result Notification"] NotCommunicated
    where NotCommunicated.status = 'not-done'
      and NotCommunicated.statusReason in "Medical Reason"
```
{:.new-content}

#### Prohibited Activities

Evidence that "Antithrombotic Therapy" medication was prohibited for an acceptable medical reason makes use of the appropriate `Request` resource:

```cql
define "Antithrombotic Therapy Prohibited":
  [MedicationRequest: "Antithrombotic Therapy"] Prohibited
    where Prohibited.isActive()
      and Prohibited.doNotPerform is true
      and Prohibited.reasonCode in "Medical Reason"
```
{:.modified-content}

This example retrieves `MedicationRequest` resources with a code in the `Antithrombotic Therapy` value set that have a status of `active`, a doNotPerform of `true`, and a reasonCode in the `Medical Reason` value set. The `reasonCode` element of MedicationRequest captures the reason for ordering, or not ordering, the medication.
{:.modified-content}

As with negation of events, the extent of the activity can be accounted for by searching for instances that make use of the `codeOptions` extension.

#### Rejected Requests

Evidence that a proposal to administer "Antithrombotic Therapy" was rejected for an acceptable medical reason makes use of the `Task` resource:

```cql
define "Antithrombotic Therapy Requested":
  [MedicationRequest: "Antithrombotic Therapy"] MR
    where MR.isActive()
      and MR.doNotPerform is not true

define "Antithrombotic Therapy Rejected":
  "Antithrombotic Therapy Requested" MR
    where exists (
      (MR.fulfillmentTasks()) T
        where T.status = 'rejected'
          and T.statusReason in "Medical Reason"
    )
```
{:.modified-content}

This example retrieves "Antithrombotic Therapy Requested" resources that have a fulfillment Task with a status of `rejected` and a statusReason in the `Medical Reason` value set.
{:.modified-content}

A fulfillment Task may be a separate resource whose `focus` references the request, or, where a source system does not track fulfillment independently of the request, it may be contained within the request (see the discussion of fulfillment in the [Request pattern](https://hl7.org/fhir/R4/request.html)). The `fulfillmentTasks()` function defined in the [FHIRCommon](Library-FHIRCommon.html) library for each of the request resources that may be rejected in this way (CommunicationRequest, DeviceRequest, MedicationRequest, RequestGroup, and ServiceRequest) returns both: the Tasks with a code of `fulfill` whose `focus` references the request (verifying the type of the request from the reference), and the Tasks with a code of `fulfill` that are contained within the request.
{:.new-content}

As with negation of events, the extent of the activity can be accounted for by searching for request instances that make use of the `codeOptions` extension.

Note that because a rejected task may appear on any request, whenever logic is searching for a positive request, it must ensure that there is not an associated rejection:

```cql
define "Antithrombotic Therapy Requested":
  [MedicationRequest: "Antithrombotic Therapy"] MR
    where MR.isActive()
      and MR.doNotPerform is not true
      and not exists ((MR.fulfillmentTasks()) T where T.status = 'rejected')
```
{:.modified-content}

To make this check easier, the FHIRCommon library also defines, for each of these request resources, an `isRejected()` function, which returns true if the request has a fulfillment Task (either separate or contained) with a status of `rejected`, and a `notRejected()` function, which returns the requests in the given list that have not been rejected:
{:.new-content}

```cql
define "Antithrombotic Therapy Requested":
  (
    [MedicationRequest: "Antithrombotic Therapy"] MR
      where MR.isActive()
        and MR.doNotPerform is not true
  ).notRejected()
```
{:.new-content}

Applying `notRejected()` to the result of the query, rather than to the retrieve, keeps the criteria of the query in a form that data access layers can use to optimize data retrieval (see [Authoring for Retrievability](#authoring-for-retrievability)). Note also that the `fulfillmentTasks()` and `notRejected()` functions retrieve Task resources, and so introduce a data requirement for fulfillment Tasks into any artifact that uses them.
{:.new-content}

> **STU Note:** We seek comment on whether the use of Task to represent the rejection of a request should be adopted generally. Specifically, are implementers using Tasks to reject requests in this way, and is the overhead of having to check that every positive request is not rejected (whether using the `notRejected()` functions or otherwise) worth it? Is there an alternative approach? For example, authoring tools and CQL-to-ELM translators could warn authors when logic tests for a positive request without checking for rejection. This pattern is also used by the [Task Rejected](https://fhir.org/guides/onc/us-quality-core/0.5.0/en/StructureDefinition-us-quality-core-taskrejected.html) profile and the [negation patterns](https://fhir.org/guides/onc/us-quality-core/0.5.0/en/negation.html) of US Quality Core, and feedback from communities defining patterns for requests, such as US Core and the International Patient Summary (IPS), is particularly welcome.
{:.stu-note .modified-content}
