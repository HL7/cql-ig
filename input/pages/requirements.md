{:toc}

{: #requirements}

This topic is an informative index of the Conformance Requirements defined by this implementation guide, together with a checklist for implementers of evaluation engines. It does not define any requirements of its own: the text of each requirement, on the page where it is defined, is authoritative, and where this index and the text of a requirement differ, the text of the requirement applies.

### Actors
{: #actors}

The index classifies each requirement by the actors it applies to. The classification is informative, and is inferred from the text of each requirement; many requirements apply to more than one actor, and a single system may play several of these roles (for example, an authoring environment that also publishes artifacts).

|Actor|Description|
|---|---|
|Author|Persons and authoring environments (including CQL-to-ELM translators) that write CQL, and produce the CQL and ELM content of knowledge artifacts|
|Repository|Knowledge repositories, publishers, and packaging tools that represent CQL libraries, ModelInfo, and cohort definitions as FHIR resources, and distribute them|
|Evaluation engine|Systems that evaluate CQL or ELM, including servers implementing the [$cql](OperationDefinition-cql-cql.html), [Library/$evaluate](OperationDefinition-cql-library-evaluate.html), and [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operations|
|Client|Systems that request evaluation, supply input parameters and data to an evaluation, or use the data requirements and query patterns of an artifact to gather the data it needs|
{: .grid }

### Conformance Requirements
{: #conformance-requirements}

The following table lists every Conformance Requirement in this implementation guide, in order of number. The Verbs column lists the conformance verbs used in the requirement, including its items, and the notes that immediately follow it.

|Number|Requirement|Page|Actors|Verbs|
|---|---|---|---|---|
|2.1|[Library Declaration](using-cql.html#conformance-requirement-2-1)|[Using CQL](using-cql.html)|Author|SHALL, SHALL NOT|
|2.2|[Library Versioning](using-cql.html#conformance-requirement-2-2)|[Using CQL](using-cql.html)|Author, Repository|SHOULD, NEED NOT|
|2.3|[Nested Libraries](using-cql.html#conformance-requirement-2-3)|[Using CQL](using-cql.html)|Author|SHALL, SHOULD|
|2.4|[Library Namespaces](using-cql.html#conformance-requirement-2-4)|[Using CQL](using-cql.html)|Author, Repository|SHALL, SHOULD|
|2.5|[CQL Using FHIR-based Data Models](using-cql.html#conformance-requirement-2-5)|[Using CQL](using-cql.html)|Author|SHALL, SHOULD|
|2.5.1|[Context Declarations](using-cql.html#conformance-requirement-2-5-1)|[Using CQL](using-cql.html)|Author|SHALL|
|2.6|[Code System Specification](using-cql.html#conformance-requirement-2-6)|[Using CQL](using-cql.html)|Author|SHALL, MAY|
|2.7|[Value Set Specification](using-cql.html#conformance-requirement-2-7)|[Using CQL](using-cql.html)|Author|SHALL, SHOULD, MAY|
|2.8|[Value Set Specification Including Version](using-cql.html#conformance-requirement-2-8)|[Using CQL](using-cql.html)|Author|None (stated as an instruction)|
|2.9|[Value Set Expansion](using-cql.html#conformance-requirement-2-9)|[Using CQL](using-cql.html)|Author|SHOULD|
|2.10|[String-based Membership Testing](using-cql.html#conformance-requirement-2-10)|[Using CQL](using-cql.html)|Author|SHOULD, SHOULD NOT|
|2.11|[Direct Referenced Codes](using-cql.html#conformance-requirement-2-11)|[Using CQL](using-cql.html)|Author|SHALL NOT, SHOULD|
|2.12|[Concepts](using-cql.html#conformance-requirement-2-12)|[Using CQL](using-cql.html)|Author|SHALL NOT, SHOULD, MAY|
|2.13|[Library-level Identifiers](using-cql.html#conformance-requirement-2-13)|[Using CQL](using-cql.html)|Author|SHOULD, MAY|
|2.14|[Data Type Names](using-cql.html#conformance-requirement-2-14)|[Using CQL](using-cql.html)|Author|SHALL, SHALL NOT|
|2.15|[Element Names](using-cql.html#conformance-requirement-2-15)|[Using CQL](using-cql.html)|Author|SHALL, SHALL NOT|
|2.16|[Aliases and Argument Names](using-cql.html#conformance-requirement-2-16)|[Using CQL](using-cql.html)|Author|SHALL NOT, SHOULD, SHOULD NOT|
|4.1|[Library Resources](conformance.html#conformance-requirement-4-1)|[Conformance](conformance.html)|Author, Repository|SHALL, SHOULD, MAY|
|4.2|[Library Name and URL](conformance.html#conformance-requirement-4-2)|[Conformance](conformance.html)|Author, Repository|SHALL, SHALL NOT, SHOULD|
|4.3|[FHIR Type Mapping](conformance.html#conformance-requirement-4-3)|[Conformance](conformance.html)|Evaluation engine, Client|SHALL|
|4.4|[Parameters and Data Requirements](conformance.html#conformance-requirement-4-4)|[Conformance](conformance.html)|Author, Repository, Client|SHALL, SHOULD, MAY|
|4.5|[Related Artifacts](conformance.html#conformance-requirement-4-5)|[Conformance](conformance.html)|Repository|SHALL|
|4.6|[Specifying CQL Version](conformance.html#conformance-requirement-4-6)|[Conformance](conformance.html)|Author, Repository|SHALL, SHOULD|
|4.7|[Must Support Elements](conformance.html#conformance-requirement-4-7)|[Conformance](conformance.html)|Author, Repository, Evaluation engine, Client|SHALL, SHALL NOT|
|4.8|[Dependency Management](conformance.html#conformance-requirement-4-8)|[Conformance](conformance.html)|Repository, Evaluation engine|SHOULD|
|5.1|[ELM Libraries](using-elm.html#conformance-requirement-5-1)|[Using ELM](using-elm.html)|Author, Repository|SHALL, MAY|
|5.2|[Recommended Translator Options](using-elm.html#conformance-requirement-5-2)|[Using ELM](using-elm.html)|Author|SHOULD, SHOULD NOT, MAY|
|5.3|[Specifying Translator Options](using-elm.html#conformance-requirement-5-3)|[Using ELM](using-elm.html)|Author, Repository|SHALL, SHOULD|
|5.4|[ELM Suitability](using-elm.html#conformance-requirement-5-4)|[Using ELM](using-elm.html)|Evaluation engine, Author|SHALL, SHOULD, MAY|
|6.1|[ModelInfo Libraries](using-modelinfo.html#conformance-requirement-6-1)|[Using ModelInfo](using-modelinfo.html)|Repository|SHALL, SHALL NOT|
|7.1|[Cohort Definitions](cohort-definitions.html#conformance-requirement-7-1)|[Cohort Definitions](cohort-definitions.html)|Author, Evaluation engine|SHALL|
|7.2|[Evaluating Cohort Definitions](cohort-definitions.html#conformance-requirement-7-2)|[Cohort Definitions](cohort-definitions.html)|Evaluation engine, Client|SHALL, SHALL NOT|
|7.3|[Cohort Results](cohort-definitions.html#conformance-requirement-7-3)|[Cohort Definitions](cohort-definitions.html)|Evaluation engine|SHALL, SHOULD|
{: .grid }

Requirement numbers are grouped by the page that defines them; there are no requirements numbered 1.x or 3.x.

Notes on the classification of particular requirements:

* **4.3 (FHIR Type Mapping)** applies to the results produced by an evaluation engine, and to the input parameters a client supplies to an evaluation.
* **4.4 (Parameters and Data Requirements)** applies to the types of parameters and expressions in a library (Author), to the `parameter` and `dataRequirement` elements of the Library and the query patterns given for them (Repository, and any system producing data requirements), and to the use of query patterns to gather data (Client, or an evaluation engine that gathers its own data).
* **5.4 (ELM Suitability)** applies to the evaluation environment (items 1 to 5) and to authoring environments (item 6).
* **7.1 (Cohort Definitions)** describes the form of a cohort definition (Author), and how its membership criteria are evaluated (Evaluation engine, items 4 and 5).

### Evaluation Engine Checklist
{: #evaluation-engine-checklist}

This checklist is an informative aid for implementers of evaluation engines, such as servers implementing the $cql, Library/$evaluate, or Group/$evaluate operations. Each item summarizes behavior that is specified elsewhere in this implementation guide, and links to the requirement or section that governs it; it does not introduce any requirements of its own.

#### Results and Type Mapping
{: #checklist-results}

* CQL results are returned as the FHIR types given by the CQL-to-FHIR type mapping ([CR 4.3](conformance.html#conformance-requirement-4-3), item 1).
* Results of the $cql and Library/$evaluate operations are returned in a Parameters resource that conforms to the [CQLParameters](StructureDefinition-cql-parameters.html) profile ([$cql](OperationDefinition-cql-cql.html), [Library/$evaluate](OperationDefinition-cql-library-evaluate.html)).
* Tuple results are represented as a parameter with parts, and list results as a repeated parameter ([CR 4.4](conformance.html#conformance-requirement-4-4), item 3; [CR 4.3](conformance.html#conformance-requirement-4-3), item 4).
* Nested list elements with no parameter name use the parameter name `element` ([CR 4.3](conformance.html#conformance-requirement-4-3), item 4.2).
* BackboneElement-valued and Extension-valued results are represented with parts corresponding to their elements ([CR 4.4](conformance.html#conformance-requirement-4-4), item 2).

#### The cqlType Extension
{: #checklist-cqltype}

* A [cqf-cqlType]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-cqlType.html) extension is included whenever the CQL type cannot be inferred from the FHIR type (for example, an `Interval<System.Integer>` as a `Range`, a `System.Long` as a `string`, or a value represented using parts) ([CR 4.3](conformance.html#conformance-requirement-4-3), item 2).
* The value of the cqlType extension is a fully qualified type name, such as `System.Quantity` rather than `Quantity` ([CR 4.3](conformance.html#conformance-requirement-4-3), item 2.1).
* In the absence of a cqlType extension on a parameter or result, the value is taken to be of the FHIR type of the parameter value ([CR 4.3](conformance.html#conformance-requirement-4-3), item 2).

#### Null and Empty Values
{: #checklist-null-and-empty}

* A `null` result or parameter is represented with a [data-absent-reason]({{site.data.fhir.ver.ext}}/StructureDefinition-data-absent-reason.html) extension with a code of `unknown` on the `value` element ([CR 4.3](conformance.html#conformance-requirement-4-3), item 3).
* An empty list is represented with the [cqf-isEmptyList]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-isEmptyList.html) extension, together with a cqlType extension identifying the list type ([CR 4.3](conformance.html#conformance-requirement-4-3), item 4.1; [$cql](OperationDefinition-cql-cql.html) `return` parameter).
* An empty tuple is represented with the [cqf-isEmptyTuple]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-isEmptyTuple.html) extension ([CR 4.3](conformance.html#conformance-requirement-4-3), item 5.1).
* An empty string is represented with the `cqf-isEmptyString` extension, because FHIR primitive values cannot be empty ([CR 4.3](conformance.html#conformance-requirement-4-3), item 6.1). This extension is being added to the FHIR Extensions Pack, and is not yet included in a published version (see the note in CR 4.3).
* Missing data elements in resource instances are interpreted as data not present, and Must Support elements are processed without causing the evaluation to fail ([CR 4.7](conformance.html#conformance-requirement-4-7)).

The [FHIR Type Mapping](conformance.html#fhir-type-mapping) section includes an example of each of these representations.

#### Options
{: #checklist-options}

* Translator options given by a [cqf-cqlOptions]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-cqlOptions.html) extension on a Library, referencing a [CQL Options](StructureDefinition-cql-options.html) Parameters resource, are used when translating the CQL of that library ([Specifying Translator Options](using-elm.html#specifying-translator-options)).
* Options specified on a Library take precedence over options defined for an asset collection or implementation guide, which in turn are used in place of the recommended options ([CR 5.3](using-elm.html#conformance-requirement-5-3), items 2 and 3).
* When no options are specified, the [recommended translator options](using-elm.html#conformance-requirement-5-2) are used ([CR 5.3](using-elm.html#conformance-requirement-5-3), item 3).
* Before evaluating distributed ELM, its signature level, compatibility level, translator version, and translator options are checked for consistency with the evaluation environment ([CR 5.4](using-elm.html#conformance-requirement-5-4)).
* A different ModelInfo or translator configuration than the one identified by the artifact is not silently substituted, and any substitution is recorded, for example in the results ([Library Resources](conformance.html#library-resources)).

#### Parameter Binding
{: #checklist-parameters}

* Input parameters are accepted in a Parameters resource conforming to the [CQLParameters](StructureDefinition-cql-parameters.html) profile ([$cql](OperationDefinition-cql-cql.html), [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) `parameters` parameter).
* Input parameters are bound by name to the parameters of the library and its included libraries, and a qualified name binds only to the parameter in the library with that name ([Library/$evaluate](OperationDefinition-cql-library-evaluate.html) `parameters` parameter).
* A repeated input parameter is bound as a List, and an input parameter with parts as a Tuple, with values mapped to CQL types as described in [CR 4.3](conformance.html#conformance-requirement-4-3) and [CR 4.4](conformance.html#conformance-requirement-4-4), item 1.
* When an input parameter is not provided, the default value declared for the parameter in the library is used (see the [Worked Example](worked-example.html)); the Library's `parameter` element identifies the input parameters of the library ([CR 4.4](conformance.html#conformance-requirement-4-4), item 4).
* Parameter constraints declared by the library are evaluated, and a violated constraint results in a run-time error with the declared message ([Parameter Constraints](conformance.html#parameter-constraints)).
* The `subject` parameter establishes both the context and the context value for the evaluation ([$cql](OperationDefinition-cql-cql.html) and [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) `subject` parameter), and a library has at most one context declaration ([CR 2.5.1](using-cql.html#conformance-requirement-2-5-1)).

#### Error Reporting
{: #checklist-errors}

* Information, warning, and error messages that do not stop processing are returned in a `_messages` parameter containing an OperationOutcome ([$cql](OperationDefinition-cql-cql.html) and [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) `_messages` and `return` parameters).
* When a library defines an expression named `_messages`, the expression result is not overwritten by the messages ([Library/$evaluate](OperationDefinition-cql-library-evaluate.html) `return` parameter).
* Messages generated while evaluating a cohort definition are included in the cohort result using the `cqf-messages` extension ([CR 7.3](cohort-definitions.html#conformance-requirement-7-3), item 3).
