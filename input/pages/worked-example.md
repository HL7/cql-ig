{:toc}

{: #worked-example}

This topic walks through a single example from end to end: a CQL library, the FHIR Library resource that contains it, a cohort definition that uses it, the data requirements of that cohort definition expressed as FHIR query patterns, the evaluation of the cohort definition using the [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operation, and the resulting cohort. Each step links to the conformance requirements it illustrates, and to the complete example resources, so that authors and implementers can use the example as a reference to compare their own artifacts and implementations against.

The example identifies patients for whom pregnancy was confirmed during a measurement period, as part of an antenatal care (ANC) program. The resources involved are:

|Step|Resource|
|---|---|
|1. CQL library|[ANCCohort](Library-ANCCohort.html#cql-content) (CQL source)|
|2. CQL Library resource|[ANCCohort](Library-ANCCohort.html)|
|3. Cohort definition|[ANC Cohort Definition](Group-ANCCohortDefinition.html)|
|4. Data requirements|[ANC Cohort Module Definition](Library-ANCCohortModuleDefinition.html)|
|5. Evaluation request|[ANC Cohort Evaluation Request](Parameters-anc-cohort-evaluate-request.html)|
|6. Cohort result|[ANC Cohort](Group-ANCCohort.html)|
|7. Library evaluation result|[ANC Cohort Library Evaluation Result](Parameters-anc-cohort-evaluation-result.html)|
|Test data|[Patient/example](Patient-example.html), [Observation/anc-b4-de1-example](Observation-anc-b4-de1-example.html)|
{: .grid}

### 1. The CQL Library
{: #the-cql-library}

The logic is authored as a CQL library:

```cql
library ANCCohort version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2' called FHIRHelpers
include FHIRCommon version '3.0.0' called FHIRCommon
include ObservationCommon version '3.0.0' called ObservationCommon

codesystem "ANCM Concept Codes": 'http://hl7.org/fhir/uv/cql/CodeSystem/example'

code "Pregnancy Confirmed": 'ANC.B4.DE1' from "ANCM Concept Codes" display 'Pregnancy Confirmed'

parameter "Measurement Period" Interval<DateTime>
  default Interval[@2013-01-01T00:00:00.000Z, @2014-01-01T00:00:00.000Z)

context Patient

define "Is Antenatal Care Applicable":
  "Is Pregnancy Confirmed" is true

define "Pregnancy Confirmation Observations":
  [Observation: "Pregnancy Confirmed"] O
    where O.effective.toInterval() overlaps "Measurement Period"

define "Is Pregnancy Confirmed":
  "Pregnancy Confirmation Observations".resulted().mostRecent().value as boolean
```

The library illustrates the following conformance requirements:

* A library declaration with a name that is a valid unquoted identifier, and a version ([Conformance Requirement 2.1](using-cql.html#conformance-requirement-2-1) and [Conformance Requirement 2.2](using-cql.html#conformance-requirement-2-2)). Because the library is part of this implementation guide, its namespace is the namespace of the implementation guide, `hl7.fhir.uv.cql` ([Conformance Requirement 2.4](using-cql.html#conformance-requirement-2-4)).
* A FHIR data model declaration with a version, and a single `Patient` context declaration ([Conformance Requirement 2.5](using-cql.html#conformance-requirement-2-5) and [Conformance Requirement 2.5.1](using-cql.html#conformance-requirement-2-5-1)).
* A code system identified by its canonical URL, and a direct-reference code whose identifier is the display of the code ([Conformance Requirement 2.6](using-cql.html#conformance-requirement-2-6) and [Conformance Requirement 2.11](using-cql.html#conformance-requirement-2-11)).
* Descriptive, Initial Case library-level identifiers ([Conformance Requirement 2.13](using-cql.html#conformance-requirement-2-13)).
* The use of the FHIRCommon `toInterval()` function and the ObservationCommon `resulted()` and `mostRecent()` functions to simplify access to the FHIR resources (see [Interval Calculations](patterns.html#interval-calculations) and [Observation Patterns](patterns-observation.html)).

The terminology criterion is expressed in the retrieve, so it is represented in the data requirements of the library, whereas the measurement period criterion is applied to the result of the retrieve using the `toInterval()` function (see [Authoring for Retrievability](patterns.html#authoring-for-retrievability)).

### 2. The CQL Library Resource
{: #the-cql-library-resource}

The CQL library is contained in a FHIR [Library](Library-ANCCohort.html) resource that conforms to the [CQLLibrary](StructureDefinition-cql-library.html) profile:

* The `url` of the Library is the canonical base of the implementation guide, followed by `Library/` and the name of the CQL library, and its `name` and `version` are the name and version of the CQL library ([Conformance Requirement 4.1](conformance.html#conformance-requirement-4-1) and [Conformance Requirement 4.2](conformance.html#conformance-requirement-4-2)).
* The CQL source is included as content with a content type of `text/cql`, together with the translated ELM, and the `cqf-cqlOptions` extension identifies the options used to translate it (see [Library Resources](conformance.html#library-resources)).
* The `parameter` element describes the input parameters and the output expressions of the library, using the FHIR type that each CQL type maps to ([Conformance Requirement 4.4](conformance.html#conformance-requirement-4-4)):

  |Name|Use|Type|
  |---|---|---|
  |Measurement Period|in|Period|
  |Patient|out|Patient|
  |Is Antenatal Care Applicable|out|boolean|
  |Pregnancy Confirmation Observations|out|Observation (0..*)|
  |Is Pregnancy Confirmed|out|boolean|
  {: .grid}

* The `dataRequirement` element describes the data the library uses: the Patient in context, and Observations with a `code` of `ANC.B4.DE1` from the example code system ([Conformance Requirement 4.4](conformance.html#conformance-requirement-4-4)).
* The `relatedArtifact` element identifies the dependencies of the library: the FHIRHelpers, FHIRCommon, and ObservationCommon libraries, the FHIR ModelInfo, and the example code system, each with a version where one is declared in the CQL ([Conformance Requirement 4.5](conformance.html#conformance-requirement-4-5)).

In this implementation guide, the Library resource references the CQL source file, and the IG Publisher adds the CQL and ELM content, the `parameter`, `dataRequirement`, and `relatedArtifact` elements, and the `cqf-cqlOptions` extension when the implementation guide is built. See the [ANCCohort](Library-ANCCohort.html) page for the complete resource.

### 3. The Cohort Definition
{: #the-cohort-definition}

The [ANC Cohort Definition](Group-ANCCohortDefinition.html) is a Group resource conforming to the [CQLGroupDefinition](StructureDefinition-cql-groupdefinition.html) profile. It references the ANCCohort library using the `cqf-library` extension, and identifies the `Is Pregnancy Confirmed` expression as its membership criteria using the `characteristicExpression` extension ([Conformance Requirement 7.1](cohort-definitions.html#conformance-requirement-7-1)):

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
  "code": { "coding": [ { "system": "http://hl7.org/fhir/resource-types", "code": "Patient", "display": "Patient" } ] },
  "name": "ANCCohortDefinition"
}
```

See [Cohort Definitions](cohort-definitions.html) for more information.

### 4. Data Requirements and Query Patterns
{: #data-requirements-and-query-patterns}

A system that will evaluate the cohort definition can determine the data it needs from the _effective data requirements_ of the cohort definition, which include only the data used by the expressions the cohort definition references, such as those returned by the [$data-requirements](https://hl7.org/fhir/uv/crmi/OperationDefinition-crmi-data-requirements.html) operation. The [ANC Cohort Module Definition](Library-ANCCohortModuleDefinition.html) is an example of these effective data requirements, conforming to the [CQLModule](StructureDefinition-cql-module.html) profile, with each data requirement expressed as a [FHIR query pattern](query-patterns.html):

{% raw %}
```json
"dataRequirement": [ {
  "extension": [ {
    "url": "http://hl7.org/fhir/StructureDefinition/cqf-fhirQueryPattern",
    "valueString": "Patient?_id={{context.patientId}}"
  }, {
    "url": "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-fhirQueryPatternCoverage",
    "valueCode": "total"
  } ],
  "type": "Patient"
}, {
  "extension": [ {
    "url": "http://hl7.org/fhir/StructureDefinition/cqf-fhirQueryPattern",
    "valueString": "Patient/{{context.patientId}}/Observation?code=http://hl7.org/fhir/uv/cql/CodeSystem/example|ANC.B4.DE1"
  }, {
    "url": "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-fhirQueryPatternCoverage",
    "valueCode": "total"
  } ],
  "type": "Observation",
  "mustSupport": [ "code", "status", "effective", "issued", "value" ],
  "codeFilter": [ {
    "path": "code",
    "code": [ {
      "system": "http://hl7.org/fhir/uv/cql/CodeSystem/example",
      "code": "ANC.B4.DE1",
      "display": "Pregnancy Confirmed"
    } ]
  } ]
} ]
```
{% endraw %}

Note the following aspects of the query patterns:

* The query patterns are relative, and use the {% raw %}`{{context.patientId}}`{% endraw %} context token for the `Patient` subject type ([Conformance Requirement 4.4](conformance.html#conformance-requirement-4-4)).
* The Observation resource relates to the Patient compartment through more than one element (`subject` and `performer`), so a single search parameter would not establish membership in the compartment, and the query pattern uses a compartment search (see [Constructing a Query Pattern](query-patterns.html#constructing-a-query-pattern)). A server that does not support the Patient compartment would need a query pattern for each relationship (see [Multiple Query Patterns](query-patterns.html#multiple-query-patterns)).
* The direct-reference code is expressed as a system and code pair for the `code` search parameter.
* Every criterion of each data requirement is expressed in its query pattern, so the coverage of each is `total` (see [Determining Coverage](query-patterns.html#determining-coverage)). The measurement period criterion is not part of the data requirements, because it is applied in the logic, so the evaluating system retrieves all of the patient's pregnancy confirmation Observations, and the logic determines which of them are effective during the measurement period.

### 5. Evaluating the Cohort Definition
{: #evaluating-the-cohort-definition}

The cohort definition is evaluated using the [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operation. The [request](Parameters-anc-cohort-evaluate-request.html) identifies the subject to evaluate, and provides a value for the `Measurement Period` parameter of the library, using a Parameters resource conforming to the [CQLParameters](StructureDefinition-cql-parameters.html) profile, in which the CQL `Interval<DateTime>` value is represented as a FHIR `Period` ([Conformance Requirement 7.2](cohort-definitions.html#conformance-requirement-7-2), and see [FHIR Type Mapping](conformance.html#fhir-type-mapping)):

```
POST [base]/Group/ANCCohortDefinition/$evaluate
```

```json
{
  "resourceType": "Parameters",
  "parameter": [ {
    "name": "subject",
    "valueString": "Patient/example"
  }, {
    "name": "parameters",
    "resource": {
      "resourceType": "Parameters",
      "meta": {
        "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-parameters" ]
      },
      "parameter": [ {
        "name": "Measurement Period",
        "valuePeriod": {
          "start": "2013-01-01T00:00:00.000Z",
          "end": "2013-12-31T23:59:59.999Z"
        }
      } ]
    }
  } ]
}
```

If the `Measurement Period` parameter is not provided, the default value declared in the library is used. The Group/$evaluate operation identifies the endpoints used to resolve artifacts with the `artifactEndpointConfiguration` parameter; if those endpoints require credentials, they are provided as described in [Endpoint Security](operations.html#endpoint-security).

### 6. The Cohort Result
{: #the-cohort-result}

For `Patient/example`, the [pregnancy confirmation Observation](Observation-anc-b4-de1-example.html) has a status of `final`, is effective from 2 to 5 April 2013, and has a value of `true`, so `Is Pregnancy Confirmed` evaluates to `true`, and the patient is a member of the cohort. The result is the [ANC Cohort](Group-ANCCohort.html), an actual Group conforming to the [CQLGroupResult](StructureDefinition-cql-groupresult.html) profile, which references the cohort definition it was generated from, and uses the `cql-evaluatedResource` extension to identify the Observation that was used to determine the membership of the patient ([Conformance Requirement 7.3](cohort-definitions.html#conformance-requirement-7-3)). The published example does not include the `workflow-generatedFrom` extension, because its context does not yet include Group (see the note under [Conformance Requirement 7.3](cohort-definitions.html#conformance-requirement-7-3)):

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
  "code": { "coding": [ { "system": "http://hl7.org/fhir/resource-types", "code": "Patient", "display": "Patient" } ] },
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

With a measurement period that does not overlap the effective period of the Observation (for example, the year 2014), `Pregnancy Confirmation Observations` is empty, `Is Pregnancy Confirmed` is `null`, and the patient is not a member of the cohort.

### 7. Evaluating the Library
{: #evaluating-the-library}

The same library can also be evaluated directly, using the [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) operation, which returns the result of each expression in the library. The [result](Parameters-anc-cohort-evaluation-result.html) for `Patient/example`, with the default measurement period, illustrates the mapping of CQL results to FHIR ([Conformance Requirement 4.3](conformance.html#conformance-requirement-4-3)): the `Boolean` results are returned as `valueBoolean`, and the FHIR resources returned by the `Patient` and `Pregnancy Confirmation Observations` expressions are returned as `resource` parameters, one for each element of a list:

```json
{
  "resourceType": "Parameters",
  "meta": {
    "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-parameters" ]
  },
  "parameter": [ {
    "name": "Patient",
    "resource": { "resourceType": "Patient", "id": "example", ... }
  }, {
    "name": "Is Antenatal Care Applicable",
    "valueBoolean": true
  }, {
    "name": "Pregnancy Confirmation Observations",
    "resource": { "resourceType": "Observation", "id": "anc-b4-de1-example", ... }
  }, {
    "name": "Is Pregnancy Confirmed",
    "valueBoolean": true
  } ]
}
```

For a complete illustration of the mapping of every CQL type, see the [Type Mapping Example](Library-TypeMappingExample.html) and its [result](Parameters-cql-typemappingexampleresult.html).
