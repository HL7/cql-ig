{:toc}

{: #conventions}

This topic collects conventions and best practices for authoring Clinical Quality Language (CQL) that encourage consistency, readability, maintainability, and reusability of CQL-based knowledge artifacts. The conventions are drawn from the following sources:

* The formatting conventions and best practices published as part of the CQL specification
* The naming conformance requirements established by this implementation guide
* Naming best practices for declarations in shared libraries
* {:.new-content} Best practices for organizing logic into layers and libraries, and for defining fluent functions

### Formatting Conventions
{: #formatting-conventions}

The CQL specification publishes [Formatting Conventions](https://cql.hl7.org/14-g-formattingconventions.html) that describe syntactic conventions and best practices for authoring CQL, including:

* [Case-Related Conventions](https://cql.hl7.org/14-g-formattingconventions.html#case-related-conventions), such as the casing of keywords, type names, and identifiers
* [Spacing Conventions](https://cql.hl7.org/14-g-formattingconventions.html#spacing-conventions), such as indentation and the use of whitespace around operators
* Conventions for operators and functions, literals, and queries
* [Best Practices](https://cql.hl7.org/14-g-formattingconventions.html#best-practices) for alias names, date and time comparisons, and direct-reference codes

Authors of CQL-based knowledge artifacts should follow these conventions, except where this implementation guide establishes more specific requirements.

### Naming Conventions
{: #naming-conventions}

This implementation guide establishes the following conformance requirements related to naming in CQL libraries and the FHIR Library resources that contain them:

|Construct|Requirement|
|----|----|
|Library names|[Conformance Requirement 2.1 (Library Declaration)](using-cql.html#conformance-requirement-2-1) and [Conformance Requirement 4.2 (Library Name and URL)](conformance.html#conformance-requirement-4-2)|
|Library-level identifiers (expressions, functions, parameters, code systems, value sets, concepts, and codes)|[Conformance Requirement 2.13 (Library-level Identifiers)](using-cql.html#conformance-requirement-2-13)|
|Fluent functions|[Fluent Functions](using-cql.html#fluent-functions)|
|Data type names|[Conformance Requirement 2.14 (Data Type Names)](using-cql.html#conformance-requirement-2-14)|
|Element names|[Conformance Requirement 2.15 (Element Names)](using-cql.html#conformance-requirement-2-15)|
|Aliases and argument names|[Conformance Requirement 2.16 (Aliases and Argument Names)](using-cql.html#conformance-requirement-2-16)|
|Direct-reference codes|[Conformance Requirement 2.11 (Direct Referenced Codes)](using-cql.html#conformance-requirement-2-11)|
{: .grid}

Each conformance requirement in this implementation guide (or, where it combines categories, each item) indicates whether it is a _FHIR-specific requirement_, a _general CQL requirement_, a _FHIR-specific best practice_, or a _general CQL best practice_ (see [Using CQL](using-cql.html)). The general CQL requirements and best practices are not specific to FHIR, and are candidates for inclusion in the CQL specification:
{:.new-content}

* {:.new-content} General CQL requirements: [2.11 (item 1)](using-cql.html#conformance-requirement-2-11), [2.12 (item 2)](using-cql.html#conformance-requirement-2-12), [2.14 (item 2)](using-cql.html#conformance-requirement-2-14), [2.15 (item 1)](using-cql.html#conformance-requirement-2-15), [2.16 (item 1)](using-cql.html#conformance-requirement-2-16), [5.1 (item 3)](using-elm.html#conformance-requirement-5-1), [5.4](using-elm.html#conformance-requirement-5-4)
* {:.new-content} General CQL best practices: [2.2 (item 2)](using-cql.html#conformance-requirement-2-2), [2.3 (items 2 and 3)](using-cql.html#conformance-requirement-2-3), [2.4 (item 1)](using-cql.html#conformance-requirement-2-4), [2.9](using-cql.html#conformance-requirement-2-9), [2.11 (item 2)](using-cql.html#conformance-requirement-2-11), [2.13](using-cql.html#conformance-requirement-2-13), [2.16 (items 2 to 5)](using-cql.html#conformance-requirement-2-16), [4.2 (item 3)](conformance.html#conformance-requirement-4-2), [5.4 (item 4)](using-elm.html#conformance-requirement-5-4)
{:.new-content}

### Naming Best Practices
{: #naming-best-practices}

To ensure that declarations in shared libraries can be clearly understood when used in other contexts, the following best practices apply to naming declarations in shared libraries, in addition to the conformance requirements listed above. This is a curated list that may grow as important distinctions are identified, and feedback is welcome, both on the best practices themselves, and on how they are applied in shared content.

1. Unless there can be no confusion, make clear the type of value returned
    1. e.g. `"Metformin RxNorm Code"`, `"Metformin Value Set"`, `"Metformin Allergy Intolerances"`, `"Metformin Medications"`, `"Renal Dialysis Procedures"`, `"Renal Dialysis Conditions"`
2. When a list of items is returned, use a plural form. When the name is not in plural form, the declaration should return a single item and, where applicable, the name should indicate how that item was selected from the list
    1. e.g. `"Most Recent Systolic Blood Pressure Quantity"`
3. When a quantity (or list of quantities) is returned as a primitive value (e.g. a Decimal), include any qualifying unit in the name
    1. e.g. `"Patient Age in Days"`
4. When a list of resources is filtered or processed, make clear how it is filtered or processed
    1. e.g. `"Active Confirmed Conditions"`
5. When a list of resources is unfiltered (except by the primary code), make this clear with `All`
    1. e.g. `"All Renal Dialysis Procedures"`
6. Non-fluent functions should generally begin with a verb to distinguish them from expression definitions
    1. e.g. `"GetX"`, `"ComputeX"`, `"MapToX"`

> NOTE: These best practices were originally published in the [Naming Best-Practices](https://hl7.org/fhir/us/cql/patterns-overall.html#naming-best-practices) section of the US CQL implementation guide, and are promoted here because they are not realm-specific.

### Library Organization
{: #library-organization .new-content}

Organizing the logic of an artifact into layers, each answering a specific question, separates concerns so that each layer can be reviewed and understood by different audiences for different reasons, and maximizes the reuse of logic across artifacts:
{:.new-content}

|Layer|Answers|Contains|Does not contain|
|---|---|---|---|
|Concepts|What do we mean?|Code system, value set, code, and concept declarations|Any data access or logic|
|Common|How are the concepts accessed?|Accessor and status functions for FHIR resources and elements, such as those in [FHIRCommon](Library-FHIRCommon.html)|Retrieves|
|Elements|Which records count?|Retrieves, together with status, intent, and validity filters|Classification, correlation, or temporal scoping|
|Inferences|What do the records mean?|Clinical classification, correlation of records, and temporal scoping (e.g. relative to a measurement period)|The criteria of the artifact|
|Artifacts|What does the artifact need?|The expressions referenced by the artifact, such as the population criteria of a measure, or the conditions of a recommendation|Anything else|
{: .grid .new-content}

* {:.new-content} **Concepts:** Keeping the terminology used by the logic in one place facilitates terminology review and maintenance, and keeps dependencies clean: concepts depend on nothing else.
* {:.new-content} **Common:** Functions that facilitate access to the elements of FHIR resources (including extensions, slices, and choices), and that test status and similar elements, but that do not access data themselves. Libraries such as FHIRCommon, PatientCommon, EncounterCommon, ConditionCommon, ObservationCommon, ServiceCommon, MedicationCommon, and ClaimCommon are examples. Multiple common libraries may be used to organize logic for sharing, for example by topic area, and libraries may be refactored as sharing patterns are recognized.
* {:.new-content} **Elements:** Context-independent building blocks of data. Keeping retrieves, and the status, intent, and validity filters that determine which records count, in a separate layer simplifies downstream logic, maximizes the reuse of data elements, and keeps all data access in one place, which facilitates data requirements analysis (see [Authoring for Retrievability](patterns.html#authoring-for-retrievability)). A special case of elements is configuration (such as setting-specific criteria or thresholds), which can be kept separate from the other data elements of an artifact.
* {:.new-content} **Inferences:** The use of the building blocks of the Elements layer to establish clinical meaning, such as classification (e.g. whether a blood pressure reading is elevated), correlation (e.g. whether a procedure is related to an encounter), and temporal scoping.
* {:.new-content} **Artifacts:** All and only the expressions referenced by the artifact itself. These expressions are the contract of the artifact, and if they are readable at a glance, a reviewer can check the overall shape of the artifact without reading any computation.

The following guidelines can help establish which layer an expression belongs in:
{:.new-content}

1. {:.new-content} If it contains a retrieve, the retrieve belongs in an element declaration.
2. {:.new-content} If it contains a status, intent, or similar resource-specific validity check, the check belongs in the element declaration.
3. {:.new-content} If it contains clinical classification logic, or references context such as the measurement period, it belongs in an inference declaration.
4. {:.new-content} If it contains any of the above, it does not belong in an artifact declaration.

For example:
{:.new-content}

```cql
// Elements: which records count
define "Essential Hypertension Diagnoses":
  [Condition: "Essential Hypertension"] C
    where C.isActive()
      and C.isVerified()

// Inferences: what the records mean
define "Has Essential Hypertension During Measurement Period":
  exists (
    "Essential Hypertension Diagnoses" C
      where C.prevalencePeriod() overlaps "Measurement Period"
  )

// Artifact: what the artifact needs
define "Initial Population":
  "Has Essential Hypertension During Measurement Period"
```
{:.new-content}

The layers provide a natural way to organize logic into libraries (for example, a concepts library, a common library, an elements library, and an artifact library), but this is not required; the layers can also be separated within a single library, for example by grouping the declarations of each layer together. In either case, the important aspect of the layering is that references are always in one direction: higher layers reference lower layers, never the other way around (Concepts ← Common ← Elements ← Inferences ← Artifacts).
{:.new-content}

Separating the layers also helps keep the names of declarations meaningful. A name such as `"Encounter With Systolic Blood Pressure Greater Than Or Equal To 140 And Follow Up"` is a sign that the classification has no other home; with an Inferences layer, the threshold can live in a named classification (e.g. `"Stage 2 Hypertension Readings"`) that can be reviewed on its own, and the name of the artifact expression can describe its intent (e.g. `"Encounter With Stage 2 Hypertension Reading And Follow Up"`).
{:.new-content}

### Fluent Functions
{: #fluent-function-best-practices .new-content}

[Fluent functions](https://cql.hl7.org/03-developersguide.html#fluent-functions) allow functions to be invoked using dot-invocation, which can make logic read naturally (see also [Fluent Functions](using-cql.html#fluent-functions) for their naming convention). The following best practices apply to deciding when to declare a function, and when to make it fluent:
{:.new-content}

* {:.new-content} **Default to an expression declaration.** Declare an expression when the declaration has a single meaning within the artifact, such as a retrieve, a filtered set of records, or a named clinical concept. Expressions are evaluated once (and cached) for each evaluation, are represented in data requirements, and can be referenced by the artifact.
* {:.new-content} **Declare a function only when it needs parameters**, i.e. when the same logic is needed for different inputs (e.g. the most recent reading during a given encounter). A function with no meaningful parameter is an expression that has lost its caching.
* {:.new-content} **Make a function fluent when its first parameter is the subject of the function**, so that the invocation reads as a phrase about it (e.g. `Reading.isElevated()`). Do not make a function fluent when its first parameter is a modifier, rather than the subject, because the invocation then reads backwards.

#### Do Not Duplicate CQL Capabilities
{: #do-not-duplicate-cql-capabilities .new-content}

Before defining a fluent function, ask whether CQL can already express it. If it can, do not define the function: a function that re-implements a language feature is not a convenience, but a second, weaker way of saying the same thing.
{:.new-content}

Timing relationships are the most common example. CQL timing phrases compose relationship, precision, offset, and boundary into a large number of expressible relationships, whereas any fixed set of named predicates (such as an `isSameDay()` function) covers only a few of them, each with a fixed precision and boundary. Similarly, a function that only filters a list by a single criterion that CQL can already express directly adds little.
{:.new-content}

Instead, ask what the function would actually be doing that CQL cannot. For timing relationships, the answer is usually not the relationship itself, but the resource-specific question of which element carries the relevant time, and how a choice of types for that element is normalized. Provide an _accessor_ function that answers that question, and use a CQL timing phrase for the comparison:
{:.new-content}

```cql
define fluent function relevantInterval(procedure Procedure):
  procedure.performed.toInterval()

define "Colonoscopies Before Visit":
  [Procedure: "Colonoscopy"] P
    with [Encounter: "Outpatient Visit"] E
      such that P.relevantInterval() ends 1 year or less before or on start of E.period
```
{:.new-content}

The interval functions in FHIRCommon (such as `toInterval()`, `earliest()`, and `latest()`) and ConditionCommon (such as `prevalencePeriod()` and `relevantPeriod()`) are accessors of this kind (see [Interval Calculations](patterns.html#interval-calculations)), and none of them wraps a timing phrase. Accessors also make decisions visible at the point of use: for example, comparing when a request was authored to the start of an encounter is a different decision from comparing when an event occurred to the period of the encounter, and the difference is visible in the timing phrase, rather than hidden inside a predicate function.
{:.new-content}

By contrast, functions that capture logic that CQL has no direct syntax for, such as the combination of status and intent values that indicates an active order, are appropriate (see, for example, the status and intent functions in [MedicationCommon](Library-MedicationCommon.html)).
{:.new-content}

#### Item-Level and List-Level Functions
{: #item-level-and-list-level-functions .new-content}

Functions that test resources can be defined at the item level, as a predicate on a single resource (returning a Boolean), at the list level, as a filter on a list of resources (returning a list), or both. The libraries in this implementation guide follow a convention of an `is`-prefixed name for the item-level predicate, and an unprefixed name for the list-level filter (e.g. `condition.isVerified()` and `conditions.verified()`).
{:.new-content}

The item-level form is the more important of the two. A Boolean predicate can be used anywhere, in a `where` clause, a `such that` clause, a `return` clause, or a conditional, whereas a list-level filter can only be applied to a list. In particular, correlating a record with a specific related record (e.g. `such that Reading.isElevated() and Reading.relevantInterval() during E.period`) requires an item-level predicate.
{:.new-content}

When both forms are provided, define the logic in the item-level predicate, and derive the list-level filter from it, so that the logic is defined only once:
{:.new-content}

```cql
define fluent function isCompleted(procedure Procedure):
  procedure.status = 'completed'

define fluent function completed(procedures List<Procedure>):
  procedures P
    where P.isCompleted()
```
{:.new-content}

Provide a list-level filter in addition to the item-level predicate when filtering a list is a common use of the predicate, so that the filter reads naturally as a stage in a pipeline (e.g. `([Condition: "Essential Hypertension"]).active().verified()`).
{:.new-content}
