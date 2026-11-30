{:toc}

{: #architectural-guidance}

This topic provides architectural guidance for implementers of systems that evaluate CQL-based knowledge artifacts, such as questionnaires, decision support rules, quality measures, and cohort definitions. It discusses general considerations for accessing data, providing terminology to CQL engines, and performance, and complements the conformance requirements and guidance described in the [Conformance](conformance.html) topic.

> NOTE: The guidance in this topic discusses several options for accessing data more broadly when more specific capabilities are not available. As much as possible, these fallback retrieval patterns should be bounded by clinical context, the period of interest (such as a measurement period), resource type, and supported search parameters, and should avoid broad data sweeps where targeted queries are available.

### Data Access
{: #data-access}

#### Data Access Within CQL
{: #data-access-within-cql}

All data access within CQL occurs within the [Retrieve](https://cql.hl7.org/02-authorsguide.html#retrieve) expression. When CQL is packaged within a Library resource, these retrieves are surfaced as `dataRequirement` elements according to the mapping defined in the [Parameters and Data Requirements](conformance.html#parameters-and-data-requirements) section. These data requirements allow the complete data expectations for the CQL within the library to be communicated. However, the data requirements in the Library resource represent the total data requirements for the library, whereas the artifact using the library may only reference some of the expressions in the library. For example, a questionnaire may only reference some of the expressions in a library, or the initial state of the questionnaire may be such that only a subset of questions are enabled and therefore need population.

#### Effective Data Requirements
{: #effective-data-requirements}

To address this, static analysis of the CQL can be used to determine the set of data requirements for an expression (or set of expressions), as described in the [Artifact Data Requirements](https://cql.hl7.org/05-languagesemantics.html#artifact-data-requirements) section of the CQL specification. The [DataRequirementsProcessor](https://github.com/cqframework/clinical_quality_language/blob/faf395f72fc1836cc16114da7c2a56b327fd99cd/elm-fhir/src/main/kotlin/org/cqframework/cql/elm/requirements/fhir/DataRequirementsProcessor.kt#L104) in the CQL reference implementation provides an implementation of this capability, and can accept a list of the expressions that should be analyzed to determine data requirements.

This analysis is simplified when all the expressions used by an artifact reference a single CQL library, the "primary artifact library". This approach is used in measure development and provides a way to organize content per artifact. Expressions from other libraries can still be used, but must be referenced by declaring a passthrough expression in the primary artifact library. For some types of artifacts, such as questionnaires, this can be an undue burden on authors, and so it is not considered a best practice for all artifact types.

In addition to gathering the _effective_ data requirements through dependency tracing of specific expressions, data requirements can be _collapsed_ (i.e. minimized to eliminate duplicate or overlapping requests), for example using the `collapseDataRequirements` translator option (see [Specifying Translator Options](using-elm.html#specifying-translator-options)). These techniques can be combined to ensure that applications minimize the number of queries used to retrieve the data necessary to evaluate the CQL.

#### Satisfying Data Requirements
{: #satisfying-data-requirements}

Data requirements are satisfied by performing FHIR queries against the servers that hold the data. The [FHIR Query Patterns](query-patterns.html) section describes how a data requirement is translated into one or more FHIR queries, how the coverage of those queries is determined and indicated when a server cannot apply all the filters of the data requirement, and how those queries are consumed. In particular, where a query cannot apply a filter (for example, because the server does not support a search parameter), a less selective query can be performed, and the results filtered locally by the CQL engine.

When an expression is evaluated over a population of subjects, rather than a single subject, the [Expression Selectivity](conformance.html#expression-selectivity) section describes how the selectivity of an expression can be communicated so that an evaluating system can limit evaluation to the subjects that could possibly satisfy the expression.

### Terminology Considerations
{: #terminology-considerations}

Artifacts may reference value sets that are not included in the artifact package. In particular, best practice for value sets that do not have expansions (for example, because the value set definition is more concisely expressed as a condition, or the value set is too large) is that they not be included in the package.

Value set references will be encountered in two different ways in CQL:

1. Within retrieve expressions, as the terminology filter
2. Outside of retrieves, as part of a value set membership test

In both cases, the required terminology will need to be made available to the CQL engine. Different approaches can be taken by different CQL engines, but in general they either:

1. Provide pre-expanded value sets to the engine, or
2. Provide a terminology service interface to the engine, allowing value sets to be expanded on demand

The first approach is somewhat simpler, though may be less performant, especially when the number and/or size of the value sets is large. For performance, the second approach will likely be implemented with caching.

As well, depending on the sensitivity of the artifact to updates in code systems, the expansion of value sets used may need to be performed with version-specific references to the code systems and value sets involved. CQL libraries often use version-independent references for value sets to minimize the maintenance overhead involved in updating value set versions. To establish the versions of value sets referenced in this way, a version manifest can be used, as described in the [Dependency Management](conformance.html#dependency-management) section. Where terminology transformations (such as ConceptMaps) are involved, see the [Terminology Transformations](conformance.html#terminology-transformations) section.

When a value set reference appears within a retrieve, the corresponding data requirement will include the value set reference, and the FHIR query that satisfies it can reference the value set using the `:in` modifier, or include the codes of an expansion of the value set, as described in [Constructing a Query Pattern](query-patterns.html#constructing-a-query-pattern). Use of the `:in` modifier requires that the server being queried support the modifier, and be able to resolve and expand the value set. Where it cannot, the query can include the codes of an expansion (partitioning the query where the expansion is large, as described in [Multiple Query Patterns](query-patterns.html#multiple-query-patterns)), or use a less selective filter and filter the results locally.

### Performant Data Access
{: #performant-data-access}

As with any data processing application, when processing CQL, accessing the data often takes the majority of the time. As such, ensuring performant data access is a key aspect of delivering performant applications that make use of CQL.

When retrieving the data required to evaluate a CQL expression, the search parameters to use may vary depending on the capabilities of the server being accessed. For example, a server may not support the `code` search parameter for Condition resources. In these cases, applications can make use of a [Module Configuration Library](https://hl7.org/fhir/uv/crmi/StructureDefinition-crmi-moduleconfigurationlibrary.html), as defined by the Canonical Resource Management Infrastructure (CRMI) implementation guide, to provide alternative FHIR queries for a particular endpoint.

For example, given a CQL retrieve expression requesting Conditions from a particular value set:

```cql
define "Diabetes Conditions":
  [Condition: "Diabetes"]
```

When accessing this data from a server that does not support the `code` search parameter for Condition, a less selective filter may be used initially:

```
[base]/Condition?subject=Patient/123&category=problem-list-item
```

followed by subsequent filtering locally based on the `"Diabetes"` value set.

In addition, performing requests to the server in parallel can reduce the overall time required to retrieve the data.

### Errors and Messages
{: #errors-and-messages .new-content}

This section describes how errors and messages arise during the translation and evaluation of CQL, where they surface in the operations defined by this implementation guide, and how implementers and authors can handle them, particularly when evaluating artifacts over populations of subjects.
{:.new-content}

#### Sources of Errors and Messages
{: #sources-of-errors-and-messages .new-content}

Errors and messages can arise from several sources:
{:.new-content}

* {:.new-content} **Translation:** Translating CQL to ELM may produce errors, warnings, and informational messages, depending on the `errorLevel` translator option (see [Specifying Translator Options](using-elm.html#specifying-translator-options)). These are an authoring and publishing concern: an artifact whose CQL does not translate without errors should not be published, and systems that evaluate ELM should not evaluate a library whose translation reported errors.
* {:.new-content} **The language:** Some CQL operations raise a run-time error when they cannot produce a result, for example `singleton from` applied to a list with more than one element, a strict `cast` to a type the value does not have, a value set or code system reference that cannot be resolved, or a parameter value that does not satisfy a [parameter constraint](conformance.html#parameter-constraints). Note that most operations return `null`, rather than raising an error, when their inputs are missing or unknown.
* {:.new-content} **The logic:** Logic can raise messages explicitly using the [Message](https://cql.hl7.org/09-b-cqlreference.html#message) operator, with a severity of `Trace`, `Message`, `Warning`, or `Error`. Only the `Error` severity stops evaluation; the other severities return the message to the calling environment and continue evaluation. Libraries may also call functions that raise errors, such as the FHIRCommon `toInterval()` function, which raises an error for a `Timing` or `string` value.
* {:.new-content} **The environment:** Accessing data, content, or terminology may fail, for example because a server is unavailable, a request is not authorized, or a value set cannot be expanded.
{:.new-content}

#### Where Errors and Messages Surface
{: #where-errors-and-messages-surface .new-content}

For the [$cql](OperationDefinition-cql-cql.html) and [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) operations, an error that stops evaluation means that the operation cannot return a result, so the operation fails, and the response is an OperationOutcome describing the error, following the usual FHIR conventions for [operation responses](https://hl7.org/fhir/R4/operations.html#response). Messages that do not stop evaluation are returned with the result as an OperationOutcome with an issue for each message: for $cql, using the `_messages` output parameter, and for Library/$evaluate, using a `_messages` parameter in the Parameters resource returned as the `return` output parameter.
{:.new-content}

For the [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operation, messages generated during the evaluation are included in the resulting Group using the `cqf-messages` extension (see [Conformance Requirement 7.3](cohort-definitions.html#conformance-requirement-7-3)), and the treatment of an error depends on whether it affects the evaluation as a whole, or only some subjects, as described below.
{:.new-content}

When representing messages as OperationOutcome issues, a natural mapping of the severity of the `Message` operator is `Message` to an issue severity of `information`, `Warning` to `warning`, and `Error` to `error`. `Trace` messages are intended for debugging and tracing mechanisms (such as logs), and are typically not returned in the result. The `code` and `message` arguments of the `Message` operator can be conveyed in the `details` (or `diagnostics`) of the issue, and the `expression` or `location` of the issue, or the issue text, can identify the library, expression, and subject involved.
{:.new-content}

#### Evaluating Populations
{: #evaluating-populations .new-content}

When an artifact is evaluated over a population, as in the evaluation of a cohort definition or a quality measure, evaluation is typically performed for each subject separately, and an error that stops evaluation for one subject does not prevent the evaluation of the other subjects. Implementers should distinguish between:
{:.new-content}

* {:.new-content} **Errors that affect the evaluation as a whole**, such as a library that cannot be loaded, a parameter value that does not satisfy a parameter constraint, or a terminology or data source that is unavailable. Because these errors would affect every subject, the evaluation as a whole should fail, and the error should be reported as the outcome of the operation, rather than producing a result that may be incomplete or incorrect.
* {:.new-content} **Errors that affect individual subjects**, such as an error raised because of unexpected data for a particular subject. In this case, the evaluation can continue for the remaining subjects, but the result for the affected subject is unknown: the subject should be counted neither as meeting nor as not meeting the criteria, and the result should report the error, identifying the affected subject, so that the result is not silently incomplete.
{:.new-content}

Whether a result that includes errors for some subjects is acceptable, or whether the evaluation should be treated as failed (for example, above some threshold of affected subjects), is a decision for the evaluating environment and the program in which the artifact is used, and environments should make that policy clear to consumers of the results.
{:.new-content}

Messages that do not stop evaluation can be numerous when an artifact is evaluated over a large population. A warning raised for one subject out of ten thousand may identify a data quality issue for that subject, whereas the same warning raised for every subject is likely a sign of a systemic issue. Rather than repeating a message for every subject, implementers should consider aggregating messages, for example by the code of the message, with a count of the subjects affected and a reference to each affected subject (or a representative sample of them).
{:.new-content}

Because messages can include information from the data being evaluated, implementers should take care that messages returned with population-level results, and in particular `Trace` messages, do not disclose protected health information beyond what the consumer of the result is entitled to see.
{:.new-content}

#### Authoring Considerations
{: #error-authoring-considerations .new-content}

From the authoring perspective:
{:.new-content}

* {:.new-content} Use the `Error` severity only for conditions in which the logic cannot produce a meaningful result, such as invalid parameter values, and prefer [parameter constraints](conformance.html#parameter-constraints) (in CQL 2.0) for validating parameters. For data quality issues that affect a particular subject, prefer the `Warning` severity, together with logic that handles the issue (for example, by excluding the affected data), so that evaluation can continue.
* {:.new-content} Avoid constructs that raise run-time errors on unexpected but valid data, such as `singleton from` on elements or extensions that can repeat (see [Extensions](patterns.html#extensions)), strict casts, or functions such as `toInterval()` on choice elements that may contain types the function does not support.
* {:.new-content} Do not use errors to represent missing information; missing information results in `null`, which logic should handle explicitly (see [Missing Information](patterns.html#missing-information)).
* {:.new-content} Use a stable, descriptive `code` for each message, so that environments can aggregate and act on messages, and avoid including protected health information in message text.
* {:.new-content} Include test cases that exercise the conditions under which messages and errors are raised.

### Conventions
{: #architectural-conventions}

As with any content development effort, to facilitate readability and maintainability of CQL, best practice is to follow and contribute to the conventions established by the community:

* **[Conventions](conventions.html)**: Formatting and naming conventions and best practices, including the [Formatting Conventions](https://cql.hl7.org/14-g-formattingconventions.html) published in the CQL specification
* **[Using CQL](using-cql.html)**: Best practices and conformance requirements for using CQL with FHIR
* **[Well-Known CQL Documentation Tags](https://github.com/cqframework/clinical_quality_language/wiki/Well-Known-CQL-Documentation-Tags)**: Documentation tags commonly used to describe CQL declarations

> NOTE: This guidance was originally published in the [Architectural Guidance](https://hl7.org/fhir/us/cql/architectural-guidance.html) topic of the US CQL implementation guide, and is promoted here because it is not realm-specific.
