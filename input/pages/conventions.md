{:toc}

{: #conventions}

This topic collects conventions and best practices for authoring Clinical Quality Language (CQL) that encourage consistency, readability, maintainability, and reusability of CQL-based knowledge artifacts. The conventions are drawn from three sources:

* The formatting conventions and best practices published as part of the CQL specification
* The naming conformance requirements established by this implementation guide
* Naming best practices for declarations in shared libraries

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

Each conformance requirement in the [Using CQL](using-cql.html) topic indicates whether it is a _FHIR-specific_ requirement or an _authoring convention_. The authoring conventions, including the naming requirements for library-level identifiers (2.13), aliases and argument names (2.16), and direct-reference codes (2.11), as well as the use of `called` aliases for included libraries (2.3), value set membership testing (2.9), and concepts (2.12), are general CQL best practices that are not specific to FHIR, and are candidates for inclusion in the CQL specification.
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
