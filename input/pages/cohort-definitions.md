{:toc}

{: #cohort-definitions}

This topic describes the use of CQL to define cohorts, and the evaluation of those cohort definitions to determine cohort membership. A _cohort definition_ is a FHIR Group resource whose membership criteria are specified with CQL, rather than by enumerating members, or with structured characteristics. Evaluating a cohort definition produces an _actual_ Group resource that enumerates the subjects that meet the membership criteria.

This approach is intended to be consistent with, and usable as a cohort definition in, other similar efforts, including clinical trial eligibility criteria in the [Evidence Based Medicine on FHIR](https://hl7.org/fhir/uv/ebm) implementation guide, and the cohort definitions used with the Bulk Cohort API.

The following artifacts defined in this implementation guide support cohort definition and evaluation:

* [CQLGroupDefinition](StructureDefinition-cql-groupdefinition.html): A profile of Group for cohort definitions that use CQL to define membership criteria
* [CQLGroupResult](StructureDefinition-cql-groupresult.html): A profile of Group for the result of evaluating a cohort definition
* [Group/$evaluate](OperationDefinition-cql-group-evaluate.html): An operation that evaluates a cohort definition and returns the result
* [cql-evaluatedResource](StructureDefinition-cql-evaluatedResource.html): An extension identifying the resources used to determine the membership of each member of a cohort result

In addition, cohort definitions use the [characteristicExpression]({{site.data.fhir.ver.ext}}/StructureDefinition-characteristicExpression.html) extension from the FHIR Extensions pack to specify membership criteria.

### Cohort Definitions
{: #cohort-definition}

A cohort definition is a _definitional_ Group (i.e. `Group.actual` is `false`) that specifies membership criteria with the `characteristicExpression` extension. Because membership is determined dynamically by evaluating the criteria, a cohort definition does not enumerate members, and does not use the structured `characteristic` element of the Group (the `characteristicExpression` extension is exclusive with `characteristic`).

The type of subjects that can be members of the cohort is identified by the `code` element of the Group, using a code from the [resource types](https://hl7.org/fhir/R4/codesystem-resource-types.html) code system (e.g. `Patient`, `Practitioner`, `Location`). If no `code` is specified, the members of the cohort are assumed to be Patients.

Because Group is not a canonical resource in FHIR R4, the canonical URL and version of a cohort definition are specified with the [artifact-url]({{site.data.fhir.ver.ext}}/StructureDefinition-artifact-url.html) and [artifact-version]({{site.data.fhir.ver.ext}}/StructureDefinition-artifact-version.html) extensions. The CQL library that defines the membership criteria is referenced with the [cqf-library]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-library.html) extension. The options expected to be used to compile and evaluate the CQL are specified on the referenced Library, with the [cqf-cqlOptions]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-cqlOptions.html) extension (see [Library Resources](conformance.html#library-resources)).

For example, the following [ANC Cohort Definition](Group-ANCCohortDefinition.html) defines a cohort of patients for whom pregnancy has been confirmed, using the `Is Pregnancy Confirmed` expression of the [ANCCohort](Library-ANCCohort.html) library:

```json
{
  "resourceType": "Group",
  "id": "ANCCohortDefinition",
  "meta": {
    "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-groupdefinition" ]
  },
  "extension": [ {
    "url": "http://hl7.org/fhir/StructureDefinition/artifact-url",
    "valueUri": "http://hl7.org/fhir/uv/cql/Group/ANCCohortDefinition"
  }, {
    "url": "http://hl7.org/fhir/StructureDefinition/cqf-library",
    "valueCanonical": "http://hl7.org/fhir/uv/cql/Library/ANCCohort"
  }, {
    "url": "http://hl7.org/fhir/StructureDefinition/characteristicExpression",
    "valueExpression": {
      "language": "text/cql-identifier",
      "expression": "Is Pregnancy Confirmed"
    }
  } ],
  "active": true,
  "type": "person",
  "actual": false,
  "code": {
    "coding": [ {
      "system": "http://hl7.org/fhir/resource-types",
      "code": "Patient"
    } ]
  },
  "name": "ANCCohortDefinition"
}
```

#### Binding the Library
{: #binding-the-library}

The membership criteria of a cohort definition may be specified either as the name of an expression defined in a CQL library (with a language of `text/cql-identifier`), or as a CQL expression (with a language of `text/cql-expression`), in the same way as other expression-valued elements (see [Using Expressions](conformance.html#using-expressions)). In either case, the library (or libraries) used by the membership criteria are referenced with the `cqf-library` extension.

#### Membership Criteria and Context
{: #membership-criteria-and-context}

The membership criteria are evaluated once for each subject being tested for membership in the cohort. The `characteristicExpression` extension specifies that the expression is parameterized with a `%context` variable that represents the subject being tested. For CQL, this corresponds to the [context](https://cql.hl7.org/02-authorsguide.html#context) of the evaluation: the CQL context is the type of subject identified by the `code` element of the Group (e.g. `Patient`), and the context value is the subject being tested (e.g. `Patient/123`), so that retrieves in the CQL return only the data for that subject.

The result of evaluating the membership criteria for a subject determines whether the subject is a member of the cohort: if the result is `true`, the subject is a member, and if the result is `false` or `null`, the subject is not a member.

**Conformance Requirement 7.1 (Cohort Definitions):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-7-1)
{: #conformance-requirement-7-1}

_FHIR-specific requirement:_ These requirements describe the representation of cohort definitions as FHIR Group resources.
{:.new-content}

1. A Group resource that uses CQL to define membership criteria **SHALL** conform to the [CQLGroupDefinition](StructureDefinition-cql-groupdefinition.html) profile.
2. The membership criteria **SHALL** be specified with the `characteristicExpression` extension, with a language of either `text/cql-identifier` or `text/cql-expression`.
3. A cohort definition **SHALL** reference the library (or libraries) used by the membership criteria, if any, with the `cqf-library` extension:
    1. If the language of the membership criteria is `text/cql-identifier`, the expression **SHALL** be the name of an expression definition in a referenced library. If more than one library is referenced, the name **SHALL** be qualified with the name of the library, as described in [Using Expressions](conformance.html#using-expressions).
    2. If the language of the membership criteria is `text/cql-expression`, the expression **SHALL** be a CQL expression, and the expression definitions of the referenced libraries are available to the expression, as described in [Using Expressions](conformance.html#using-expressions).
4. The membership criteria **SHALL** evaluate to a `Boolean` (or a FHIR `boolean`, which maps to a `Boolean` as described in [FHIR Type Mapping](conformance.html#fhir-type-mapping)). A subject is a member of the cohort if and only if the membership criteria evaluate to `true` for that subject.
5. The membership criteria **SHALL** be evaluated in the context of the type of subject identified by the `code` element of the Group (or `Patient`, if no `code` is specified), with the subject being tested as the context value. If the membership criteria are defined in a library, the context of the library (as determined by [Conformance Requirement 2.5.1 (Context Declarations)](using-cql.html#conformance-requirement-2-5-1)) **SHALL** be the type of subject identified by the `code` element of the Group.

### Evaluating Cohort Definitions
{: #evaluating-cohort-definitions}

The [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operation evaluates the membership criteria of a cohort definition and returns the result as an actual Group. The operation can be invoked on a cohort definition on the server (at the instance level), or at the type level, with the cohort definition identified by its canonical URL (the `url` parameter) or provided directly (the `group` parameter).

The subjects for which the membership criteria are evaluated are determined by the `subject` and `subjectGroup` parameters:

* If the `subject` parameter is provided, the membership criteria are evaluated for that subject (e.g. `Patient/123`). If the `subject` is a reference to a Group (e.g. `Group/123`), the membership criteria are evaluated for each member of that Group.
* If the `subjectGroup` parameter is provided, the membership criteria are evaluated for each member of the given Group. This allows the evaluation to be narrowed to an arbitrary set of subjects (for example, a set of subjects determined by a previous evaluation, or by another system) without that set needing to be available as a Group on the server.
* If neither parameter is provided, the membership criteria are evaluated for all potential subjects of the type identified by the `code` element of the cohort definition that are available to the evaluating system.

Input parameters to the CQL are provided with the `parameters` parameter, and are bound to the parameters of the library in the same way as for [Library/$evaluate](OperationDefinition-cql-library-evaluate.html).

The [CQL Cohort Evaluation Service](CapabilityStatement-cql-cohort-evaluation-service.html) capability statement describes the behavior expected of a FHIR service that supports the evaluation of cohort definitions.

To support performant evaluation of cohort definitions over large populations, the library used by a cohort definition can describe the selectivity of its data requirements with respect to the membership criteria, allowing an evaluating system to evaluate the membership criteria only for the subjects that could possibly satisfy them. See [Expression Selectivity](conformance.html#expression-selectivity) for more information.
{:.new-content}

**Conformance Requirement 7.2 (Evaluating Cohort Definitions):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-7-2)
{: #conformance-requirement-7-2}

_FHIR-specific requirement:_ These requirements describe the evaluation of cohort definitions using the Group/$evaluate operation.
{:.new-content}

1. The result of evaluating a cohort definition **SHALL** be an actual Group that conforms to the [CQLGroupResult](StructureDefinition-cql-groupresult.html) profile, and whose members are exactly the subjects for which the membership criteria evaluated to `true`.
2. The `subject` and `subjectGroup` parameters of Group/$evaluate **SHALL NOT** both be provided.
3. When the `subject` parameter is a reference to a Group, or the `subjectGroup` parameter is provided, the membership criteria **SHALL** be evaluated only for the members of that Group, so that the members of the result are a subset of the members of that Group.
4. When neither the `subject` nor the `subjectGroup` parameter is provided, the membership criteria **SHALL** be evaluated for all potential subjects of the type identified by the `code` element of the cohort definition that are available to the evaluating system.

### Cohort Results
{: #cohort-results}

The result of evaluating a cohort definition is an _actual_ Group (i.e. `Group.actual` is `true`) that enumerates the members of the cohort, conforming to the [CQLGroupResult](StructureDefinition-cql-groupresult.html) profile. The result relates to the cohort definition that produced it using the [workflow-generatedFrom]({{site.data.fhir.ver.ext}}/StructureDefinition-workflow-generatedFrom.html) extension. Because Group is not a canonical resource in FHIR R4, the canonical URL of the cohort definition is provided using the [artifact-uriReference]({{site.data.fhir.ver.ext}}/StructureDefinition-artifact-uriReference.html) extension on the value of the `workflow-generatedFrom` extension, rather than as the canonical value itself (see the note on the `workflow-generatedFrom` extension under [Conformance Requirement 7.3](#conformance-requirement-7-3)).

The result may also include the input parameters used for the evaluation (with the [cqf-inputParameters]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-inputParameters.html) extension), and any messages generated during the evaluation (with the [cqf-messages]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-messages.html) extension).

See [Errors and Messages](architectural-guidance.html#errors-and-messages) for guidance on how errors and messages raised during evaluation, including errors that affect only some subjects, can be handled and reported.
{:.new-content}

For each member of the result, the [cql-evaluatedResource](StructureDefinition-cql-evaluatedResource.html) extension identifies the resources that were referenced during the evaluation of the membership criteria for that member. This provides traceability for the membership of each subject, allowing consumers of the result to determine what data was used to establish that the subject is a member of the cohort (for example, to review or audit the result, or to explain it to a user). Note that the evaluated resources are the resources that were referenced during the evaluation, which may include resources that did not ultimately contribute to the result.

For example, the following [ANC Cohort](Group-ANCCohort.html) is the result of evaluating the ANC Cohort Definition above, with `Patient/example` as the only member, and the Observation used to determine that pregnancy has been confirmed as an evaluated resource (the published example does not include the `workflow-generatedFrom` extension, see the note under [Conformance Requirement 7.3](#conformance-requirement-7-3)):

```json
{
  "resourceType": "Group",
  "id": "ANCCohort",
  "meta": {
    "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-groupresult" ]
  },
  "extension": [ {
    "url": "http://hl7.org/fhir/StructureDefinition/workflow-generatedFrom",
    "_valueCanonical": {
      "extension": [ {
        "url": "http://hl7.org/fhir/StructureDefinition/artifact-uriReference",
        "valueUri": "http://hl7.org/fhir/uv/cql/Group/ANCCohortDefinition"
      } ]
    }
  } ],
  "active": true,
  "type": "person",
  "actual": true,
  "code": {
    "coding": [ {
      "system": "http://hl7.org/fhir/resource-types",
      "code": "Patient"
    } ]
  },
  "name": "ANCCohort",
  "member": [ {
    "entity": {
      "extension": [ {
        "url": "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-evaluatedResource",
        "valueReference": { "reference": "Observation/anc-b4-de1-example" }
      } ],
      "reference": "Patient/example"
    }
  } ]
}
```

**Conformance Requirement 7.3 (Cohort Results):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-7-3)
{: #conformance-requirement-7-3}

_FHIR-specific best practice:_ These requirements describe the representation of cohort results as FHIR Group resources.
{:.new-content}

1. When the cohort definition has a canonical URL (i.e. an `artifact-url` extension), the result **SHOULD** identify the cohort definition using the `workflow-generatedFrom` extension, with the canonical URL (and version, if specified) of the cohort definition provided using the `artifact-uriReference` extension on the value of the `workflow-generatedFrom` extension.
2. The result **SHOULD** include the input parameters used for the evaluation, if any, using the `cqf-inputParameters` extension, referencing a contained Parameters resource that conforms to the [CQLParameters](StructureDefinition-cql-parameters.html) profile.
3. The result **SHOULD** include any messages generated during the evaluation using the `cqf-messages` extension.
4. For each member of the result, the evaluating system **SHOULD** include a `cql-evaluatedResource` extension for each resource that was referenced during the evaluation of the membership criteria for that member.

> Note: The context of the `workflow-generatedFrom` extension does not currently include the Group resource, so the extension cannot yet be used on a Group. A request to add Group to the context of the extension is being considered ([FHIR-58096](https://jira.hl7.org/browse/FHIR-58096)). Until the context is updated, the [CQLGroupResult](StructureDefinition-cql-groupresult.html) profile and the [ANC Cohort](Group-ANCCohort.html) example do not include the extension.
{:.new-content}

### Example
{: #cohort-example}

The following example evaluates the [ANC Cohort Definition](Group-ANCCohortDefinition.html) for `Patient/example`:

```
POST [base]/Group/ANCCohortDefinition/$evaluate

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "subject",
    "valueString": "Patient/example"
  }]
}
```

Response (because the `return` parameter is a single Group, the response is the Group itself; see [Operations](operations.html)):

```json
{
  "resourceType": "Group",
  "meta": {
    "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-groupresult" ]
  },
  "extension": [ {
    "url": "http://hl7.org/fhir/StructureDefinition/workflow-generatedFrom",
    "_valueCanonical": {
      "extension": [ {
        "url": "http://hl7.org/fhir/StructureDefinition/artifact-uriReference",
        "valueUri": "http://hl7.org/fhir/uv/cql/Group/ANCCohortDefinition"
      } ]
    }
  } ],
  "type": "person",
  "actual": true,
  "member": [ {
    "entity": {
      "extension": [ {
        "url": "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-evaluatedResource",
        "valueReference": { "reference": "Observation/anc-b4-de1-example" }
      } ],
      "reference": "Patient/example"
    }
  } ]
}
```

See the [ANC Cohort Definition](Group-ANCCohortDefinition.html), [ANC Cohort](Group-ANCCohort.html), and [ANCCohort](Library-ANCCohort.html) examples for the complete resources.

See the [Worked Example](worked-example.html) for an end-to-end example that follows these resources from the CQL library through the data requirements of the cohort definition, its evaluation, and the result.
{:.new-content}
